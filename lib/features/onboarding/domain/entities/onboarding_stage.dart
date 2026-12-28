enum OnboardingStage {
  language(0),
  world(1),
  hero(2),
  placement(3),
  account(4);

  const OnboardingStage(this.savedStep);

  final int savedStep;

  static const completedStep = 5;

  static int normalizeSavedStep(num? value) =>
      (value?.toInt() ?? language.savedStep).clamp(language.savedStep, completedStep);

  OnboardingStage? get previous => this == language ? null : values[index - 1];

  static OnboardingStage fromSavedStep(int value) {
    final step = value.clamp(language.savedStep, account.savedStep);
    return values.firstWhere((stage) => stage.savedStep == step);
  }
}
