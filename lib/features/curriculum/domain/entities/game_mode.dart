enum GameMode {
  wordCatcher('wordCatcher'),
  spellForge('spellForge'),
  runeBridge('runeBridge'),
  bossBattle('bossBattle');

  const GameMode(this.dbValue);
  final String dbValue;

  static GameMode fromDb(String value) {
    return GameMode.values.firstWhere(
      (m) => m.dbValue == value,
      orElse: () => GameMode.wordCatcher,
    );
  }
}
