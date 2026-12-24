import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

/// Error raised by the Openjam client. [kind] lets callers distinguish
/// "offline" from "server error" without parsing messages.
class RemoteApiException implements Exception {
  const RemoteApiException(
    this.message, {
    this.kind = RemoteErrorKind.http,
    this.statusCode,
  });

  final String message;
  final RemoteErrorKind kind;
  final int? statusCode;

  @override
  String toString() => 'RemoteApiException($kind, $statusCode): $message';
}

enum RemoteErrorKind { offline, timeout, http, rateLimited, invalidResponse }

/// Sliding-window limiter matching Openjam's documented 60 req/min per IP.
class RequestRateLimiter {
  RequestRateLimiter({
    this.maxRequests = 55,
    this.window = const Duration(minutes: 1),
  });

  final int maxRequests;
  final Duration window;
  final List<DateTime> _timestamps = [];

  Future<void> acquire({DateTime Function()? clock}) async {
    final now = clock?.call() ?? DateTime.now();
    _timestamps.removeWhere((t) => now.difference(t) > window);
    if (_timestamps.length >= maxRequests) {
      final wait = window - now.difference(_timestamps.first);
      if (wait > Duration.zero) await Future<void>.delayed(wait);
    }
    _timestamps.add(clock?.call() ?? DateTime.now());
  }
}

/// Thin HTTP client for the public Openjam REST API (read-only, no API key).
final class RemoteVocabularyDataSource {
  RemoteVocabularyDataSource({
    http.Client? client,
    this.baseUrl = 'https://openjam.amirj4m.com',
    this.timeout = const Duration(seconds: 20),
    RequestRateLimiter? rateLimiter,
  }) : _client = client ?? http.Client(),
       _rateLimiter = rateLimiter ?? RequestRateLimiter();

  final http.Client _client;
  final String baseUrl;
  final Duration timeout;
  final RequestRateLimiter _rateLimiter;

  static const String audioBase = 'https://audio.openjam.amirj4m.com';

  Future<Map<String, dynamic>> fetchMeta() => _getJson('/v1/meta');

  Future<Map<String, dynamic>> fetchManifest() => _getJson('/v1/bulk/manifest');

  Future<Map<String, dynamic>> fetchWord(String query) =>
      _getJson('/v1/words/${Uri.encodeComponent(query.trim().toLowerCase())}');

  Future<Map<String, dynamic>> search({
    required String query,
    String from = 'en',
    String mode = 'prefix',
    int limit = 20,
  }) => _getJson(
    '/v1/search',
    queryParameters: {
      'q': query,
      'from': from,
      'mode': mode,
      'limit': '$limit',
    },
  );

  Future<Map<String, dynamic>> autocomplete({
    required String query,
    String lang = 'en',
    int limit = 10,
  }) => _getJson(
    '/v1/autocomplete',
    queryParameters: {'q': query, 'lang': lang, 'limit': '$limit'},
  );

  Future<Map<String, dynamic>> lookupForm(String query) =>
      _getJson('/v1/lookup', queryParameters: {'q': query});

  Future<Map<String, dynamic>> fetchRandom({
    String? level,
    String lang = 'fa',
  }) =>
      _getJson('/v1/random', queryParameters: {'level': ?level, 'lang': lang});

  Future<Map<String, dynamic>> fetchExpressions({
    String? level,
    int limit = 50,
    int offset = 0,
  }) => _getJson(
    '/v1/expressions',
    queryParameters: {'level': ?level, 'limit': '$limit', 'offset': '$offset'},
  );

  Future<Map<String, dynamic>> fetchCategoryGroups() =>
      _getJson('/v1/categories/groups');

  /// Downloads raw bytes (bulk JSON exports or audio files) with retries.
  Future<List<int>> downloadBytes(String url, {int retries = 2}) async {
    final uri = Uri.parse(url);
    for (var attempt = 0; ; attempt++) {
      try {
        final response = await _client
            .get(uri, headers: const {'Accept-Encoding': 'gzip'})
            .timeout(
              timeout > const Duration(seconds: 30)
                  ? timeout
                  : const Duration(seconds: 60),
            );
        if (response.statusCode != 200) {
          throw RemoteApiException(
            'Download failed (${response.statusCode}) for $url',
            kind: response.statusCode == 429
                ? RemoteErrorKind.rateLimited
                : RemoteErrorKind.http,
            statusCode: response.statusCode,
          );
        }
        return response.bodyBytes;
      } on TimeoutException {
        if (attempt >= retries) {
          throw const RemoteApiException(
            'Download timed out',
            kind: RemoteErrorKind.timeout,
          );
        }
      } on SocketException catch (e) {
        if (attempt >= retries) {
          throw RemoteApiException(
            'Offline: ${e.message}',
            kind: RemoteErrorKind.offline,
          );
        }
      } on http.ClientException catch (e) {
        if (attempt >= retries) {
          throw RemoteApiException(
            'Network error: ${e.message}',
            kind: RemoteErrorKind.offline,
          );
        }
      }
      await Future<void>.delayed(Duration(milliseconds: 400 * (attempt + 1)));
    }
  }

  Future<Map<String, dynamic>> _getJson(
    String path, {
    Map<String, String>? queryParameters,
  }) async {
    await _rateLimiter.acquire();
    final uri = Uri.parse('$baseUrl$path')
        .replace(queryParameters: queryParameters);
    http.Response response;
    try {
      response = await _client
          .get(uri, headers: const {'Accept': 'application/json'})
          .timeout(timeout);
    } on TimeoutException {
      throw const RemoteApiException(
        'Request timed out',
        kind: RemoteErrorKind.timeout,
      );
    } on SocketException catch (e) {
      throw RemoteApiException(
        'Offline: ${e.message}',
        kind: RemoteErrorKind.offline,
      );
    } on http.ClientException catch (e) {
      throw RemoteApiException(
        'Network error: ${e.message}',
        kind: RemoteErrorKind.offline,
      );
    } on HandshakeException catch (e) {
      throw RemoteApiException(
        'TLS error: ${e.message}',
        kind: RemoteErrorKind.offline,
      );
    }

    if (response.statusCode == 429) {
      throw const RemoteApiException(
        'Rate limited by Openjam',
        kind: RemoteErrorKind.rateLimited,
        statusCode: 429,
      );
    }
    if (response.statusCode == 404) {
      throw const RemoteApiException(
        'Not found',
        kind: RemoteErrorKind.http,
        statusCode: 404,
      );
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw RemoteApiException(
        'Server error ${response.statusCode}: ${_truncate(response.body)}',
        kind: RemoteErrorKind.http,
        statusCode: response.statusCode,
      );
    }
    try {
      final decoded = json.decode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const RemoteApiException(
          'Unexpected JSON root',
          kind: RemoteErrorKind.invalidResponse,
        );
      }
      return decoded;
    } on FormatException catch (e) {
      throw RemoteApiException(
        'Invalid JSON: ${e.message}',
        kind: RemoteErrorKind.invalidResponse,
      );
    }
  }

  static String _truncate(String s, [int max = 160]) =>
      s.length <= max ? s : '${s.substring(0, max)}…';

  void close() => _client.close();
}
