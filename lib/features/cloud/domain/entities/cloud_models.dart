import 'package:equatable/equatable.dart';

enum CloudDoc {
  profile('profile'),
  srs('srs'),
  vocabulary('vocabulary'),
  reader('reader'),
  settings('settings');

  const CloudDoc(this.wireName);

  final String wireName;

  static CloudDoc? fromWire(String value) {
    for (final doc in CloudDoc.values) {
      if (doc.wireName == value) return doc;
    }
    return null;
  }
}

enum FirstSyncPolicy { merge, preferLocal, preferRemote }

class CloudUser extends Equatable {
  const CloudUser({required this.id, required this.email, this.phone = ''});

  final String id;
  final String email;
  final String phone;

  @override
  List<Object?> get props => [id, email, phone];
}

class CloudSession extends Equatable {
  const CloudSession({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresAt,
    required this.user,
  });

  final String accessToken;
  final String refreshToken;
  final DateTime expiresAt;
  final CloudUser user;

  bool isExpiring({DateTime? now, Duration margin = const Duration(seconds: 60)}) {
    final current = now ?? DateTime.now();
    return !expiresAt.isAfter(current.add(margin));
  }

  @override
  List<Object?> get props => [accessToken, refreshToken, expiresAt, user];
}

class CloudDocument extends Equatable {
  const CloudDocument({
    required this.doc,
    required this.payload,
    required this.version,
    required this.updatedAt,
    required this.clientId,
  });

  final CloudDoc doc;
  final Map<String, dynamic> payload;
  final int version;
  final DateTime updatedAt;
  final String clientId;

  @override
  List<Object?> get props => [doc, payload, version, updatedAt, clientId];
}

class AuthOutcome extends Equatable {
  const AuthOutcome({this.session, this.needsEmailConfirmation = false});

  final CloudSession? session;
  final bool needsEmailConfirmation;

  @override
  List<Object?> get props => [session, needsEmailConfirmation];
}

class SyncReport extends Equatable {
  const SyncReport({
    required this.uploaded,
    required this.downloaded,
    required this.merged,
    required this.syncedAt,
  });

  final List<CloudDoc> uploaded;
  final List<CloudDoc> downloaded;
  final List<CloudDoc> merged;
  final DateTime syncedAt;

  bool get changedLocal => downloaded.isNotEmpty || merged.isNotEmpty;

  bool get changedRemote => uploaded.isNotEmpty || merged.isNotEmpty;

  @override
  List<Object?> get props => [uploaded, downloaded, merged, syncedAt];
}
