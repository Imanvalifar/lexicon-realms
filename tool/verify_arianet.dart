import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:lexicon_realms/core/error/failures.dart';
import 'package:lexicon_realms/features/cloud/data/config/cloud_config.dart';
import 'package:lexicon_realms/features/cloud/data/datasources/arianet_api_client.dart';
import 'package:lexicon_realms/features/cloud/domain/entities/cloud_models.dart';

Future<void> main(List<String> args) async {
  final client = http.Client();
  final api = ArianetApiClient(httpClient: client);
  final base = CloudConfig.baseUrl;

  Future<int> status(String path, {String? token}) async {
    final response = await client.get(
      Uri.parse('$base$path'),
      headers: {
        'apikey': CloudConfig.anonKey,
        if (token != null) 'Authorization': 'Bearer $token',
      },
    );
    return response.statusCode;
  }

  stdout.writeln('1) Endpoint reachable: ${await status('/auth/v1/settings') == 200}');

  final tables = await status('/rest/v1/user_documents?select=doc_key&limit=1');
  stdout.writeln('2) Cloud tables installed: ${tables == 200} (HTTP $tables)');
  if (tables != 200) {
    stdout.writeln(
      '   Run docs/arianet/schema.sql in the Arianet SQL Editor first.',
    );
    client.close();
    exitCode = 2;
    return;
  }

  final email = _arg(args, '--email') ?? 'verify+${DateTime.now().millisecondsSinceEpoch}@lexiconrealms.test';
  final password = _arg(args, '--password') ?? 'VerifyPass123!';
  final signup = args.contains('--signup');

  CloudSession? session;
  if (signup) {
    final outcome = await api.signUp(email: email, password: password);
    session = outcome.session;
    if (session == null) {
      stdout.writeln(
        '3) Sign-up requires email confirmation. Turn off "Confirm email" in '
        'Arianet Auth settings or pass an existing confirmed account with '
        '--email/--password.',
      );
      client.close();
      exitCode = 3;
      return;
    }
  } else {
    session = await api.signIn(email: email, password: password);
  }
  stdout.writeln('3) Authenticated as ${session.user.email} (${session.user.id})');

  final doc = CloudDoc.settings;
  final payload = {
    'sfxEnabled': true,
    'musicEnabled': true,
    'ttsEnabled': true,
    'persianHintsEnabled': true,
    'localeCode': 'en',
    'worldMode': 'adult',
    'darkMode': true,
    'hasSelectedWorld': true,
    'hasCompletedPlacement': true,
    'userCefrLevel': 'B1',
  };
  final inserted = await api.insertDocument(
    accessToken: session.accessToken,
    userId: session.user.id,
    doc: doc,
    payload: payload,
    clientId: 'verify-tool',
  );
  stdout.writeln('4) Inserted document version ${inserted.version}');

  final updated = await api.updateDocument(
    accessToken: session.accessToken,
    userId: session.user.id,
    doc: doc,
    payload: {...payload, 'userCefrLevel': 'B2'},
    expectedVersion: inserted.version,
    newVersion: inserted.version + 1,
    clientId: 'verify-tool',
  );
  final stale = await api.updateDocument(
    accessToken: session.accessToken,
    userId: session.user.id,
    doc: doc,
    payload: payload,
    expectedVersion: inserted.version,
    newVersion: inserted.version + 1,
    clientId: 'verify-tool',
  );
  stdout.writeln(
    '5) Optimistic update ok: ${updated?.version == inserted.version + 1}, '
    'stale write rejected: ${stale == null}',
  );

  final fetched = await api.fetchDocuments(
    accessToken: session.accessToken,
    userId: session.user.id,
  );
  stdout.writeln(
    '6) Own document readable: ${fetched.any((d) => d.doc == doc && d.payload['userCefrLevel'] == 'B2')}',
  );

  final anonRead = await client.get(
    Uri.parse('$base/rest/v1/user_documents?select=doc_key'),
    headers: {'apikey': CloudConfig.anonKey},
  );
  final anonRows = jsonDecode(anonRead.body);
  stdout.writeln(
    '7) Anonymous read blocked by RLS: ${anonRead.statusCode == 200 && anonRows is List && anonRows.isEmpty}',
  );

  try {
    await api.insertDocument(
      accessToken: session.accessToken,
      userId: '00000000-0000-0000-0000-000000000000',
      doc: CloudDoc.srs,
      payload: {'w1': {}},
      clientId: 'verify-tool',
    );
    stdout.writeln('8) Foreign user_id write blocked: false');
  } on CloudApiException catch (e) {
    stdout.writeln(
      '8) Foreign user_id write blocked: ${e.failure is CloudAuthFailure || e.failure.code == '42501' || e.failure is CloudSyncFailure}',
    );
  }

  await client.delete(
    Uri.parse(
      '$base/rest/v1/user_documents?user_id=eq.${session.user.id}&doc_key=eq.${doc.wireName}',
    ),
    headers: {
      'apikey': CloudConfig.anonKey,
      'Authorization': 'Bearer ${session.accessToken}',
    },
  );
  await client.delete(
    Uri.parse('$base/rest/v1/profiles?user_id=eq.${session.user.id}'),
    headers: {
      'apikey': CloudConfig.anonKey,
      'Authorization': 'Bearer ${session.accessToken}',
    },
  );
  stdout.writeln('9) Test rows cleaned up');
  client.close();
}

String? _arg(List<String> args, String name) {
  final index = args.indexOf(name);
  if (index < 0 || index + 1 >= args.length) return null;
  return args[index + 1];
}
