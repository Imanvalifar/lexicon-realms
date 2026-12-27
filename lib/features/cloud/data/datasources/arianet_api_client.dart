import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:lexicon_realms/core/error/failures.dart';
import 'package:lexicon_realms/features/cloud/data/config/cloud_config.dart';
import 'package:lexicon_realms/features/cloud/domain/entities/auth_identifier.dart';
import 'package:lexicon_realms/features/cloud/domain/entities/cloud_models.dart';

final class CloudApiException implements Exception {
  const CloudApiException(this.failure);

  final CloudFailure failure;

  @override
  String toString() => 'CloudApiException(${failure.code}: ${failure.message})';
}

final class ArianetApiClient {
  ArianetApiClient({
    http.Client? httpClient,
    String baseUrl = CloudConfig.baseUrl,
    String anonKey = CloudConfig.anonKey,
    this.requestTimeout = CloudConfig.requestTimeout,
    this.resumingRetryDelay = CloudConfig.resumingRetryDelay,
  })  : _http = httpClient ?? http.Client(),
        _baseUrl = baseUrl,
        _anonKey = anonKey;

  final http.Client _http;
  final String _baseUrl;
  final String _anonKey;
  final Duration requestTimeout;
  final Duration resumingRetryDelay;

  Future<AuthOutcome> signUp({
    required AuthIdentifier identifier,
    required String password,
  }) async {
    final response = await _send(
      'POST',
      '/auth/v1/signup',
      auth: true,
      body: {...identifier.payload, 'password': password},
    );
    if (_isOk(response)) {
      final json = _json(response);
      if (json['access_token'] is String) {
        return AuthOutcome(session: _sessionFromJson(json));
      }
      return const AuthOutcome(needsConfirmation: true);
    }
    _throwFor(response, auth: true);
  }

  Future<CloudSession> signIn({
    required AuthIdentifier identifier,
    required String password,
  }) async {
    final response = await _send(
      'POST',
      '/auth/v1/token',
      query: {'grant_type': 'password'},
      auth: true,
      body: {...identifier.payload, 'password': password},
    );
    if (_isOk(response)) return _sessionFromJson(_json(response));
    _throwFor(response, auth: true);
  }

  Future<void> sendOtp({
    required AuthIdentifier identifier,
    required bool createUser,
  }) async {
    final response = await _send(
      'POST',
      '/auth/v1/otp',
      auth: true,
      body: {...identifier.payload, 'create_user': createUser},
    );
    if (_isOk(response)) {
      final messageId = _json(response)['message_id'];
      if (identifier.isPhone && messageId is String && messageId.isEmpty) {
        throw CloudApiException(
          CloudAuthFailure(
            createUser
                ? 'SMS could not be sent. Please try again shortly.'
                : 'No account found for this phone number',
            code: createUser ? 'otp_not_sent' : 'account_not_found',
          ),
        );
      }
      return;
    }
    _throwFor(response, auth: true);
  }

  Future<CloudSession> verifyOtp({
    required AuthIdentifier identifier,
    required String code,
  }) async {
    final response = await _send(
      'POST',
      '/auth/v1/verify',
      auth: true,
      body: {
        'type': identifier.verificationType,
        ...identifier.payload,
        'token': code,
      },
    );
    if (_isOk(response)) return _sessionFromJson(_json(response));
    _throwFor(response, auth: true);
  }

  Future<void> updatePhone({
    required String accessToken,
    required String phone,
  }) async {
    final response = await _send(
      'PUT',
      '/auth/v1/user',
      auth: true,
      accessToken: accessToken,
      body: {'phone': phone},
    );
    if (_isOk(response)) return;
    _throwFor(response, auth: true);
  }

  Future<CloudSession> verifyPhoneChange({
    required String phone,
    required String token,
  }) async {
    final response = await _send(
      'POST',
      '/auth/v1/verify',
      auth: true,
      body: {'type': 'phone_change', 'phone': phone, 'token': token},
    );
    if (_isOk(response)) return _sessionFromJson(_json(response));
    _throwFor(response, auth: true);
  }

  Future<void> resendConfirmation(AuthIdentifier identifier) async {
    final response = await _send(
      'POST',
      '/auth/v1/resend',
      auth: true,
      body: {'type': identifier.resendType, ...identifier.payload},
    );
    if (_isOk(response)) {
      final messageId = _json(response)['message_id'];
      if (identifier.isPhone && messageId is String && messageId.isEmpty) {
        throw const CloudApiException(
          CloudAuthFailure(
            'No account found for this phone number',
            code: 'account_not_found',
          ),
        );
      }
      return;
    }
    _throwFor(response, auth: true);
  }

  Future<CloudSession> refresh(String refreshToken) async {
    final response = await _send(
      'POST',
      '/auth/v1/token',
      query: {'grant_type': 'refresh_token'},
      auth: true,
      body: {'refresh_token': refreshToken},
    );
    if (_isOk(response)) return _sessionFromJson(_json(response));
    _throwFor(response, auth: true);
  }

  Future<void> logout(String accessToken) async {
    final response = await _send(
      'POST',
      '/auth/v1/logout',
      query: {'scope': 'local'},
      auth: true,
      accessToken: accessToken,
    );
    if (_isOk(response) || response.statusCode == 401) return;
    _throwFor(response, auth: true);
  }

  Future<void> recover(String email) async {
    final response = await _send(
      'POST',
      '/auth/v1/recover',
      auth: true,
      body: {'email': email},
    );
    if (_isOk(response)) return;
    _throwFor(response, auth: true);
  }

  Future<void> changePassword({
    required String accessToken,
    required String password,
  }) async {
    final response = await _send(
      'PUT',
      '/auth/v1/user',
      auth: true,
      accessToken: accessToken,
      body: {'password': password},
    );
    if (_isOk(response)) return;
    _throwFor(response, auth: true);
  }

  Future<void> notifyLogin(String accessToken) async {
    final response = await _send(
      'POST',
      '/functions/v1/notify-login',
      auth: true,
      accessToken: accessToken,
      body: const <String, dynamic>{},
      timeout: CloudConfig.notificationTimeout,
    );
    if (_isOk(response)) return;
    _throwFor(response, auth: true);
  }

  Future<CloudUser> getUser(String accessToken) async {
    final response = await _send(
      'GET',
      '/auth/v1/user',
      auth: true,
      accessToken: accessToken,
    );
    if (_isOk(response)) return _userFromJson(_json(response));
    _throwFor(response, auth: true);
  }

  Future<List<CloudDocument>> fetchDocuments({
    required String accessToken,
    required String userId,
  }) async {
    final response = await _send(
      'GET',
      '/rest/v1/user_documents',
      query: {
        'select': 'doc_key,payload,version,updated_at,client_id',
        'user_id': 'eq.$userId',
      },
      accessToken: accessToken,
    );
    if (!_isOk(response)) _throwFor(response);
    final decoded = _decodeBody(response);
    if (decoded is! List) return const [];
    return decoded
        .whereType<Map>()
        .map((raw) => _documentFromJson(Map<String, dynamic>.from(raw)))
        .whereType<CloudDocument>()
        .toList(growable: false);
  }

  Future<CloudDocument?> fetchDocument({
    required String accessToken,
    required String userId,
    required CloudDoc doc,
  }) async {
    final response = await _send(
      'GET',
      '/rest/v1/user_documents',
      query: {
        'select': 'doc_key,payload,version,updated_at,client_id',
        'user_id': 'eq.$userId',
        'doc_key': 'eq.${doc.wireName}',
      },
      accessToken: accessToken,
    );
    if (!_isOk(response)) _throwFor(response);
    final decoded = _decodeBody(response);
    if (decoded is! List || decoded.isEmpty || decoded.first is! Map) {
      return null;
    }
    return _documentFromJson(Map<String, dynamic>.from(decoded.first as Map));
  }

  Future<CloudDocument> insertDocument({
    required String accessToken,
    required String userId,
    required CloudDoc doc,
    required Map<String, dynamic> payload,
    required String clientId,
  }) async {
    final response = await _send(
      'POST',
      '/rest/v1/user_documents',
      accessToken: accessToken,
      headers: const {'Prefer': 'return=representation'},
      body: {
        'user_id': userId,
        'doc_key': doc.wireName,
        'payload': payload,
        'version': 1,
        'client_id': clientId,
      },
    );
    if (_isOk(response)) {
      final decoded = _decodeBody(response);
      if (decoded is List && decoded.isNotEmpty && decoded.first is Map) {
        final inserted =
            _documentFromJson(Map<String, dynamic>.from(decoded.first as Map));
        if (inserted != null) return inserted;
      }
      throw const CloudApiException(
        CloudSyncFailure('Unexpected cloud response', code: 'invalid_response'),
      );
    }
    if (response.statusCode == 409) {
      throw const CloudApiException(
        CloudSyncFailure('Document already exists', code: 'conflict'),
      );
    }
    _throwFor(response);
  }

  Future<CloudDocument?> updateDocument({
    required String accessToken,
    required String userId,
    required CloudDoc doc,
    required Map<String, dynamic> payload,
    required int expectedVersion,
    required int newVersion,
    required String clientId,
  }) async {
    final response = await _send(
      'PATCH',
      '/rest/v1/user_documents',
      query: {
        'user_id': 'eq.$userId',
        'doc_key': 'eq.${doc.wireName}',
        'version': 'eq.$expectedVersion',
      },
      accessToken: accessToken,
      headers: const {'Prefer': 'return=representation'},
      body: {
        'payload': payload,
        'version': newVersion,
        'client_id': clientId,
      },
    );
    if (!_isOk(response)) _throwFor(response);
    final decoded = _decodeBody(response);
    if (decoded is List && decoded.isNotEmpty && decoded.first is Map) {
      return _documentFromJson(Map<String, dynamic>.from(decoded.first as Map));
    }
    return null;
  }

  Future<http.Response> _send(
    String method,
    String path, {
    Map<String, String>? query,
    Map<String, dynamic>? body,
    String? accessToken,
    Map<String, String>? headers,
    bool auth = false,
    Duration? timeout,
  }) async {
    final uri = Uri.parse('$_baseUrl$path').replace(queryParameters: query);
    final requestHeaders = <String, String>{
      'apikey': _anonKey,
      'Accept': 'application/json',
      if (body != null) 'Content-Type': 'application/json',
      if (accessToken != null) 'Authorization': 'Bearer $accessToken',
      ...?headers,
    };
    final encodedBody = body == null ? null : jsonEncode(body);

    var attempt = 0;
    while (true) {
      http.Response response;
      try {
        final future = switch (method) {
          'GET' => _http.get(uri, headers: requestHeaders),
          'POST' => _http.post(uri, headers: requestHeaders, body: encodedBody),
          'PATCH' => _http.patch(uri, headers: requestHeaders, body: encodedBody),
          'PUT' => _http.put(uri, headers: requestHeaders, body: encodedBody),
          'DELETE' => _http.delete(uri, headers: requestHeaders),
          _ => throw ArgumentError.value(method, 'method'),
        };
        response = await future.timeout(timeout ?? requestTimeout);
      } on TimeoutException {
        throw const CloudApiException(
          CloudNetworkFailure('The cloud took too long to respond', code: 'timeout'),
        );
      } on SocketException {
        throw const CloudApiException(
          CloudNetworkFailure('No internet connection', code: 'offline'),
        );
      } on http.ClientException {
        throw const CloudApiException(
          CloudNetworkFailure('No internet connection', code: 'offline'),
        );
      }

      if (response.statusCode == 503 && attempt == 0) {
        final code = _errorCode(response);
        if (code == 'project_resuming') {
          attempt++;
          await Future<void>.delayed(resumingRetryDelay);
          continue;
        }
      }
      return response;
    }
  }

  bool _isOk(http.Response response) =>
      response.statusCode >= 200 && response.statusCode < 300;

  dynamic _decodeBody(http.Response response) {
    if (response.bodyBytes.isEmpty) return null;
    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } catch (_) {
      return null;
    }
  }

  Map<String, dynamic> _json(http.Response response) {
    final decoded = _decodeBody(response);
    return decoded is Map ? Map<String, dynamic>.from(decoded) : const {};
  }

  String? _errorCode(http.Response response) {
    final json = _json(response);
    final code = json['error_code'] ?? json['code'];
    return code is String ? code : null;
  }

  Never _throwFor(http.Response response, {bool auth = false}) {
    final json = _json(response);
    final code = _errorCode(response);
    final rawMessage = json['msg'] ?? json['message'] ?? json['error_description'];
    final message = rawMessage is String && rawMessage.isNotEmpty ? rawMessage : null;
    final status = response.statusCode;

    if (status == 401) {
      throw CloudApiException(
        CloudAuthFailure(message ?? 'Session expired', code: 'unauthorized'),
      );
    }
    if (status == 400 || status == 422 || (auth && status == 403)) {
      throw CloudApiException(
        CloudAuthFailure(
          message ?? 'Authentication failed',
          code: code ?? (status == 403 ? 'forbidden' : 'validation_failed'),
        ),
      );
    }
    if (status == 429) {
      throw CloudApiException(
        CloudRateLimitFailure(
          message ?? 'Too many requests, please try again shortly',
          code: code ?? 'rate_limit_exceeded',
        ),
      );
    }
    if (status == 409) {
      throw CloudApiException(
        CloudSyncFailure(message ?? 'Document conflict', code: code ?? 'conflict'),
      );
    }
    if (status == 404 && code == 'PGRST205') {
      throw const CloudApiException(
        CloudUnavailableFailure(
          'Cloud tables are not set up yet',
          code: 'table_missing',
        ),
      );
    }
    if (status == 402 || status == 403) {
      throw CloudApiException(
        CloudUnavailableFailure(
          message ?? 'Cloud service is unavailable',
          code: code ?? 'unavailable',
        ),
      );
    }
    if (status == 503) {
      throw CloudApiException(
        CloudNetworkFailure(
          message ?? 'Cloud service is starting up, try again shortly',
          code: code ?? 'unavailable',
        ),
      );
    }
    throw CloudApiException(
      CloudNetworkFailure(message ?? 'Cloud request failed', code: code ?? 'http_$status'),
    );
  }

  CloudSession _sessionFromJson(Map<String, dynamic> json) {
    final accessToken = json['access_token'];
    final refreshToken = json['refresh_token'];
    final userRaw = json['user'];
    if (accessToken is! String || refreshToken is! String || userRaw is! Map) {
      throw const CloudApiException(
        CloudAuthFailure('Unexpected sign-in response', code: 'invalid_response'),
      );
    }
    final userJson = userRaw['user'] is Map
        ? Map<String, dynamic>.from(userRaw['user'] as Map)
        : Map<String, dynamic>.from(userRaw);
    final user = _userFromJson(userJson);
    final nowSeconds = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final expiresAtSeconds = (json['expires_at'] as num?)?.toInt() ??
        nowSeconds + ((json['expires_in'] as num?)?.toInt() ?? 3600);
    return CloudSession(
      accessToken: accessToken,
      refreshToken: refreshToken,
      expiresAt: DateTime.fromMillisecondsSinceEpoch(
        expiresAtSeconds * 1000,
        isUtc: true,
      ),
      user: user,
    );
  }

  CloudUser _userFromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final email = json['email'];
    if (id is! String || id.isEmpty || email is! String) {
      throw const CloudApiException(
        CloudAuthFailure('Unexpected account response', code: 'invalid_response'),
      );
    }
    return CloudUser(
      id: id,
      email: email,
      phone: json['phone'] is String ? json['phone'] as String : '',
    );
  }

  CloudDocument? _documentFromJson(Map<String, dynamic> json) {
    final key = json['doc_key'];
    if (key is! String) return null;
    final doc = CloudDoc.fromWire(key);
    if (doc == null) return null;
    final payloadRaw = json['payload'];
    final payload = payloadRaw is Map
        ? Map<String, dynamic>.from(payloadRaw)
        : <String, dynamic>{};
    final version = (json['version'] as num?)?.toInt() ?? 1;
    final updatedAt = DateTime.tryParse('${json['updated_at'] ?? ''}')?.toUtc() ??
        DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
    return CloudDocument(
      doc: doc,
      payload: payload,
      version: version,
      updatedAt: updatedAt,
      clientId: '${json['client_id'] ?? ''}',
    );
  }
}
