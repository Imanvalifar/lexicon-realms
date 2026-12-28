import 'package:lexicon_realms/features/cloud/presentation/cubit/cloud_state.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

const cloudEmailSendRateLimitCode = 'over_email_send_rate_limit';

String cloudErrorText(BuildContext context, CloudState state) {
  final l10n = context.l10n;
  return switch (state.errorCode) {
    'invalid_credentials' => l10n.authErrorInvalidCredentials,
    'invalid_identifier' => l10n.authErrorInvalidIdentifier,
    'account_not_found' => l10n.authErrorAccountNotFound,
    'otp_not_sent' || 'sms_send_failed' => l10n.authErrorOtpNotSent,
    'email_not_confirmed' => l10n.authErrorEmailNotConfirmed,
    'phone_not_confirmed' => l10n.authErrorPhoneNotConfirmed,
    'user_already_exists' => l10n.authErrorEmailInUse,
    'weak_password' => l10n.authErrorWeakPassword,
    'otp_expired' => l10n.authErrorCodeInvalid,
    'phone_number_already_exists' => l10n.authErrorEmailInUse,
    'email_limit_reached' => l10n.authErrorEmailLimit,
    'offline' || 'timeout' => l10n.authErrorNetwork,
    'rate_limit_exceeded' ||
    cloudEmailSendRateLimitCode ||
    'over_request_rate_limit' =>
      l10n.authErrorRateLimit,
    _ => l10n.authErrorGeneric,
  };
}

String cloudNoticeText(BuildContext context, CloudState state) {
  final l10n = context.l10n;
  return switch (state.notice) {
    CloudNotice.none => '',
    CloudNotice.signedIn || CloudNotice.signedUp => l10n.cloudSignedInNotice,
    CloudNotice.signedOut => l10n.cloudSignedOutNotice,
    CloudNotice.signUpNeedsConfirmation => l10n.cloudSignUpConfirmNotice,
    CloudNotice.confirmationResent => l10n.cloudConfirmationResentNotice,
    CloudNotice.otpSent => l10n.cloudOtpSentNotice,
    CloudNotice.phoneCodeSent => l10n.cloudPhoneCodeSentNotice,
    CloudNotice.phoneVerified => l10n.cloudPhoneVerifiedNotice,
    CloudNotice.syncSuccess => l10n.cloudSyncSuccessNotice,
    CloudNotice.syncMerged => l10n.cloudSyncMergedNotice,
    CloudNotice.passwordResetSent => l10n.cloudPasswordResetNotice,
    CloudNotice.passwordChanged => l10n.cloudPasswordChangedNotice,
    CloudNotice.error => cloudErrorText(context, state),
  };
}

bool cloudNoticeIsError(CloudState state) => state.notice == CloudNotice.error;
