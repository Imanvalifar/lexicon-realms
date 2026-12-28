import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lexicon_realms/core/error/failures.dart';
import 'package:lexicon_realms/core/result/result.dart';
import 'package:lexicon_realms/core/services/storage_service.dart';
import 'package:lexicon_realms/features/cloud/data/datasources/arianet_api_client.dart';
import 'package:lexicon_realms/features/cloud/data/services/token_store.dart';
import 'package:lexicon_realms/features/cloud/domain/entities/auth_identifier.dart';
import 'package:lexicon_realms/features/cloud/domain/entities/cloud_models.dart';
import 'package:lexicon_realms/features/cloud/domain/repositories/cloud_auth_repository.dart';
import 'package:lexicon_realms/features/cloud/domain/repositories/cloud_sync_repository.dart';
import 'package:lexicon_realms/features/cloud/domain/services/local_sync_source.dart';
import 'package:lexicon_realms/features/cloud/domain/services/login_notifier.dart';

class MemoryStorage implements StorageService {
  final Map<String, String> values = {};

  @override
  String? readString(String key) => values[key];

  @override
  Future<void> writeString(String key, String value) async {
    values[key] = value;
  }

  @override
  bool containsKey(String key) => values.containsKey(key);

  @override
  Future<void> remove(String key) async {
    values.remove(key);
  }
}

class InMemoryTokenStore implements TokenStore {
  CloudSession? session;

  @override
  Future<CloudSession?> read() async => session;

  @override
  Future<void> write(CloudSession value) async {
    session = value;
  }

  @override
  Future<void> clear() async {
    session = null;
  }
}

class FakeLocalSyncSource implements LocalSyncSource {
  final Map<CloudDoc, Map<String, dynamic>> documents = {};
  final List<CloudDoc> writes = [];

  void seed(CloudDoc doc, Map<String, dynamic> payload) {
    documents[doc] = _deepCopy(payload);
  }

  @override
  Future<Map<String, dynamic>> read(CloudDoc doc) async {
    return _deepCopy(documents[doc] ?? _defaultPayload(doc));
  }

  @override
  Future<void> write(CloudDoc doc, Map<String, dynamic> payload) async {
    writes.add(doc);
    documents[doc] = _deepCopy(payload);
  }

  static Map<String, dynamic> _defaultPayload(CloudDoc doc) {
    return switch (doc) {
      CloudDoc.profile => {
          'name': 'Explorer',
          'level': 1,
          'xp': 0,
          'totalXp': 0,
          'coins': 150,
          'gems': 5,
          'streakDays': 0,
          'lastActiveDate': null,
          'longestStreak': 0,
          'totalCorrectAnswers': 0,
          'totalWrongAnswers': 0,
          'totalStagesCompleted': 0,
          'bossesDefeated': 0,
          'bestCombo': 0,
          'perfectStages': 0,
          'encounteredWordIds': <String>[],
          'stageRecords': <String, dynamic>{},
          'unlockedAchievementIds': <String>[],
          'questDate': null,
          'dailyCorrect': 0,
          'dailyStages': 0,
          'dailyReviews': 0,
          'activeAdultCompanionId': 'knight_aldric',
          'activeChildCompanionId': 'animal_bear',
          'unlockedCompanionIds': <String>['knight_aldric', 'animal_bear'],
          'companionLevels': {'shared': 1},
          'ownedShopItemIds': <String>[],
          'equippedItemsByCompanion': <String, dynamic>{},
          'claimedDailyWordDate': null,
        },
      CloudDoc.srs => <String, dynamic>{},
      CloudDoc.vocabulary => {'words': <String, dynamic>{}},
      CloudDoc.reader => {'words': <String, dynamic>{}},
      CloudDoc.settings => {
          'sfxEnabled': true,
          'musicEnabled': true,
          'ttsEnabled': true,
          'persianHintsEnabled': true,
          'localeCode': 'en',
          'worldMode': 'adult',
          'darkMode': true,
          'hasSelectedWorld': false,
          'hasCompletedPlacement': false,
          'userCefrLevel': 'A1',
        },
    };
  }

  static Map<String, dynamic> _deepCopy(Map<String, dynamic> source) =>
      jsonDecode(jsonEncode(source)) as Map<String, dynamic>;
}

class FakeCloudAuthRepository implements CloudAuthRepository {
  CloudSession? session;
  bool restoreCalls = false;
  Result<AuthOutcome>? signUpResult;
  Result<CloudSession>? signInResult;
  Result<CloudSession>? verifyResult;
  Result<void>? sendOtpResult;
  Result<void>? resendResult;
  Result<void>? resetResult;
  Result<void>? changePasswordResult;
  Result<void>? verifyPasswordResult;
  Result<CloudSession>? refreshResult;
  int signOutCalls = 0;
  final List<String> calls = [];

  @override
  CloudSession? get currentSession => session;

  @override
  bool get isAuthenticated => session != null;

  @override
  Future<Result<CloudSession?>> restoreSession() async {
    restoreCalls = true;
    return Success(session);
  }

  @override
  Future<Result<CloudSession>> refreshSession() async {
    final result = refreshResult;
    if (result == null) {
      return const ErrorResult(CloudAuthFailure('No refresh configured'));
    }
    if (result case Success(:final data)) {
      session = data;
    }
    return result;
  }

  @override
  Future<Result<AuthOutcome>> signUp({
    required AuthIdentifier identifier,
    required String password,
  }) async {
    calls.add('signUp:${identifier.value}');
    final result = signUpResult;
    if (result == null) {
      return const ErrorResult(CloudAuthFailure('No signup configured'));
    }
    if (result case Success(:final data)) {
      session = data.session;
    }
    return result;
  }

  @override
  Future<Result<CloudSession>> signIn({
    required AuthIdentifier identifier,
    required String password,
  }) async {
    calls.add('signIn:${identifier.value}');
    final result = signInResult;
    if (result == null) {
      return const ErrorResult(CloudAuthFailure('No signin configured'));
    }
    if (result case Success(:final data)) {
      session = data;
    }
    return result;
  }

  @override
  Future<Result<void>> sendOtp({
    required AuthIdentifier identifier,
    required bool createUser,
  }) async {
    calls.add('sendOtp:${identifier.value}:$createUser');
    return sendOtpResult ?? const Success(null);
  }

  @override
  Future<Result<CloudSession>> verifyOtp({
    required AuthIdentifier identifier,
    required String code,
  }) async {
    calls.add('verify:${identifier.value}:$code');
    final result = verifyResult;
    if (result == null) {
      return const ErrorResult(CloudAuthFailure('No verification configured'));
    }
    if (result case Success(:final data)) {
      session = data;
    }
    return result;
  }

  @override
  Future<Result<void>> resendConfirmation(AuthIdentifier identifier) async {
    calls.add('resend:${identifier.value}');
    return resendResult ?? const Success(null);
  }

  @override
  Future<Result<CloudUser>> updatePhone(String phone) async {
    calls.add('updatePhone:$phone');
    final active = session;
    if (active == null) {
      return const ErrorResult(CloudAuthFailure('Not signed in'));
    }
    final user = CloudUser(id: active.user.id, email: active.user.email, phone: phone);
    session = CloudSession(
      accessToken: active.accessToken,
      refreshToken: active.refreshToken,
      expiresAt: active.expiresAt,
      user: user,
    );
    return Success(user);
  }

  @override
  Future<Result<CloudUser>> verifyPhoneChange({
    required String phone,
    required String code,
  }) async {
    calls.add('verifyPhone:$phone:$code');
    final active = session;
    if (active == null) {
      return const ErrorResult(CloudAuthFailure('Not signed in'));
    }
    if (code != '123456') {
      return const ErrorResult(CloudAuthFailure('Invalid code', code: 'otp_expired'));
    }
    final user = CloudUser(id: active.user.id, email: active.user.email, phone: phone);
    session = CloudSession(
      accessToken: active.accessToken,
      refreshToken: active.refreshToken,
      expiresAt: active.expiresAt,
      user: user,
    );
    return Success(user);
  }

  @override
  Future<Result<void>> signOut() async {
    calls.add('signOut');
    signOutCalls++;
    session = null;
    return const Success(null);
  }

  @override
  Future<Result<void>> requestPasswordReset(String email) async {
    calls.add('reset:$email');
    return resetResult ?? const Success(null);
  }

  @override
  Future<Result<void>> changePassword(String newPassword) async {
    calls.add('changePassword');
    return changePasswordResult ?? const Success(null);
  }

  @override
  Future<Result<void>> verifyPassword(String password) async {
    calls.add('verifyPassword');
    return verifyPasswordResult ??
        const ErrorResult(CloudAuthFailure('No verification configured'));
  }
}

class FakeLoginNotifier implements LoginNotifier {
  final List<String> calls = [];
  bool shouldFail = false;

  @override
  Future<void> notifyLogin(CloudSession session) async {
    calls.add(session.user.email);
    if (shouldFail) throw StateError('offline');
  }
}

class FakeCloudSyncRepository implements CloudSyncRepository {
  bool localProgress = false;
  bool remoteProgress = false;
  Result<SyncReport>? nextResult;
  int syncCalls = 0;
  Completer<Result<SyncReport>>? pendingSync;
  final List<FirstSyncPolicy> policies = [];

  @override
  Future<Result<bool>> hasLocalProgress() async => Success(localProgress);

  @override
  Future<Result<bool>> hasRemoteProgress(CloudSession session) async =>
      Success(remoteProgress);

  @override
  Future<Result<SyncReport>> sync(
    CloudSession session, {
    FirstSyncPolicy policy = FirstSyncPolicy.merge,
  }) async {
    syncCalls++;
    policies.add(policy);
    final pending = pendingSync;
    if (pending != null) return pending.future;
    final result = nextResult;
    if (result != null) return result;
    return Success(SyncReport(
      uploaded: const [],
      downloaded: const [],
      merged: const [],
      syncedAt: DateTime.now(),
    ));
  }
}

class FakeArianetServer {
  FakeArianetServer();

  final Map<String, String> passwords = {};
  final Map<String, String> emailToId = {};
  final Map<String, String> idToEmail = {};
  final Map<String, String> phoneToId = {};
  final Map<String, String> idToPhone = {};
  final Map<String, String> phones = {};
  final Map<String, String> newPhones = {};
  final Map<String, String> accessTokens = {};
  final Map<String, String> refreshTokens = {};
  final Set<String> expiredTokens = {};
  final Map<String, Map<String, Map<String, dynamic>>> documents = {};
  final List<String> requests = [];
  bool autoConfirmSignup = true;
  final Set<String> confirmedEmails = {};
  final Set<String> confirmedPhones = {};
  final Map<String, String> emailCodes = {};
  final Map<String, String> phoneCodes = {};
  String nextEmailCode = '123456';
  int resendRateLimitSeconds = 0;
  bool offline = false;
  int transientResumingResponses = 0;
  int conflictOnNextPatch = 0;
  int failWritesAfter = -1;
  Completer<void>? holdNextPatch;
  Completer<void>? holdNextFetch;
  int _sequence = 0;

  http.Client get client => MockClient(_handle);

  int get writeCount => requests
      .where((r) => r.startsWith('POST /rest') || r.startsWith('PATCH /rest'))
      .length;

  void seedDocument(String userId, CloudDoc doc, Map<String, dynamic> payload,
      {int version = 1}) {
    documents.putIfAbsent(userId, () => {})[doc.wireName] = {
      'user_id': userId,
      'doc_key': doc.wireName,
      'payload': payload,
      'version': version,
      'client_id': 'other-device',
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    };
  }

  Future<http.Response> _handle(http.Request request) async {
    final path = request.url.path;
    requests.add('${request.method} $path');
    if (offline) throw http.ClientException('offline');
    if (path == '/rest/v1/user_documents' &&
        (request.method == 'POST' || request.method == 'PATCH')) {
      if (failWritesAfter == 0) throw http.ClientException('offline');
      if (failWritesAfter > 0) failWritesAfter--;
    }

    if (path.startsWith('/rest') && request.method == 'GET') {
      final hold = holdNextFetch;
      if (hold != null) {
        holdNextFetch = null;
        await hold.future;
      }
    }
    if (path.startsWith('/rest') && request.method == 'PATCH') {
      final hold = holdNextPatch;
      if (hold != null) {
        holdNextPatch = null;
        await hold.future;
      }
    }

    if (_header(request, 'apikey') != FakeArianetServerConfig.anonKey) {
      return _json(401, {'code': 'invalid_api_key', 'message': 'bad key'});
    }

    if (path == '/auth/v1/signup' && request.method == 'POST') {
      return _signUp(request);
    }
    if (path == '/auth/v1/token' && request.method == 'POST') {
      final grant = request.url.queryParameters['grant_type'];
      return grant == 'refresh_token'
          ? _refresh(request)
          : _passwordGrant(request);
    }
    if (path == '/auth/v1/logout' && request.method == 'POST') {
      return http.Response('', 204);
    }
    if (path == '/auth/v1/recover' && request.method == 'POST') {
      return _json(200, {});
    }
    if (path == '/auth/v1/otp' && request.method == 'POST') {
      return _sendOtp(request);
    }
    if (path == '/auth/v1/verify' && request.method == 'POST') {
      return _verifyEmail(request);
    }
    if (path == '/auth/v1/resend' && request.method == 'POST') {
      return _resendConfirmation(request);
    }
    if (path == '/auth/v1/user' && request.method == 'PUT') {
      return _changePassword(request);
    }
    if (path == '/auth/v1/user' && request.method == 'GET') {
      final userId = _authenticatedUser(request);
      if (userId == null) return _json(401, {'code': 'invalid_token'});
      final email = idToEmail[userId]!;
      return _json(200, {
        'id': userId,
        'email': email,
        'phone': phones[email] ?? '',
      });
    }
    if (path == '/functions/v1/notify-login' && request.method == 'POST') {
      final userId = _authenticatedUser(request);
      if (userId == null) {
        return _json(401, {'error_code': 'unauthorized', 'msg': 'sign in first'});
      }
      return _json(200, {
        'event': 'login',
        'results': [
          {'channel': 'email', 'status': 'skipped'},
          {'channel': 'sms', 'status': 'skipped'},
        ],
      });
    }

    final userId = _authenticatedUser(request);
    if (userId == null) {
      return _json(401, {
        'code': 'invalid_token',
        'message': 'invalid or expired token',
      });
    }

    if (path == '/rest/v1/user_documents') {
      switch (request.method) {
        case 'GET':
          return _listDocuments(request, userId);
        case 'POST':
          return _insertDocument(request, userId);
        case 'PATCH':
          return _updateDocument(request, userId);
      }
    }
    return _json(404, {'code': 'not_found', 'message': 'no route $path'});
  }

  http.Response _signUp(http.Request request) {
    final body = jsonDecode(request.body) as Map<String, dynamic>;
    final isPhone = body['phone'] is String;
    final identifier =
        isPhone ? body['phone'] as String : body['email'] as String;
    final password = body['password'] as String;
    final registry = isPhone ? phoneToId : emailToId;
    if (registry.containsKey(identifier)) {
      return _json(422, {
        'error_code': 'user_already_exists',
        'msg': 'User already registered',
      });
    }
    if (password.length < 6) {
      return _json(422, {'error_code': 'weak_password', 'msg': 'Weak password'});
    }
    final id = _newId('user');
    passwords[identifier] = password;
    registry[identifier] = id;
    if (isPhone) {
      idToPhone[id] = identifier;
      idToEmail[id] = '';
    } else {
      idToEmail[id] = identifier;
    }
    if (!autoConfirmSignup) {
      if (isPhone) {
        phoneCodes[identifier] = nextEmailCode;
      } else {
        emailCodes[identifier] = nextEmailCode;
      }
      return _json(200, {
        'id': id,
        if (isPhone) 'phone': identifier else 'email': identifier,
        'role': 'authenticated',
      });
    }
    if (isPhone) {
      confirmedPhones.add(identifier);
    } else {
      confirmedEmails.add(identifier);
    }
    return _json(200, _sessionJson(id, isPhone ? '' : identifier, isPhone ? identifier : ''));
  }

  http.Response _sendOtp(http.Request request) {
    final body = jsonDecode(request.body) as Map<String, dynamic>;
    final isPhone = body['phone'] is String;
    final identifier =
        isPhone ? body['phone'] as String : body['email'] as String;
    final createUser = body['create_user'] != false;
    final registry = isPhone ? phoneToId : emailToId;
    if (!registry.containsKey(identifier)) {
      if (!createUser) {
        return _json(200, {
          'message_id': '',
          'channel': isPhone ? 'sms' : 'email',
          if (isPhone) 'phone': identifier else 'email': identifier,
        });
      }
      final id = _newId('user');
      registry[identifier] = id;
      passwords[identifier] = '';
      if (isPhone) {
        idToPhone[id] = identifier;
        idToEmail[id] = '';
      } else {
        idToEmail[id] = identifier;
      }
    }
    if (isPhone) {
      phoneCodes[identifier] = nextEmailCode;
    } else {
      emailCodes[identifier] = nextEmailCode;
    }
    final now = DateTime.now().toUtc();
    return _json(200, {
      'message_id': isPhone ? 'msg-$identifier' : '',
      'channel': isPhone ? 'sms' : 'email',
      if (isPhone) 'phone': identifier else 'email': identifier,
      'sent_at': now.toIso8601String(),
      'expires_at': now.add(const Duration(minutes: 5)).toIso8601String(),
      'expires_in': 300,
    });
  }

  http.Response _verifyEmail(http.Request request) {
    final body = jsonDecode(request.body) as Map<String, dynamic>;
    final type = body['type'];
    if (type == 'phone_change' && body['phone'] is String) {
      final phone = body['phone'] as String;
      String? email;
      for (final entry in newPhones.entries) {
        if (entry.value == phone) {
          email = entry.key;
          break;
        }
      }
      final pending = email == null ? null : newPhones.remove(email);
      if (pending == null || body['token'] != nextEmailCode) {
        return _json(403, {
          'error_code': 'otp_expired',
          'msg': 'Token has expired or is invalid',
        });
      }
      phones[email!] = pending;
      return _json(200, _sessionJson(emailToId[email]!, email));
    }
    if (type == 'sms' && body['phone'] is String) {
      final phone = body['phone'] as String;
      final expected = phoneCodes[phone];
      if (expected == null || body['token'] != expected) {
        return _json(403, {
          'error_code': 'otp_expired',
          'msg': 'Token has expired or is invalid',
        });
      }
      phoneCodes.remove(phone);
      confirmedPhones.add(phone);
      return _json(200, _sessionJson(phoneToId[phone]!, '', phone));
    }
    if (type != 'email' || body['email'] is! String) {
      return _json(400, {
        'error_code': 'validation_failed',
        'msg': 'Invalid verification request',
      });
    }
    final email = body['email'] as String;
    final expected = emailCodes[email];
    if (expected == null || body['token'] != expected) {
      return _json(403, {
        'error_code': 'otp_expired',
        'msg': 'Token has expired or is invalid',
      });
    }
    emailCodes.remove(email);
    confirmedEmails.add(email);
    return _json(200, _sessionJson(emailToId[email]!, email));
  }

  http.Response _resendConfirmation(http.Request request) {
    final body = jsonDecode(request.body) as Map<String, dynamic>;
    final type = body['type'];
    final isPhone = type == 'sms' && body['phone'] is String;
    final isEmail = type == 'signup' && body['email'] is String;
    if (!isPhone && !isEmail) {
      return _json(400, {
        'error_code': 'validation_failed',
        'msg': 'Invalid resend request',
      });
    }
    if (resendRateLimitSeconds > 0) {
      return _json(429, {
        'error_code': 'over_email_send_rate_limit',
        'msg':
            'For security purposes, you can only request this after $resendRateLimitSeconds seconds.',
      });
    }
    final identifier = isPhone
        ? body['phone'] as String
        : body['email'] as String;
    if (isPhone && phoneToId.containsKey(identifier)) {
      phoneCodes[identifier] = nextEmailCode;
    } else if (isEmail && emailToId.containsKey(identifier)) {
      emailCodes[identifier] = nextEmailCode;
    }
    final now = DateTime.now().toUtc();
    return _json(200, {
      'message_id': isPhone ? 'msg-$identifier' : '',
      'channel': isPhone ? 'sms' : 'email',
      if (isPhone) 'phone': identifier else 'email': identifier,
      'sent_at': now.toIso8601String(),
      'expires_at': now.add(const Duration(minutes: 5)).toIso8601String(),
      'expires_in': 300,
    });
  }

  http.Response _passwordGrant(http.Request request) {
    final body = jsonDecode(request.body) as Map<String, dynamic>;
    final isPhone = body['phone'] is String;
    final identifier =
        isPhone ? body['phone'] as String : body['email'] as String;
    final password = body['password'] as String;
    if (passwords[identifier] != password) {
      return _json(400, {
        'error_code': 'invalid_credentials',
        'msg': 'Invalid login credentials',
      });
    }
    final confirmed = isPhone
        ? confirmedPhones.contains(identifier)
        : confirmedEmails.contains(identifier);
    if (!confirmed) {
      return _json(400, {
        'error_code': isPhone ? 'phone_not_confirmed' : 'email_not_confirmed',
        'msg': isPhone ? 'Phone not confirmed' : 'Email not confirmed',
      });
    }
    final id = isPhone ? phoneToId[identifier]! : emailToId[identifier]!;
    return _json(200, _sessionJson(id, isPhone ? '' : identifier, isPhone ? identifier : ''));
  }

  http.Response _refresh(http.Request request) {
    final body = jsonDecode(request.body) as Map<String, dynamic>;
    final token = body['refresh_token'] as String;
    final userId = refreshTokens.remove(token);
    if (userId == null) {
      return _json(400, {
        'error_code': 'refresh_token_already_used',
        'msg': 'Invalid refresh token',
      });
    }
    return _json(200, _sessionJson(
      userId,
      idToEmail[userId] ?? '',
      idToPhone[userId] ?? '',
    ));
  }

  http.Response _changePassword(http.Request request) {
    final userId = _authenticatedUser(request);
    if (userId == null) {
      return _json(401, {'code': 'invalid_token'});
    }
    final body = jsonDecode(request.body) as Map<String, dynamic>;
    final email = idToEmail[userId]!;
    if (body['phone'] is String) {
      newPhones[email] = body['phone'] as String;
      return _json(200, {
        'id': userId,
        'email': email,
        'phone': phones[email] ?? '',
        'new_phone': newPhones[email],
      });
    }
    passwords[email] = body['password'] as String;
    return _json(200, {'id': userId, 'email': email, 'phone': phones[email] ?? ''});
  }

  Map<String, dynamic> _sessionJson(
    String userId,
    String email, [
    String phone = '',
  ]) {
    _sequence++;
    final access = 'access-$userId-$_sequence';
    final refresh = 'refresh-$userId-$_sequence';
    accessTokens[access] = userId;
    refreshTokens[refresh] = userId;
    final expiresAt = DateTime.now().add(const Duration(hours: 1));
    return {
      'access_token': access,
      'token_type': 'bearer',
      'expires_in': 3600,
      'expires_at': expiresAt.millisecondsSinceEpoch ~/ 1000,
      'refresh_token': refresh,
      'user': {
        'id': userId,
        'email': email,
        'role': 'authenticated',
        'phone': phones[email] ?? phone,
      },
    };
  }

  String? _authenticatedUser(http.Request request) {
    final header = _header(request, 'Authorization');
    if (header == null || !header.startsWith('Bearer ')) return null;
    final token = header.substring('Bearer '.length);
    if (expiredTokens.contains(token)) return null;
    return accessTokens[token];
  }

  String? _header(http.Request request, String name) {
    for (final entry in request.headers.entries) {
      if (entry.key.toLowerCase() == name.toLowerCase()) return entry.value;
    }
    return null;
  }

  http.Response _listDocuments(http.Request request, String userId) {
    final docFilter = _eqFilter(request.url.queryParameters['doc_key']);
    final rows = (documents[userId] ?? {}).values
        .where((row) => docFilter == null || row['doc_key'] == docFilter)
        .map((row) => _publicRow(row))
        .toList();
    return _json(200, rows);
  }

  http.Response _insertDocument(http.Request request, String userId) {
    final body = jsonDecode(request.body) as Map<String, dynamic>;
    if (body['user_id'] != userId) {
      return _json(403, {
        'code': '42501',
        'message': 'new row violates row-level security policy',
      });
    }
    final key = body['doc_key'] as String;
    final userDocs = documents.putIfAbsent(userId, () => {});
    if (userDocs.containsKey(key)) {
      return _json(409, {'code': '23505', 'message': 'duplicate key value'});
    }
    userDocs[key] = {
      'user_id': userId,
      'doc_key': key,
      'payload': body['payload'],
      'version': (body['version'] as num?)?.toInt() ?? 1,
      'client_id': body['client_id'] ?? '',
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    };
    return _json(201, [_publicRow(userDocs[key]!)]);
  }

  http.Response _updateDocument(http.Request request, String userId) {
    if (transientResumingResponses > 0) {
      transientResumingResponses--;
      return _json(503, {'code': 'project_resuming'});
    }
    final body = jsonDecode(request.body) as Map<String, dynamic>;
    final key = _eqFilter(request.url.queryParameters['doc_key']);
    final expectedVersion =
        int.tryParse(_eqFilter(request.url.queryParameters['version']) ?? '');
    final userDocs = documents[userId] ?? {};
    final row = userDocs[key];
    if (row == null || row['version'] != expectedVersion) {
      return _json(200, []);
    }
    if (conflictOnNextPatch > 0) {
      conflictOnNextPatch--;
      row['version'] = (row['version'] as int) + 1;
      row['client_id'] = 'concurrent-device';
      row['updated_at'] = DateTime.now().toUtc().toIso8601String();
      return _json(200, []);
    }
    row['payload'] = body['payload'];
    row['version'] = body['version'];
    row['client_id'] = body['client_id'] ?? '';
    row['updated_at'] = DateTime.now().toUtc().toIso8601String();
    return _json(200, [_publicRow(row)]);
  }

  Map<String, dynamic> _publicRow(Map<String, dynamic> row) => {
        'doc_key': row['doc_key'],
        'payload': row['payload'],
        'version': row['version'],
        'updated_at': row['updated_at'],
        'client_id': row['client_id'],
      };

  String? _eqFilter(String? raw) {
    if (raw == null || !raw.startsWith('eq.')) return null;
    return raw.substring(3);
  }

  String _newId(String prefix) => '$prefix-${++_sequence}';

  http.Response _json(int status, Object body) => http.Response(
        jsonEncode(body),
        status,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
}

abstract final class FakeArianetServerConfig {
  static const String anonKey = 'test-anon-key';
  static const String baseUrl = 'https://fake.baas.arianet.app';
}

ArianetApiClient clientFor(FakeArianetServer server) => ArianetApiClient(
      httpClient: server.client,
      baseUrl: FakeArianetServerConfig.baseUrl,
      anonKey: FakeArianetServerConfig.anonKey,
      requestTimeout: const Duration(seconds: 2),
      resumingRetryDelay: Duration.zero,
    );
