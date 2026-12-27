import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/core/error/failures.dart';
import 'package:lexicon_realms/core/result/result.dart';
import 'package:lexicon_realms/features/cloud/domain/entities/cloud_models.dart';
import 'package:lexicon_realms/features/cloud/domain/repositories/cloud_auth_repository.dart';
import 'package:lexicon_realms/features/cloud/domain/repositories/cloud_sync_repository.dart';
import 'package:lexicon_realms/features/cloud/domain/services/login_notifier.dart';

import 'cloud_state.dart';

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

  Future<bool> signIn({required String email, required String password}) async {
    if (state.isBusy) return false;
    emit(state.copyWith(isSubmittingAuth: true, clearNotice: true));
    final normalizedEmail = email.trim();
    final result = await _auth.signIn(email: normalizedEmail, password: password);
    if (result case ErrorResult(:final failure)) {
      final code = failure is CloudFailure ? failure.code : null;
      _emitError(
        failure,
        isSubmittingAuth: false,
        pendingVerificationEmail:
            code == 'email_not_confirmed' ? normalizedEmail : null,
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
    emit(state.copyWith(
      isSubmittingAuth: false,
      authStatus: CloudAuthStatus.authenticated,
      user: session.user,
      syncStatus: CloudSyncStatus.idle,
      clearPendingVerification: true,
      notice: CloudNotice.signedIn,
    ));
    unawaited(_notifyLogin(session));
    await _runSync(silent: false);
    return true;
  }

  Future<bool> signUp({required String email, required String password}) async {
    if (state.isBusy) return false;
    emit(state.copyWith(isSubmittingAuth: true, clearNotice: true));
    final normalizedEmail = email.trim();
    final result = await _auth.signUp(email: normalizedEmail, password: password);
    if (result case ErrorResult(:final failure)) {
      _emitError(failure, isSubmittingAuth: false);
      return false;
    }
    final outcome = result.dataOrNull;
    final session = outcome?.session;
    if (session == null) {
      emit(state.copyWith(
        isSubmittingAuth: false,
        notice: CloudNotice.signUpNeedsConfirmation,
        pendingVerificationEmail: normalizedEmail,
      ));
      return false;
    }
    emit(state.copyWith(
      isSubmittingAuth: false,
      authStatus: CloudAuthStatus.authenticated,
      user: session.user,
      syncStatus: CloudSyncStatus.idle,
      clearPendingVerification: true,
      notice: CloudNotice.signedUp,
    ));
    unawaited(_notifyLogin(session));
    await _runSync(silent: false);
    return true;
  }

  Future<bool> verifyEmail({required String email, required String code}) async {
    if (state.isBusy) return false;
    emit(state.copyWith(isSubmittingAuth: true, clearNotice: true));
    final result = await _auth.verifyEmail(
      email: email.trim(),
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
    emit(state.copyWith(
      isSubmittingAuth: false,
      authStatus: CloudAuthStatus.authenticated,
      user: session.user,
      syncStatus: CloudSyncStatus.idle,
      clearPendingVerification: true,
      notice: CloudNotice.signedIn,
    ));
    unawaited(_notifyLogin(session));
    await _runSync(silent: false);
    return true;
  }

  Future<bool> resendConfirmation(String email) async {
    if (state.isBusy) return false;
    final normalizedEmail = email.trim();
    emit(state.copyWith(
      isSubmittingAuth: true,
      clearNotice: true,
      pendingVerificationEmail: normalizedEmail,
    ));
    final result = await _auth.resendConfirmation(normalizedEmail);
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

  void clearPendingVerification() {
    if (isClosed) return;
    emit(state.copyWith(
      clearNotice: true,
      clearPendingVerification: true,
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
      clearPendingVerification: true,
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

  void clearNotice() {
    if (isClosed || state.notice == CloudNotice.none) return;
    emit(state.copyWith(clearNotice: true));
  }

  void _emitError(
    Failure failure, {
    bool? isSubmittingAuth,
    CloudSyncStatus? syncStatus,
    bool notice = true,
    String? pendingVerificationEmail,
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
      pendingVerificationEmail: pendingVerificationEmail,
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
