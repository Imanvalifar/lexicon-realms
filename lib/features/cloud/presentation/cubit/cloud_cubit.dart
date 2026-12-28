import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/core/error/failures.dart';
import 'package:lexicon_realms/core/result/result.dart';
import 'package:lexicon_realms/features/cloud/domain/entities/auth_identifier.dart';
import 'package:lexicon_realms/features/cloud/domain/entities/cloud_models.dart';
import 'package:lexicon_realms/features/cloud/domain/repositories/cloud_auth_repository.dart';
import 'package:lexicon_realms/features/cloud/domain/repositories/cloud_sync_repository.dart';
import 'package:lexicon_realms/features/cloud/domain/services/login_notifier.dart';

import 'cloud_state.dart';

enum PasswordVerificationResult { verified, incorrect, notAuthenticated, failed }

class CloudCubit extends Cubit<CloudState> {
  CloudCubit({
    required CloudAuthRepository auth,
    required CloudSyncRepository sync,
    LoginNotifier? loginNotifier,
    this.autoSyncDelay = const Duration(seconds: 12),
  })  : _auth = auth,
        _sync = sync,
        _loginNotifier = loginNotifier,
        super(const CloudState());

  final CloudAuthRepository _auth;
  final CloudSyncRepository _sync;
  final LoginNotifier? _loginNotifier;
  final Duration autoSyncDelay;
  final StreamController<void> _localChanged =
      StreamController<void>.broadcast();
  Timer? _autoSyncTimer;
  int _sessionEpoch = 0;

  Stream<void> get localDataChanged => _localChanged.stream;

  Future<void> restore() async {
    if (state.authStatus != CloudAuthStatus.guest) return;
    emit(state.copyWith(
      authStatus: CloudAuthStatus.restoring,
      clearNotice: true,
    ));
    final result = await _auth.restoreSession();
    result.fold(
      onSuccess: (session) {
        if (session == null) {
          emit(state.copyWith(authStatus: CloudAuthStatus.guest));
          return;
        }
        emit(state.copyWith(
          authStatus: CloudAuthStatus.authenticated,
          user: session.user,
        ));
        unawaited(_runSync(silent: true));
      },
      onFailure: (_) => emit(state.copyWith(authStatus: CloudAuthStatus.guest)),
    );
  }

  Future<bool> signIn({
    required String identifier,
    required String password,
  }) async {
    final parsed = AuthIdentifier.tryParse(identifier);
    if (parsed == null) {
      _emitError(
        const CloudAuthFailure('Invalid identifier', code: 'invalid_identifier'),
        isSubmittingAuth: false,
      );
      return false;
    }
    if (state.isBusy) return false;
    emit(state.copyWith(isSubmittingAuth: true, clearNotice: true));
    final result = await _auth.signIn(identifier: parsed, password: password);
    if (result case ErrorResult(:final failure)) {
      final code = failure is CloudFailure ? failure.code : null;
      final needsVerification = code == 'email_not_confirmed' ||
          code == 'phone_not_confirmed';
      _emitError(
        failure,
        isSubmittingAuth: false,
        pendingVerificationIdentifier:
            needsVerification ? parsed.value : null,
      );
      return false;
    }
    final session = result.dataOrNull;
    if (session == null) {
      _emitError(
        const CloudAuthFailure('Sign in failed', code: 'invalid_response'),
        isSubmittingAuth: false,
      );
      return false;
    }
    await _authenticate(session, CloudNotice.signedIn);
    return true;
  }

  Future<bool> signUp({
    required String identifier,
    required String password,
  }) async {
    final parsed = AuthIdentifier.tryParse(identifier);
    if (parsed == null) {
      _emitError(
        const CloudAuthFailure('Invalid identifier', code: 'invalid_identifier'),
        isSubmittingAuth: false,
      );
      return false;
    }
    if (state.isBusy) return false;
    emit(state.copyWith(isSubmittingAuth: true, clearNotice: true));
    final result = await _auth.signUp(identifier: parsed, password: password);
    if (result case ErrorResult(:final failure)) {
      _emitError(failure, isSubmittingAuth: false);
      return false;
    }
    final session = result.dataOrNull?.session;
    if (session == null) {
      emit(state.copyWith(
        isSubmittingAuth: false,
        notice: CloudNotice.signUpNeedsConfirmation,
        pendingVerificationIdentifier: parsed.value,
      ));
      return false;
    }
    await _authenticate(session, CloudNotice.signedUp);
    return true;
  }

  Future<bool> sendOtp({
    required String identifier,
    required bool createUser,
  }) async {
    final parsed = AuthIdentifier.tryParse(identifier);
    if (parsed == null) {
      _emitError(
        const CloudAuthFailure('Invalid identifier', code: 'invalid_identifier'),
        isSubmittingAuth: false,
      );
      return false;
    }
    if (state.isBusy) return false;
    emit(state.copyWith(
      isSubmittingAuth: true,
      clearNotice: true,
      pendingVerificationIdentifier: parsed.value,
    ));
    final result = await _auth.sendOtp(
      identifier: parsed,
      createUser: createUser,
    );
    if (result case ErrorResult(:final failure)) {
      _emitError(failure, isSubmittingAuth: false);
      return false;
    }
    emit(state.copyWith(
      isSubmittingAuth: false,
      notice: CloudNotice.otpSent,
    ));
    return true;
  }

  Future<bool> verifyOtp({
    required String identifier,
    required String code,
  }) async {
    final parsed = AuthIdentifier.tryParse(identifier);
    if (parsed == null) {
      _emitError(
        const CloudAuthFailure('Invalid identifier', code: 'invalid_identifier'),
        isSubmittingAuth: false,
      );
      return false;
    }
    if (state.isBusy) return false;
    emit(state.copyWith(isSubmittingAuth: true, clearNotice: true));
    final result = await _auth.verifyOtp(
      identifier: parsed,
      code: code.trim(),
    );
    if (result case ErrorResult(:final failure)) {
      _emitError(failure, isSubmittingAuth: false);
      return false;
    }
    final session = result.dataOrNull;
    if (session == null) {
      _emitError(
        const CloudAuthFailure('Verification failed', code: 'invalid_response'),
        isSubmittingAuth: false,
      );
      return false;
    }
    await _authenticate(session, CloudNotice.signedIn);
    return true;
  }

  Future<bool> resendConfirmation(String identifier) async {
    final parsed = AuthIdentifier.tryParse(identifier);
    if (parsed == null) {
      _emitError(
        const CloudAuthFailure('Invalid identifier', code: 'invalid_identifier'),
        isSubmittingAuth: false,
      );
      return false;
    }
    if (state.isBusy) return false;
    emit(state.copyWith(
      isSubmittingAuth: true,
      clearNotice: true,
      pendingVerificationIdentifier: parsed.value,
    ));
    final result = await _auth.resendConfirmation(parsed);
    if (result case ErrorResult(:final failure)) {
      _emitError(failure, isSubmittingAuth: false);
      return false;
    }
    emit(state.copyWith(
      isSubmittingAuth: false,
      notice: CloudNotice.confirmationResent,
    ));
    return true;
  }

  Future<void> _authenticate(CloudSession session, CloudNotice notice) async {
    emit(state.copyWith(
      isSubmittingAuth: false,
      authStatus: CloudAuthStatus.authenticated,
      user: session.user,
      syncStatus: CloudSyncStatus.idle,
      clearPendingVerificationIdentifier: true,
      notice: notice,
    ));
    unawaited(_notifyLogin(session));
    await _runSync(silent: false);
  }

  Future<bool> updatePhone(String phone) async {
    if (state.isBusy || !state.isAuthenticated) return false;
    emit(state.copyWith(isSubmittingAuth: true, clearNotice: true));
    final result = await _auth.updatePhone(_normalizePhone(phone));
    if (result case ErrorResult(:final failure)) {
      _emitError(failure, isSubmittingAuth: false);
      return false;
    }
    emit(state.copyWith(
      isSubmittingAuth: false,
      user: result.dataOrNull ?? state.user,
      notice: CloudNotice.phoneCodeSent,
    ));
    return true;
  }

  Future<bool> verifyPhoneChange({
    required String phone,
    required String code,
  }) async {
    if (state.isBusy || !state.isAuthenticated) return false;
    emit(state.copyWith(isSubmittingAuth: true, clearNotice: true));
    final result = await _auth.verifyPhoneChange(
      phone: _normalizePhone(phone),
      code: code.trim(),
    );
    if (result case ErrorResult(:final failure)) {
      _emitError(failure, isSubmittingAuth: false);
      return false;
    }
    emit(state.copyWith(
      isSubmittingAuth: false,
      user: result.dataOrNull ?? state.user,
      notice: CloudNotice.phoneVerified,
    ));
    return true;
  }

  String _normalizePhone(String raw) {
    var digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.startsWith('00')) digits = digits.substring(2);
    if (digits.startsWith('98')) return '+$digits';
    if (digits.startsWith('0')) digits = digits.substring(1);
    return '+98$digits';
  }

  void clearPendingVerificationIdentifier() {
    if (isClosed) return;
    emit(state.copyWith(
      clearNotice: true,
      clearPendingVerificationIdentifier: true,
    ));
  }

  Future<void> signOut() async {
    _sessionEpoch++;
    _autoSyncTimer?.cancel();
    await _auth.signOut();
    emit(state.copyWith(
      authStatus: CloudAuthStatus.guest,
      clearUser: true,
      clearLastSynced: true,
      clearPendingVerificationIdentifier: true,
      syncStatus: CloudSyncStatus.idle,
      notice: CloudNotice.signedOut,
    ));
  }

  Future<void> syncNow() async {
    if (!state.isAuthenticated || state.syncStatus == CloudSyncStatus.syncing) {
      return;
    }
    if (_auth.currentSession == null) {
      _emitError(
        const CloudAuthFailure('Session expired', code: 'unauthorized'),
        syncStatus: CloudSyncStatus.idle,
      );
      return;
    }
    await _runSync(silent: false);
  }

  void scheduleAutoSync() {
    if (!state.isAuthenticated ||
        state.syncStatus == CloudSyncStatus.syncing ||
        isClosed) {
      return;
    }
    _autoSyncTimer?.cancel();
    _autoSyncTimer = Timer(autoSyncDelay, () {
      if (!isClosed && state.isAuthenticated) {
        unawaited(_runSync(silent: true));
      }
    });
  }

  Future<void> requestPasswordReset(String email) async {
    if (state.isBusy) return;
    emit(state.copyWith(isSubmittingAuth: true, clearNotice: true));
    final result = await _auth.requestPasswordReset(email.trim());
    result.fold(
      onSuccess: (_) => emit(state.copyWith(
        isSubmittingAuth: false,
        notice: CloudNotice.passwordResetSent,
      )),
      onFailure: (failure) => _emitError(failure, isSubmittingAuth: false),
    );
  }

  Future<bool> changePassword(String newPassword) async {
    if (state.isBusy) return false;
    emit(state.copyWith(isSubmittingAuth: true, clearNotice: true));
    final result = await _auth.changePassword(newPassword);
    if (result case ErrorResult(:final failure)) {
      _emitError(failure, isSubmittingAuth: false);
      return false;
    }
    emit(state.copyWith(
      isSubmittingAuth: false,
      notice: CloudNotice.passwordChanged,
    ));
    return true;
  }

  Future<PasswordVerificationResult> verifyPassword(String password) async {
    if (!state.isAuthenticated) {
      return PasswordVerificationResult.notAuthenticated;
    }
    final result = await _auth.verifyPassword(password);
    if (result.isSuccess) return PasswordVerificationResult.verified;
    final failure = result.failureOrNull;
    final code = failure is CloudFailure ? failure.code : null;
    if (code == 'not_authenticated') {
      _sessionEpoch++;
      _autoSyncTimer?.cancel();
      emit(state.copyWith(
        authStatus: CloudAuthStatus.guest,
        clearUser: true,
        clearLastSynced: true,
        syncStatus: CloudSyncStatus.idle,
        isSubmittingAuth: false,
        clearNotice: true,
      ));
      return PasswordVerificationResult.notAuthenticated;
    }
    if (code == 'invalid_credentials') {
      return PasswordVerificationResult.incorrect;
    }
    return PasswordVerificationResult.failed;
  }

  void clearNotice() {
    if (isClosed || state.notice == CloudNotice.none) return;
    emit(state.copyWith(clearNotice: true));
  }

  void _emitError(
    Failure failure, {
    bool? isSubmittingAuth,
    CloudSyncStatus? syncStatus,
    bool notice = true,
    String? pendingVerificationIdentifier,
  }) {
    final errorCode = failure is CloudFailure ? failure.code : null;
    if (state.isAuthenticated && _auth.currentSession == null) {
      _sessionEpoch++;
      _autoSyncTimer?.cancel();
      emit(state.copyWith(
        authStatus: CloudAuthStatus.guest,
        clearUser: true,
        clearLastSynced: true,
        syncStatus: CloudSyncStatus.idle,
        isSubmittingAuth: false,
        notice: CloudNotice.error,
        errorDetail: failure.message,
        errorCode: errorCode,
      ));
      return;
    }
    emit(state.copyWith(
      isSubmittingAuth: isSubmittingAuth,
      syncStatus: syncStatus,
      notice: notice ? CloudNotice.error : null,
      errorDetail: failure.message,
      errorCode: errorCode,
      pendingVerificationIdentifier: pendingVerificationIdentifier,
    ));
  }

  Future<void> _notifyLogin(CloudSession session) async {
    try {
      await _loginNotifier?.notifyLogin(session);
    } catch (_) {
      return;
    }
  }

  Future<void> _runSync({required bool silent}) async {
    final session = _auth.currentSession;
    if (session == null || state.syncStatus == CloudSyncStatus.syncing) return;
    _autoSyncTimer?.cancel();
    final epoch = _sessionEpoch;
    emit(state.copyWith(
      syncStatus: CloudSyncStatus.syncing,
      clearNotice: silent,
    ));
    final result = await _sync.sync(session);
    if (isClosed || epoch != _sessionEpoch) return;
    result.fold(
      onSuccess: (report) {
        if (report.changedLocal) _localChanged.add(null);
        emit(state.copyWith(
          syncStatus: CloudSyncStatus.synced,
          lastSyncedAt: report.syncedAt,
          clearError: true,
          notice: report.merged.isNotEmpty
              ? CloudNotice.syncMerged
              : (silent ? null : CloudNotice.syncSuccess),
        ));
      },
      onFailure: (failure) => _emitError(
        failure,
        syncStatus: CloudSyncStatus.failed,
        notice: !silent,
      ),
    );
  }

  @override
  Future<void> close() async {
    _autoSyncTimer?.cancel();
    await _localChanged.close();
    await super.close();
  }
}
