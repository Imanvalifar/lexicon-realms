import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/core/error/failures.dart';
import 'package:lexicon_realms/core/result/result.dart';
import 'package:lexicon_realms/features/cloud/domain/entities/cloud_models.dart';
import 'package:lexicon_realms/features/cloud/presentation/cubit/cloud_cubit.dart';
import 'package:lexicon_realms/features/cloud/presentation/cubit/cloud_state.dart';

import 'fakes.dart';

CloudSession makeSession() => CloudSession(
      accessToken: 'access-1',
      refreshToken: 'refresh-1',
      expiresAt: DateTime.now().add(const Duration(hours: 1)),
      user: const CloudUser(id: 'user-1', email: 'hero@test.com'),
    );

SyncReport report({
  List<CloudDoc> uploaded = const [],
  List<CloudDoc> downloaded = const [],
  List<CloudDoc> merged = const [],
}) {
  return SyncReport(
    uploaded: uploaded,
    downloaded: downloaded,
    merged: merged,
    syncedAt: DateTime.now(),
  );
}

void main() {
  late FakeCloudAuthRepository auth;
  late FakeCloudSyncRepository sync;
  late FakeLoginNotifier notifier;

  CloudCubit cubit({Duration autoSyncDelay = const Duration(seconds: 12)}) {
    return CloudCubit(
      auth: auth,
      sync: sync,
      loginNotifier: notifier,
      autoSyncDelay: autoSyncDelay,
    );
  }

  setUp(() {
    auth = FakeCloudAuthRepository();
    sync = FakeCloudSyncRepository();
    notifier = FakeLoginNotifier();
  });

  test('starts in guest mode when there is no stored session', () async {
    final c = cubit();
    await c.restore();
    expect(c.state.authStatus, CloudAuthStatus.guest);
    expect(c.state.isAuthenticated, isFalse);
    expect(sync.syncCalls, 0);
    await c.close();
  });

  test('restores a stored session and runs a silent sync', () async {
    auth.session = makeSession();
    sync.nextResult = Success(report(uploaded: [CloudDoc.profile]));
    final c = cubit();
    await c.restore();
    await Future<void>.delayed(const Duration(milliseconds: 20));

    expect(c.state.authStatus, CloudAuthStatus.authenticated);
    expect(c.state.user?.email, 'hero@test.com');
    expect(sync.syncCalls, 1);
    expect(c.state.syncStatus, CloudSyncStatus.synced);
    expect(c.state.lastSyncedAt, isNotNull);
    await c.close();
  });

  test('signIn success authenticates and syncs', () async {
    auth.signInResult = Success(makeSession());
    sync.nextResult = Success(report());
    final c = cubit();

    final ok = await c.signIn(identifier: ' hero@test.com ', password: 'secret1');
    expect(ok, isTrue);
    expect(auth.calls, contains('signIn:hero@test.com'));
    expect(c.state.isAuthenticated, isTrue);
    expect(c.state.notice, CloudNotice.syncSuccess);
    expect(sync.syncCalls, 1);
    await c.close();
  });

  test('signIn failure exposes the mapped error code and stays guest',
      () async {
    auth.signInResult = const ErrorResult(
      CloudAuthFailure('Invalid login credentials', code: 'invalid_credentials'),
    );
    final c = cubit();

    final ok = await c.signIn(identifier: 'hero@test.com', password: 'wrong');
    expect(ok, isFalse);
    expect(c.state.isAuthenticated, isFalse);
    expect(c.state.notice, CloudNotice.error);
    expect(c.state.errorCode, 'invalid_credentials');
    await c.close();
  });

  test('verifyPassword reports verified, incorrect and failed states',
      () async {
    auth.session = makeSession();
    sync.nextResult = Success(report());
    final c = cubit();
    await c.restore();
    await Future<void>.delayed(const Duration(milliseconds: 20));

    auth.verifyPasswordResult = const Success(null);
    expect(
      await c.verifyPassword('secret1'),
      PasswordVerificationResult.verified,
    );
    expect(auth.calls, contains('verifyPassword'));

    auth.verifyPasswordResult = const ErrorResult(
      CloudAuthFailure('Invalid login credentials', code: 'invalid_credentials'),
    );
    expect(
      await c.verifyPassword('wrong'),
      PasswordVerificationResult.incorrect,
    );
    expect(c.state.isAuthenticated, isTrue);

    auth.verifyPasswordResult = const ErrorResult(
      CloudNetworkFailure('No internet connection', code: 'offline'),
    );
    expect(
      await c.verifyPassword('secret1'),
      PasswordVerificationResult.failed,
    );
    expect(c.state.isAuthenticated, isTrue);
    await c.close();
  });

  test('verifyPassword returns notAuthenticated for guests', () async {
    final c = cubit();
    expect(
      await c.verifyPassword('secret1'),
      PasswordVerificationResult.notAuthenticated,
    );
    expect(auth.calls, isNot(contains('verifyPassword')));
    await c.close();
  });

  test('verifyPassword drops a revoked session back to guest', () async {
    auth.session = makeSession();
    sync.nextResult = Success(report());
    final c = cubit();
    await c.restore();
    await Future<void>.delayed(const Duration(milliseconds: 20));

    auth.verifyPasswordResult = const ErrorResult(
      CloudAuthFailure('Not signed in', code: 'not_authenticated'),
    );
    expect(
      await c.verifyPassword('secret1'),
      PasswordVerificationResult.notAuthenticated,
    );
    expect(c.state.isAuthenticated, isFalse);
    expect(c.state.user, isNull);
    expect(c.state.notice, CloudNotice.none);
    await c.close();
  });

  test('signUp that needs email confirmation stays guest with a notice',
      () async {
    auth.signUpResult = const Success(AuthOutcome(needsConfirmation: true));
    final c = cubit();

    final ok = await c.signUp(identifier: 'hero@test.com', password: 'secret1');
    expect(ok, isFalse);
    expect(c.state.isAuthenticated, isFalse);
    expect(c.state.notice, CloudNotice.signUpNeedsConfirmation);
    expect(sync.syncCalls, 0);
    await c.close();
  });

  test('signOut returns to guest and never touches local progress', () async {
    auth.session = makeSession();
    sync.nextResult = Success(report());
    final c = cubit();
    await c.restore();
    await Future<void>.delayed(const Duration(milliseconds: 20));

    await c.signOut();
    expect(c.state.authStatus, CloudAuthStatus.guest);
    expect(c.state.user, isNull);
    expect(c.state.lastSyncedAt, isNull);
    expect(c.state.notice, CloudNotice.signedOut);
    expect(auth.signOutCalls, 1);
    await c.close();
  });

  test('sync failure marks the status failed without throwing', () async {
    auth.session = makeSession();
    sync.nextResult = Success(report());
    final c = cubit();
    await c.restore();
    await Future<void>.delayed(const Duration(milliseconds: 20));

    sync.nextResult = const ErrorResult(
      CloudNetworkFailure('No internet connection', code: 'offline'),
    );
    await c.syncNow();
    expect(c.state.syncStatus, CloudSyncStatus.failed);
    expect(c.state.errorCode, 'offline');
    expect(c.state.notice, CloudNotice.error);
    expect(c.state.isAuthenticated, isTrue);
    await c.close();
  });

  test('sync that changes local data notifies listeners', () async {
    auth.session = makeSession();
    sync.nextResult = Success(report(downloaded: [CloudDoc.profile]));
    final c = cubit();
    var changes = 0;
    final sub = c.localDataChanged.listen((_) => changes++);
    await c.restore();
    await Future<void>.delayed(const Duration(milliseconds: 20));
    await Future<void>.delayed(Duration.zero);

    expect(changes, 1);
    await sub.cancel();
    await c.close();
  });

  test('merged sync surfaces the merge notice', () async {
    auth.session = makeSession();
    sync.nextResult = Success(report(merged: [CloudDoc.profile]));
    final c = cubit();
    await c.restore();
    await Future<void>.delayed(const Duration(milliseconds: 20));

    expect(c.state.notice, CloudNotice.syncMerged);
    await c.close();
  });

  test('auto sync is debounced to a single run', () async {
    auth.session = makeSession();
    sync.nextResult = Success(report());
    final c = cubit(autoSyncDelay: const Duration(milliseconds: 30));
    await c.restore();
    await Future<void>.delayed(const Duration(milliseconds: 20));
    final initialCalls = sync.syncCalls;

    c.scheduleAutoSync();
    c.scheduleAutoSync();
    c.scheduleAutoSync();
    await Future<void>.delayed(const Duration(milliseconds: 80));

    expect(sync.syncCalls, initialCalls + 1);
    await c.close();
  });

  test('signing out during a pending sync ignores the late result', () async {
    auth.session = makeSession();
    final pending = Completer<Result<SyncReport>>();
    sync.pendingSync = pending;
    final c = cubit();
    await c.restore();
    await Future<void>.delayed(const Duration(milliseconds: 10));
    var changes = 0;
    final sub = c.localDataChanged.listen((_) => changes++);

    await c.signOut();
    pending.complete(Success(report(downloaded: [CloudDoc.profile])));
    await Future<void>.delayed(const Duration(milliseconds: 20));

    expect(c.state.authStatus, CloudAuthStatus.guest);
    expect(c.state.syncStatus, CloudSyncStatus.idle);
    expect(changes, 0);
    await sub.cancel();
    await c.close();
  });

  test('a revoked session during sync returns the user to guest with an error',
      () async {
    auth.session = makeSession();
    sync.nextResult = Success(report());
    final c = cubit();
    await c.restore();
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(c.state.isAuthenticated, isTrue);

    final pending = Completer<Result<SyncReport>>();
    sync.pendingSync = pending;
    final syncing = c.syncNow();
    auth.session = null;
    pending.complete(const ErrorResult(
      CloudAuthFailure('Session expired', code: 'unauthorized'),
    ));
    await syncing;

    expect(c.state.authStatus, CloudAuthStatus.guest);
    expect(c.state.user, isNull);
    expect(c.state.notice, CloudNotice.error);
    expect(c.state.errorCode, 'unauthorized');
    await c.close();
  });

  test('password reset and change password surface notices', () async {
    auth.session = makeSession();
    sync.nextResult = Success(report());
    final c = cubit();
    await c.restore();
    await Future<void>.delayed(const Duration(milliseconds: 20));

    await c.requestPasswordReset('hero@test.com');
    expect(c.state.notice, CloudNotice.passwordResetSent);

    final ok = await c.changePassword('newpass1');
    expect(ok, isTrue);
    expect(c.state.notice, CloudNotice.passwordChanged);
    await c.close();
  });

  test('signUp needing confirmation keeps the pending email for verification',
      () async {
    auth.signUpResult = const Success(AuthOutcome(needsConfirmation: true));
    final c = cubit();

    final ok = await c.signUp(identifier: ' hero@test.com ', password: 'secret1');
    expect(ok, isFalse);
    expect(c.state.pendingVerificationIdentifier, 'hero@test.com');
    expect(c.state.notice, CloudNotice.signUpNeedsConfirmation);
    await c.close();
  });

  test('unconfirmed signIn enables resend and code verification', () async {
    auth.signInResult = const ErrorResult(
      CloudAuthFailure('Email not confirmed', code: 'email_not_confirmed'),
    );
    final c = cubit();

    final signedIn = await c.signIn(identifier: 'hero@test.com', password: 'secret1');
    expect(signedIn, isFalse);
    expect(c.state.pendingVerificationIdentifier, 'hero@test.com');
    expect(c.state.errorCode, 'email_not_confirmed');

    final resent = await c.resendConfirmation('hero@test.com');
    expect(resent, isTrue);
    expect(c.state.notice, CloudNotice.confirmationResent);
    expect(auth.calls, contains('resend:hero@test.com'));

    auth.verifyResult = const ErrorResult(
      CloudAuthFailure('Token has expired or is invalid', code: 'otp_expired'),
    );
    expect(
      await c.verifyOtp(identifier: 'hero@test.com', code: '000000'),
      isFalse,
    );
    expect(c.state.errorCode, 'otp_expired');
    expect(c.state.isAuthenticated, isFalse);

    auth.verifyResult = Success(makeSession());
    sync.nextResult = Success(report());
    expect(
      await c.verifyOtp(identifier: 'hero@test.com', code: '123456'),
      isTrue,
    );
    expect(c.state.isAuthenticated, isTrue);
    expect(c.state.pendingVerificationIdentifier, isNull);
    expect(sync.syncCalls, 1);
    await c.close();
  });

  test('resend rate limit is preserved for the UI cooldown', () async {
    auth.resendResult = const ErrorResult(
      CloudRateLimitFailure(
        'For security purposes, you can only request this after 57 seconds.',
        code: 'over_email_send_rate_limit',
      ),
    );
    final c = cubit();

    expect(await c.resendConfirmation('hero@test.com'), isFalse);
    expect(c.state.errorCode, 'over_email_send_rate_limit');
    expect(c.state.errorDetail, contains('57 seconds'));
    expect(c.state.pendingVerificationIdentifier, 'hero@test.com');
    await c.close();
  });

  test('login notification runs on sign-in and verification, never on restore',
      () async {
    auth.signInResult = Success(makeSession());
    auth.verifyResult = Success(makeSession());
    sync.nextResult = Success(report());
    final c = cubit();

    await c.restore();
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(notifier.calls, isEmpty);

    await c.signIn(identifier: 'hero@test.com', password: 'secret1');
    await Future<void>.delayed(Duration.zero);
    expect(notifier.calls, ['hero@test.com']);

    await c.verifyOtp(identifier: 'hero@test.com', code: '123456');
    await Future<void>.delayed(Duration.zero);
    expect(notifier.calls, ['hero@test.com', 'hero@test.com']);
    await c.close();
  });

  test('a failing login notification never breaks authentication', () async {
    auth.signInResult = Success(makeSession());
    sync.nextResult = Success(report());
    notifier.shouldFail = true;
    final c = cubit();

    expect(await c.signIn(identifier: 'hero@test.com', password: 'secret1'), isTrue);
    await Future<void>.delayed(Duration.zero);
    expect(c.state.isAuthenticated, isTrue);
    expect(c.state.notice, CloudNotice.syncSuccess);
    await c.close();
  });

  test('phone update and SMS code verification normalize the number', () async {
    auth.session = makeSession();
    sync.nextResult = Success(report());
    final c = cubit();
    await c.restore();
    await Future<void>.delayed(const Duration(milliseconds: 20));

    expect(await c.updatePhone('0912 123 4567'), isTrue);
    expect(c.state.notice, CloudNotice.phoneCodeSent);
    expect(auth.calls, contains('updatePhone:+989121234567'));

    expect(
      await c.verifyPhoneChange(phone: '09121234567', code: '000000'),
      isFalse,
    );
    expect(c.state.errorCode, 'otp_expired');

    expect(
      await c.verifyPhoneChange(phone: '09121234567', code: '123456'),
      isTrue,
    );
    expect(c.state.notice, CloudNotice.phoneVerified);
    expect(c.state.user?.phone, '+989121234567');
    await c.close();
  });

  test('OTP sign-in with a phone sends and verifies a code', () async {
    auth.sendOtpResult = const Success(null);
    auth.verifyResult = Success(makeSession());
    sync.nextResult = Success(report());
    final c = cubit();

    expect(
      await c.sendOtp(identifier: '0912 123 4567', createUser: false),
      isTrue,
    );
    expect(auth.calls, contains('sendOtp:+989121234567:false'));
    expect(c.state.notice, CloudNotice.otpSent);
    expect(c.state.pendingVerificationIdentifier, '+989121234567');

    expect(
      await c.verifyOtp(identifier: '+989121234567', code: '123456'),
      isTrue,
    );
    expect(auth.calls, contains('verify:+989121234567:123456'));
    expect(c.state.isAuthenticated, isTrue);
    await c.close();
  });

  test('invalid identifier returns a typed validation error', () async {
    final c = cubit();
    expect(await c.signIn(identifier: 'not-an-id', password: 'secret1'), isFalse);
    expect(c.state.errorCode, 'invalid_identifier');
    expect(await c.sendOtp(identifier: '12345', createUser: true), isFalse);
    expect(c.state.errorCode, 'invalid_identifier');
    await c.close();
  });

  test('phone_not_confirmed enables resend and code entry', () async {
    auth.signInResult = const ErrorResult(
      CloudAuthFailure('Phone not confirmed', code: 'phone_not_confirmed'),
    );
    final c = cubit();

    expect(
      await c.signIn(identifier: '09121234567', password: 'secret1'),
      isFalse,
    );
    expect(c.state.pendingVerificationIdentifier, '+989121234567');
    expect(c.state.errorCode, 'phone_not_confirmed');

    auth.resendResult = const Success(null);
    expect(await c.resendConfirmation('+989121234567'), isTrue);
    expect(auth.calls, contains('resend:+989121234567'));
    await c.close();
  });

  test('OTP sign-in account_not_found is surfaced for the sign-up fallback',
      () async {
    auth.sendOtpResult = const ErrorResult(
      CloudAuthFailure('No account found for this phone number',
          code: 'account_not_found'),
    );
    final c = cubit();

    expect(
      await c.sendOtp(identifier: '09129999999', createUser: false),
      isFalse,
    );
    expect(c.state.errorCode, 'account_not_found');
    expect(c.state.isAuthenticated, isFalse);
    await c.close();
  });
}
