import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lexicon_realms/core/error/failures.dart';
import 'package:lexicon_realms/features/cloud/data/datasources/arianet_api_client.dart';
import 'package:lexicon_realms/features/cloud/domain/entities/auth_identifier.dart';
import 'package:lexicon_realms/features/cloud/domain/entities/cloud_models.dart';

import 'fakes.dart';

Matcher throwsCloudFailure<T extends CloudFailure>({String? code}) {
  return throwsA(
    allOf(
      isA<CloudApiException>(),
      predicate<CloudApiException>(
        (e) =>
            e.failure is T && (code == null || e.failure.code == code),
        'CloudApiException with $T${code == null ? '' : '($code)'}',
      ),
    ),
  );
}

AuthIdentifier id(String raw) => AuthIdentifier.tryParse(raw)!;

void main() {
  late FakeArianetServer server;
  late ArianetApiClient api;

  setUp(() {
    server = FakeArianetServer();
    api = clientFor(server);
  });

  group('auth', () {
    test('signUp returns a session when confirmation is off', () async {
      final outcome = await api.signUp(identifier: id('a@b.com'), password: 'secret1');
      expect(outcome.needsConfirmation, isFalse);
      expect(outcome.session, isNotNull);
      expect(outcome.session!.user.email, 'a@b.com');
      expect(outcome.session!.expiresAt.isAfter(DateTime.now()), isTrue);
    });

    test('signUp reports needsConfirmation when confirmation is on',
        () async {
      server.autoConfirmSignup = false;
      final outcome = await api.signUp(identifier: id('a@b.com'), password: 'secret1');
      expect(outcome.needsConfirmation, isTrue);
      expect(outcome.session, isNull);
    });

    test('duplicate signUp maps to user_already_exists', () async {
      await api.signUp(identifier: id('a@b.com'), password: 'secret1');
      await expectLater(
        api.signUp(identifier: id('a@b.com'), password: 'secret1'),
        throwsCloudFailure<CloudAuthFailure>(code: 'user_already_exists'),
      );
    });

    test('wrong password maps to invalid_credentials', () async {
      await api.signUp(identifier: id('a@b.com'), password: 'secret1');
      await expectLater(
        api.signIn(identifier: id('a@b.com'), password: 'wrong-pass'),
        throwsCloudFailure<CloudAuthFailure>(code: 'invalid_credentials'),
      );
    });

    test('signIn, refresh and logout work with rotation', () async {
      await api.signUp(identifier: id('a@b.com'), password: 'secret1');
      final session = await api.signIn(identifier: id('a@b.com'), password: 'secret1');
      final refreshed = await api.refresh(session.refreshToken);
      expect(refreshed.refreshToken, isNot(session.refreshToken));
      await expectLater(
        api.refresh(session.refreshToken),
        throwsCloudFailure<CloudAuthFailure>(code: 'refresh_token_already_used'),
      );
      await api.logout(refreshed.accessToken);
      expect(server.requests, contains('POST /auth/v1/logout'));
    });

    test('changePassword updates the credential', () async {
      await api.signUp(identifier: id('a@b.com'), password: 'secret1');
      final session = await api.signIn(identifier: id('a@b.com'), password: 'secret1');
      await api.changePassword(accessToken: session.accessToken, password: 'newpass1');
      final again = await api.signIn(identifier: id('a@b.com'), password: 'newpass1');
      expect(again.user.email, 'a@b.com');
    });

    test('recover succeeds without leaking account existence', () async {
      await api.recover('nobody@b.com');
      expect(server.requests, contains('POST /auth/v1/recover'));
    });

    test('unconfirmed sign-in maps to email_not_confirmed', () async {
      server.autoConfirmSignup = false;
      await api.signUp(identifier: id('a@b.com'), password: 'secret1');
      await expectLater(
        api.signIn(identifier: id('a@b.com'), password: 'secret1'),
        throwsCloudFailure<CloudAuthFailure>(code: 'email_not_confirmed'),
      );
    });

    test('resendConfirmation sends a signup confirmation email', () async {
      server.autoConfirmSignup = false;
      await api.signUp(identifier: id('a@b.com'), password: 'secret1');
      await api.resendConfirmation(id('a@b.com'));
      expect(server.requests, contains('POST /auth/v1/resend'));
      expect(server.emailCodes['a@b.com'], '123456');
    });

    test('resend rate limit maps to over_email_send_rate_limit', () async {
      server.resendRateLimitSeconds = 57;
      await expectLater(
        api.resendConfirmation(id('a@b.com')),
        throwsCloudFailure<CloudRateLimitFailure>(
          code: 'over_email_send_rate_limit',
        ),
      );
    });

    test('verifyOtp confirms and returns a session, rejects bad codes',
        () async {
      server.autoConfirmSignup = false;
      await api.signUp(identifier: id('a@b.com'), password: 'secret1');
      await expectLater(
        api.verifyOtp(identifier: id('a@b.com'), code: '000000'),
        throwsCloudFailure<CloudAuthFailure>(code: 'otp_expired'),
      );
      final session = await api.verifyOtp(identifier: id('a@b.com'), code: '123456');
      expect(session.user.email, 'a@b.com');
      expect(server.confirmedEmails, contains('a@b.com'));
      final signedIn = await api.signIn(identifier: id('a@b.com'), password: 'secret1');
      expect(signedIn.user.email, 'a@b.com');
    });

    test('notifyLogin calls the login notification function for signed-in users',
        () async {
      await api.signUp(identifier: id('a@b.com'), password: 'secret1');
      final session = await api.signIn(identifier: id('a@b.com'), password: 'secret1');
      await api.notifyLogin(session.accessToken);
      expect(server.requests, contains('POST /functions/v1/notify-login'));
      await expectLater(
        api.notifyLogin('guest-token'),
        throwsCloudFailure<CloudAuthFailure>(code: 'unauthorized'),
      );
    });

    test('updatePhone and verifyPhoneChange confirm a phone number', () async {
      await api.signUp(identifier: id('a@b.com'), password: 'secret1');
      final session = await api.signIn(identifier: id('a@b.com'), password: 'secret1');
      await api.updatePhone(
        accessToken: session.accessToken,
        phone: '+989121234567',
      );
      expect(server.newPhones['a@b.com'], '+989121234567');
      final verified = await api.verifyPhoneChange(
        phone: '+989121234567',
        token: '123456',
      );
      expect(verified.user.phone, '+989121234567');
      expect((await api.getUser(session.accessToken)).phone, '+989121234567');
    });

    test('phone signup and password sign-in work with +98 identifiers', () async {
      final outcome = await api.signUp(
        identifier: id('09121234567'),
        password: 'secret1',
      );
      expect(outcome.session!.user.phone, '+989121234567');
      final session = await api.signIn(
        identifier: id('+989121234567'),
        password: 'secret1',
      );
      expect(session.user.phone, '+989121234567');
      await expectLater(
        api.signIn(
          identifier: id('09121234567'),
          password: 'wrong-pass',
        ),
        throwsCloudFailure<CloudAuthFailure>(code: 'invalid_credentials'),
      );
    });

    test('email OTP sign-in sends and verifies a code', () async {
      await api.signUp(identifier: id('a@b.com'), password: 'secret1');
      await api.sendOtp(identifier: id('a@b.com'), createUser: false);
      expect(server.requests, contains('POST /auth/v1/otp'));
      expect(server.emailCodes['a@b.com'], '123456');
      await expectLater(
        api.verifyOtp(identifier: id('a@b.com'), code: '000000'),
        throwsCloudFailure<CloudAuthFailure>(code: 'otp_expired'),
      );
      final session = await api.verifyOtp(
        identifier: id('a@b.com'),
        code: '123456',
      );
      expect(session.user.email, 'a@b.com');
    });

    test('phone OTP sign-up, resend and verification work', () async {
      server.autoConfirmSignup = false;
      final outcome = await api.signUp(
        identifier: id('09121234567'),
        password: 'secret1',
      );
      expect(outcome.needsConfirmation, isTrue);
      expect(outcome.session, isNull);
      await expectLater(
        api.signIn(
          identifier: id('09121234567'),
          password: 'secret1',
        ),
        throwsCloudFailure<CloudAuthFailure>(code: 'phone_not_confirmed'),
      );
      await api.resendConfirmation(id('09121234567'));
      expect(server.phoneCodes['+989121234567'], '123456');
      final session = await api.verifyOtp(
        identifier: id('09121234567'),
        code: '123456',
      );
      expect(session.user.phone, '+989121234567');
      final signedIn = await api.signIn(
        identifier: id('09121234567'),
        password: 'secret1',
      );
      expect(signedIn.user.phone, '+989121234567');
    });

    test('phone OTP sign-in for an unknown account reports account_not_found',
        () async {
      await expectLater(
        api.sendOtp(identifier: id('09129999999'), createUser: false),
        throwsCloudFailure<CloudAuthFailure>(code: 'account_not_found'),
      );
      await api.sendOtp(identifier: id('09129999999'), createUser: true);
      expect(server.phoneCodes['+989129999999'], '123456');
    });
  });

  group('transport', () {
    test('offline maps to CloudNetworkFailure(offline)', () async {
      server.offline = true;
      await expectLater(
        api.signIn(identifier: id('a@b.com'), password: 'secret1'),
        throwsCloudFailure<CloudNetworkFailure>(code: 'offline'),
      );
    });

    test('503 project_resuming is retried once', () async {
      await api.signUp(identifier: id('a@b.com'), password: 'secret1');
      server.transientResumingResponses = 1;
      final session = await api.signIn(identifier: id('a@b.com'), password: 'secret1');
      expect(session.user.email, 'a@b.com');
    });

    test('missing tables map to CloudUnavailableFailure(table_missing)',
        () async {
      final missing = ArianetApiClient(
        httpClient: MockClient((_) async => http.Response(
              jsonEncode({
                'code': 'PGRST205',
                'message': "Could not find the table 'public.user_documents'",
              }),
              404,
            )),
        baseUrl: FakeArianetServerConfig.baseUrl,
        anonKey: FakeArianetServerConfig.anonKey,
      );
      await expectLater(
        missing.fetchDocuments(accessToken: 't', userId: 'u'),
        throwsCloudFailure<CloudUnavailableFailure>(code: 'table_missing'),
      );
    });
  });

  group('rest documents', () {
    late String userId;
    late String token;

    setUp(() async {
      await api.signUp(identifier: id('a@b.com'), password: 'secret1');
      final session = await api.signIn(identifier: id('a@b.com'), password: 'secret1');
      userId = session.user.id;
      token = session.accessToken;
    });

    test('insert, fetch, update with optimistic versioning', () async {
      final inserted = await api.insertDocument(
        accessToken: token,
        userId: userId,
        doc: CloudDoc.profile,
        payload: {'name': 'Hero'},
        clientId: 'client-1',
      );
      expect(inserted.version, 1);

      await expectLater(
        api.insertDocument(
          accessToken: token,
          userId: userId,
          doc: CloudDoc.profile,
          payload: {'name': 'Hero'},
          clientId: 'client-1',
        ),
        throwsCloudFailure<CloudSyncFailure>(code: 'conflict'),
      );

      final fetched = await api.fetchDocuments(accessToken: token, userId: userId);
      expect(fetched.single.payload['name'], 'Hero');

      final updated = await api.updateDocument(
        accessToken: token,
        userId: userId,
        doc: CloudDoc.profile,
        payload: {'name': 'Hero 2'},
        expectedVersion: 1,
        newVersion: 2,
        clientId: 'client-1',
      );
      expect(updated!.version, 2);

      final conflict = await api.updateDocument(
        accessToken: token,
        userId: userId,
        doc: CloudDoc.profile,
        payload: {'name': 'Stale'},
        expectedVersion: 1,
        newVersion: 2,
        clientId: 'client-1',
      );
      expect(conflict, isNull);

      final single = await api.fetchDocument(
        accessToken: token,
        userId: userId,
        doc: CloudDoc.profile,
      );
      expect(single!.payload['name'], 'Hero 2');
    });

    test('unauthenticated requests fail with CloudAuthFailure', () async {
      await expectLater(
        api.fetchDocuments(accessToken: 'invalid', userId: userId),
        throwsCloudFailure<CloudAuthFailure>(code: 'unauthorized'),
      );
    });
  });
}
