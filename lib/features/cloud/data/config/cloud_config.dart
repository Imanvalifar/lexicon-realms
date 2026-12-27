abstract final class CloudConfig {
  static const String baseUrl = 'https://iwxyk92qjitkgz65rv3u.baas.arianet.app';

  static const String anonKey =
      'eyJhbGciOiJFUzI1NiIsImtpZCI6ImtfMzNlZGEyZjQ3OGY4MzVhMSIsInR5cCI6IkpXVCJ9'
      '.eyJleHAiOjIxMTM2NTgxMzMsImlhdCI6MTc5ODI5ODEzMywiaXNzIjoiaHR0cHM6Ly9pd3h5'
      'azkycWppdGtnejY1cnYzdS5iYWFzLmFyaWFuZXQuYXBwL2F1dGgvdjEiLCJyZWYiOiJpd3h5'
      'azkycWppdGtnejY1cnYzdSIsInJvbGUiOiJhbm9uIn0.3nI30d9zVC2DidXm08aRbj_tZ7Dz'
      'YDvPkekC5fjfyYYwPFSI3QGKU60Tv-qOYydBoOw97lVbnH-N_dIVkbdDig';

  static const Duration requestTimeout = Duration(seconds: 15);

  static const Duration notificationTimeout = Duration(seconds: 8);

  static const Duration resumingRetryDelay = Duration(seconds: 5);

  static const Duration resendCooldown = Duration(seconds: 60);

  static const String sessionStorageKey = 'lexicon_cloud_session_v1';
}
