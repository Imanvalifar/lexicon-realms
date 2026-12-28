import 'package:lexicon_realms/core/error/failures.dart';
import 'package:lexicon_realms/core/result/result.dart';
import 'package:lexicon_realms/features/cloud/data/datasources/arianet_api_client.dart';
import 'package:lexicon_realms/features/cloud/data/services/token_store.dart';
import 'package:lexicon_realms/features/cloud/domain/entities/auth_identifier.dart';
import 'package:lexicon_realms/features/cloud/domain/entities/cloud_models.dart';
import 'package:lexicon_realms/features/cloud/domain/repositories/cloud_auth_repository.dart';

final class CloudAuthRepositoryImpl implements CloudAuthRepository {
  CloudAuthRepositoryImpl({
    required ArianetApiClient api,
    required TokenStore tokenStore,
    DateTime Function()? clock,
  })  : _api = api,
        _tokenStore = tokenStore,
        _clock = clock ?? DateTime.now;

  final ArianetApiClient _api;
  final TokenStore _tokenStore;
  final DateTime Function() _clock;
  CloudSession? _session;

  @override
  CloudSession? get currentSession => _session;

  @override
  bool get isAuthenticated => _session != null;

  @override
  Future<Result<CloudSession?>> restoreSession() async {
    if (_session != null) return Success(_session);
    final stored = await _tokenStore.read();
    if (stored == null) return const Success(null);
    if (!stored.isExpiring(now: _clock())) {
      _session = stored;
      return Success(stored);
    }
    final result = await _refresh(stored);
    if (result case Success(:final data)) return Success(data);
    final failure = result.failureOrNull;
    if (failure is CloudNetworkFailure) {
      return const Success(null);
    }
    await _tokenStore.clear();
    _session = null;
    return const Success(null);
  }

  @override
  Future<Result<CloudSession>> refreshSession() async {
    final session = _session;
    if (session == null) {
      return const ErrorResult(
        CloudAuthFailure('Not signed in', code: 'not_authenticated'),
      );
    }
    final result = await _refresh(session);
    if (result case ErrorResult(:final failure)) {
      if (failure is CloudAuthFailure) {
        await _tokenStore.clear();
        _session = null;
      }
    }
    return result;
  }

  @override
  Future<Result<AuthOutcome>> signUp({
    required AuthIdentifier identifier,
    required String password,
  }) async {
    try {
      final outcome = await _api.signUp(
        identifier: identifier,
        password: password,
      );
      final session = outcome.session;
      if (session != null) await _persist(session);
      return Success(outcome);
    } on CloudApiException catch (e) {
      return ErrorResult(e.failure);
    } catch (e) {
      return ErrorResult(CloudAuthFailure('Sign up failed: $e'));
    }
  }

  @override
  Future<Result<CloudSession>> signIn({
    required AuthIdentifier identifier,
    required String password,
  }) async {
    try {
      final session = await _api.signIn(
        identifier: identifier,
        password: password,
      );
      await _persist(session);
      return Success(session);
    } on CloudApiException catch (e) {
      return ErrorResult(e.failure);
    } catch (e) {
      return ErrorResult(CloudAuthFailure('Sign in failed: $e'));
    }
  }

  @override
  Future<Result<void>> sendOtp({
    required AuthIdentifier identifier,
    required bool createUser,
  }) async {
    try {
      await _api.sendOtp(identifier: identifier, createUser: createUser);
      return const Success(null);
    } on CloudApiException catch (e) {
      return ErrorResult(e.failure);
    } catch (e) {
      return ErrorResult(CloudNetworkFailure('Code request failed: $e'));
    }
  }

  @override
  Future<Result<CloudSession>> verifyOtp({
    required AuthIdentifier identifier,
    required String code,
  }) async {
    try {
      final session = await _api.verifyOtp(identifier: identifier, code: code);
      await _persist(session);
      return Success(session);
    } on CloudApiException catch (e) {
      return ErrorResult(e.failure);
    } catch (e) {
      return ErrorResult(CloudAuthFailure('Verification failed: $e'));
    }
  }

  @override
  Future<Result<void>> resendConfirmation(AuthIdentifier identifier) async {
    try {
      await _api.resendConfirmation(identifier);
      return const Success(null);
    } on CloudApiException catch (e) {
      return ErrorResult(e.failure);
    } catch (e) {
      return ErrorResult(CloudNetworkFailure('Resend failed: $e'));
    }
  }

  @override
  Future<Result<CloudUser>> updatePhone(String phone) async {
    final session = _session;
    if (session == null) {
      return const ErrorResult(
        CloudAuthFailure('Not signed in', code: 'not_authenticated'),
      );
    }
    try {
      await _api.updatePhone(accessToken: session.accessToken, phone: phone);
      final user = await _api.getUser(session.accessToken);
      await _replaceUser(user);
      return Success(user);
    } on CloudApiException catch (e) {
      return ErrorResult(e.failure);
    } catch (e) {
      return ErrorResult(CloudNetworkFailure('Phone update failed: $e'));
    }
  }

  @override
  Future<Result<CloudUser>> verifyPhoneChange({
    required String phone,
    required String code,
  }) async {
    try {
      final session = await _api.verifyPhoneChange(phone: phone, token: code);
      await _persist(session);
      return Success(session.user);
    } on CloudApiException catch (e) {
      return ErrorResult(e.failure);
    } catch (e) {
      return ErrorResult(CloudAuthFailure('Phone verification failed: $e'));
    }
  }

  Future<void> _replaceUser(CloudUser user) async {
    final current = _session;
    if (current == null) return;
    await _persist(CloudSession(
      accessToken: current.accessToken,
      refreshToken: current.refreshToken,
      expiresAt: current.expiresAt,
      user: user,
    ));
  }

  @override
  Future<Result<void>> signOut() async {
    final session = _session;
    _session = null;
    if (session != null) {
      try {
        await _api.logout(session.accessToken);
      } catch (_) {
        // Signing out locally must succeed even when the network is down.
      }
    }
    await _tokenStore.clear();
    return const Success(null);
  }

  @override
  Future<Result<void>> requestPasswordReset(String email) async {
    try {
      await _api.recover(email);
      return const Success(null);
    } on CloudApiException catch (e) {
      return ErrorResult(e.failure);
    } catch (e) {
      return ErrorResult(CloudNetworkFailure('Password reset failed: $e'));
    }
  }

  @override
  Future<Result<void>> changePassword(String newPassword) async {
    final session = _session;
    if (session == null) {
      return const ErrorResult(
        CloudAuthFailure('Not signed in', code: 'not_authenticated'),
      );
    }
    try {
      await _api.changePassword(
        accessToken: session.accessToken,
        password: newPassword,
      );
      return const Success(null);
    } on CloudApiException catch (e) {
      if (e.failure is CloudAuthFailure && e.failure.code == 'unauthorized') {
        final refreshed = await refreshSession();
        if (refreshed case Success(:final data)) {
          try {
            await _api.changePassword(
              accessToken: data.accessToken,
              password: newPassword,
            );
            return const Success(null);
          } on CloudApiException catch (retryError) {
            return ErrorResult(retryError.failure);
          }
        }
      }
      return ErrorResult(e.failure);
    } catch (e) {
      return ErrorResult(CloudNetworkFailure('Password change failed: $e'));
    }
  }

  @override
  Future<Result<void>> verifyPassword(String password) async {
    final session = _session;
    if (session == null) {
      return const ErrorResult(
        CloudAuthFailure('Not signed in', code: 'not_authenticated'),
      );
    }
    final identifier = _identifierFor(session.user);
    if (identifier == null) {
      return const ErrorResult(
        CloudAuthFailure(
          'Account has no sign-in identifier',
          code: 'invalid_identifier',
        ),
      );
    }
    try {
      final refreshed = await _api.signIn(
        identifier: identifier,
        password: password,
      );
      await _persist(refreshed);
      return const Success(null);
    } on CloudApiException catch (e) {
      return ErrorResult(e.failure);
    } catch (e) {
      return ErrorResult(CloudNetworkFailure('Password verification failed: $e'));
    }
  }

  AuthIdentifier? _identifierFor(CloudUser user) {
    final email = user.email.trim();
    if (email.isNotEmpty) return AuthIdentifier.tryParse(email);
    final phone = user.phone.trim();
    if (phone.isNotEmpty) return AuthIdentifier.tryParse(phone);
    return null;
  }

  Future<Result<CloudSession>> _refresh(CloudSession session) async {
    try {
      final refreshed = await _api.refresh(session.refreshToken);
      await _persist(refreshed);
      return Success(refreshed);
    } on CloudApiException catch (e) {
      return ErrorResult(e.failure);
    } catch (e) {
      return ErrorResult(CloudNetworkFailure('Session refresh failed: $e'));
    }
  }

  Future<void> _persist(CloudSession session) async {
    _session = session;
    try {
      await _tokenStore.write(session);
    } catch (_) {
      // Session remains valid in memory even if secure storage is unavailable.
    }
  }
}
