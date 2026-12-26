enum GameMode {
  orchardRush('orchardRush'),
  spellForge('spellForge'),
  runeBridge('runeBridge'),
  bossBattle('bossBattle'),
  skyHop('skyHop'),
  treasureQuest('treasureQuest');

  const GameMode(this.dbValue);
  final String dbValue;

  static GameMode fromDb(String value) {
    // Previously shipped stage and review keys remain readable.
    if (value == 'starMatch') return GameMode.skyHop;
    if (value == 'wordCatcher') return GameMode.orchardRush;
    return GameMode.values.firstWhere(
      (m) => m.dbValue == value,
      orElse: () => GameMode.orchardRush,
    );
  }
}
