import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/core/error/failures.dart';
import 'package:lexicon_realms/features/cloud/data/repositories/cloud_auth_repository_impl.dart';
import 'package:lexicon_realms/features/cloud/domain/entities/auth_identifier.dart';
import 'package:lexicon_realms/features/cloud/domain/entities/cloud_models.dart';

import 'fakes.dart';

AuthIdentifier id(String raw) => AuthIdentifier.tryParse(raw)!;

void main() {
  late FakeArianetServer server;
  late InMemoryTokenStore tokenStore;
  late CloudAuthRepositoryImpl repo;

  setUp(() {
    server = FakeArianetServer();
    tokenStore = InMemoryTokenStore();
    repo = CloudAuthRepositoryImpl(api: clientFor(server), tokenStore: tokenStore);
  });

  test('signIn persists the session in the token store', () async {
    await repo.signUp(identifier: id('a@b.com'), password: 'secret1');
    final result = await repo.signIn(identifier: id('a@b.com'), password: 'secret1');
    expect(result.isSuccess, isTrue);
    expect(repo.isAuthenticated, isTrue);
    expect(tokenStore.session, isNotNull);
    expect(tokenStore.session!.user.email, 'a@b.com');
  });

  test('signUp without a session stores nothing', () async {
    server.autoConfirmSignup = false;
    final result = await repo.signUp(identifier: id('a@b.com'), password: 'secret1');
    expect(result.dataOrNull?.needsConfirmation, isTrue);
    expect(repo.isAuthenticated, isFalse);
    expect(tokenStore.session, isNull);
  });

  test('restoreSession returns a valid stored session without network',
      () async {
    await repo.signUp(identifier: id('a@b.com'), password: 'secret1');
    await repo.signIn(identifier: id('a@b.com'), password: 'secret1');
    server.requests.clear();

    final fresh = CloudAuthRepositoryImpl(
      api: clientFor(server),
      tokenStore: tokenStore,
    );
    final restored = await fresh.restoreSession();
    expect(restored.dataOrNull, isNotNull);
    expect(fresh.isAuthenticated, isTrue);
    expect(server.requests, isEmpty);
  });

  test('restoreSession refreshes an expired token and stores the new refresh token',
      () async {
    await repo.signUp(identifier: id('a@b.com'), password: 'secret1');
    await repo.signIn(identifier: id('a@b.com'), password: 'secret1');
    final old = tokenStore.session!;
    tokenStore.session = CloudSession(
      accessToken: old.accessToken,
      refreshToken: old.refreshToken,
      expiresAt: DateTime.now().subtract(const Duration(minutes: 5)),
      user: old.user,
    );

    final fresh = CloudAuthRepositoryImpl(
      api: clientFor(server),
      tokenStore: tokenStore,
    );
    final restored = await fresh.restoreSession();
    expect(restored.dataOrNull, isNotNull);
    expect(tokenStore.session!.refreshToken, isNot(old.refreshToken));
    expect(tokenStore.session!.expiresAt.isAfter(DateTime.now()), isTrue);
  });

  test('restoreSession clears tokens when the refresh token is rejected',
      () async {
    await repo.signUp(identifier: id('a@b.com'), password: 'secret1');
    await repo.signIn(identifier: id('a@b.com'), password: 'secret1');
    final old = tokenStore.session!;
    server.refreshTokens.clear();
    tokenStore.session = CloudSession(
      accessToken: old.accessToken,
      refreshToken: old.refreshToken,
      expiresAt: DateTime.now().subtract(const Duration(minutes: 5)),
      user: old.user,
    );

    final fresh = CloudAuthRepositoryImpl(
      api: clientFor(server),
      tokenStore: tokenStore,
    );
    final restored = await fresh.restoreSession();
    expect(restored.isSuccess, isTrue);
    expect(restored.dataOrNull, isNull);
    expect(fresh.isAuthenticated, isFalse);
    expect(tokenStore.session, isNull);
  });

  test('restoreSession keeps tokens when offline during refresh', () async {
    await repo.signUp(identifier: id('a@b.com'), password: 'secret1');
    await repo.signIn(identifier: id('a@b.com'), password: 'secret1');
    final old = tokenStore.session!;
    tokenStore.session = CloudSession(
      accessToken: old.accessToken,
      refreshToken: old.refreshToken,
      expiresAt: DateTime.now().subtract(const Duration(minutes: 5)),
      user: old.user,
    );
    server.offline = true;

    final fresh = CloudAuthRepositoryImpl(
      api: clientFor(server),
      tokenStore: tokenStore,
    );
    final restored = await fresh.restoreSession();
    expect(restored.isSuccess, isTrue);
    expect(restored.dataOrNull, isNull);
    expect(tokenStore.session, isNotNull);
  });

  test('signOut clears the session even when the server is offline', () async {
    await repo.signUp(identifier: id('a@b.com'), password: 'secret1');
    await repo.signIn(identifier: id('a@b.com'), password: 'secret1');
    server.offline = true;

    final result = await repo.signOut();
    expect(result.isSuccess, isTrue);
    expect(repo.isAuthenticated, isFalse);
    expect(tokenStore.session, isNull);
  });

  test('changePassword fails cleanly when signed out', () async {
    final result = await repo.changePassword('newpass1');
    expect(result.isSuccess, isFalse);
  });

  test('verifyPassword accepts the signed-in account password only', () async {
    await repo.signUp(identifier: id('a@b.com'), password: 'secret1');
    await repo.signIn(identifier: id('a@b.com'), password: 'secret1');

    final ok = await repo.verifyPassword('secret1');
    expect(ok.isSuccess, isTrue);
    expect(repo.isAuthenticated, isTrue);

    final wrong = await repo.verifyPassword('wrong12');
    expect(wrong.isSuccess, isFalse);
    expect(wrong.failureOrNull, isA<CloudAuthFailure>());
    expect((wrong.failureOrNull as CloudAuthFailure).code, 'invalid_credentials');
    expect(repo.isAuthenticated, isTrue);
  });

  test('verifyPassword fails cleanly when signed out', () async {
    final result = await repo.verifyPassword('secret1');
    expect(result.isSuccess, isFalse);
    expect(result.failureOrNull, isA<CloudAuthFailure>());
    expect((result.failureOrNull as CloudAuthFailure).code, 'not_authenticated');
  });

  test('verifyPassword uses the phone identifier for phone accounts', () async {
    await repo.signUp(identifier: id('09121234567'), password: 'secret1');
    await repo.signIn(identifier: id('09121234567'), password: 'secret1');
    expect(repo.currentSession?.user.email, isEmpty);
    expect((await repo.verifyPassword('secret1')).isSuccess, isTrue);
    expect((await repo.verifyPassword('wrong12')).isSuccess, isFalse);
  });

  test('verifyOtp persists the session after confirming the account',
      () async {
    server.autoConfirmSignup = false;
    await repo.signUp(identifier: id('a@b.com'), password: 'secret1');
    expect(repo.isAuthenticated, isFalse);
    final failed = await repo.verifyOtp(identifier: id('a@b.com'), code: '000000');
    expect(failed.isSuccess, isFalse);
    expect(failed.failureOrNull, isA<CloudAuthFailure>());
    expect((failed.failureOrNull as CloudAuthFailure).code, 'otp_expired');

    final verified = await repo.verifyOtp(identifier: id('a@b.com'), code: '123456');
    expect(verified.isSuccess, isTrue);
    expect(repo.isAuthenticated, isTrue);
    expect(tokenStore.session?.user.email, 'a@b.com');
  });

  test('resendConfirmation returns typed rate-limit failures', () async {
    server.resendRateLimitSeconds = 45;
    final limited = await repo.resendConfirmation(id('a@b.com'));
    expect(limited.isSuccess, isFalse);
    expect(limited.failureOrNull, isA<CloudRateLimitFailure>());
    server.resendRateLimitSeconds = 0;
    expect((await repo.resendConfirmation(id('a@b.com'))).isSuccess, isTrue);
  });

  test('sendOtp and verifyOtp work for phone sign-in', () async {
    await repo.signUp(identifier: id('09121234567'), password: 'secret1');
    expect(
      (await repo.sendOtp(
        identifier: id('09121234567'),
        createUser: false,
      )).isSuccess,
      isTrue,
    );
    expect(
      (await repo.verifyOtp(
        identifier: id('09121234567'),
        code: '123456',
      )).isSuccess,
      isTrue,
    );
    expect(repo.isAuthenticated, isTrue);
    expect(tokenStore.session?.user.phone, '+989121234567');
  });
}
