/// The two distinct thematic worlds available in Lexicon Realms.
enum WorldMode {
  /// Refined dark fantasy citadel with Knight companions for adults & teens.
  adult,

  /// Bright, joyful storybook meadow with Animal companions for children.
  children;

  bool get isAdult => this == WorldMode.adult;
  bool get isChildren => this == WorldMode.children;

  static WorldMode fromStorage(String? value) {
    return switch (value) {
      'children' => WorldMode.children,
      _ => WorldMode.adult,
    };
  }
}
