import 'package:equatable/equatable.dart';

import '../../domain/entities/cloud_models.dart';

enum CloudAuthStatus { guest, restoring, authenticated }

enum CloudSyncStatus { idle, syncing, synced, failed }

enum CloudNotice {
  none,
  signedIn,
  signedUp,
  signedOut,
  signUpNeedsConfirmation,
  confirmationResent,
  otpSent,
  phoneCodeSent,
  phoneVerified,
  syncSuccess,
  syncMerged,
  passwordResetSent,
  passwordChanged,
  error,
}

class CloudState extends Equatable {
  const CloudState({
    this.authStatus = CloudAuthStatus.guest,
    this.user,
    this.syncStatus = CloudSyncStatus.idle,
    this.lastSyncedAt,
    this.isSubmittingAuth = false,
    this.notice = CloudNotice.none,
    this.errorDetail,
    this.errorCode,
    this.pendingVerificationIdentifier,
  });

  final CloudAuthStatus authStatus;
  final CloudUser? user;
  final CloudSyncStatus syncStatus;
  final DateTime? lastSyncedAt;
  final bool isSubmittingAuth;
  final CloudNotice notice;
  final String? errorDetail;
  final String? errorCode;
  final String? pendingVerificationIdentifier;

  bool get isAuthenticated => authStatus == CloudAuthStatus.authenticated;

  bool get isBusy =>
      authStatus == CloudAuthStatus.restoring ||
      isSubmittingAuth ||
      syncStatus == CloudSyncStatus.syncing;

  CloudState copyWith({
    CloudAuthStatus? authStatus,
    CloudUser? user,
    bool clearUser = false,
    CloudSyncStatus? syncStatus,
    DateTime? lastSyncedAt,
    bool clearLastSynced = false,
    bool? isSubmittingAuth,
    CloudNotice? notice,
    String? errorDetail,
    String? errorCode,
    String? pendingVerificationIdentifier,
    bool clearNotice = false,
    bool clearError = false,
    bool clearPendingVerificationIdentifier = false,
  }) {
    return CloudState(
      authStatus: authStatus ?? this.authStatus,
      user: clearUser ? null : user ?? this.user,
      syncStatus: syncStatus ?? this.syncStatus,
      lastSyncedAt:
          clearLastSynced ? null : lastSyncedAt ?? this.lastSyncedAt,
      isSubmittingAuth: isSubmittingAuth ?? this.isSubmittingAuth,
      notice: clearNotice ? CloudNotice.none : notice ?? this.notice,
      errorDetail: clearNotice || clearError
          ? null
          : errorDetail ?? this.errorDetail,
      errorCode: clearNotice || clearError ? null : errorCode ?? this.errorCode,
      pendingVerificationIdentifier: clearPendingVerificationIdentifier
          ? null
          : pendingVerificationIdentifier ?? this.pendingVerificationIdentifier,
    );
  }

  @override
  List<Object?> get props => [
        authStatus,
        user,
        syncStatus,
        lastSyncedAt,
        isSubmittingAuth,
        notice,
        errorDetail,
        errorCode,
        pendingVerificationIdentifier,
      ];
}
