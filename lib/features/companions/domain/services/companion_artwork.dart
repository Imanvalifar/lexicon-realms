const String kImagesRoot = 'assets/images';

abstract final class CompanionArtwork {
  /// Part stem prefix -> folder under [kImagesRoot]. The first folder is the
  /// world (`adult` or `kid`), the rest is the category path.
  static const Map<String, String> _stemFolders = {
    'kid_back_': 'kid/companions/backs',
    'kid_hat_': 'kid/companions/hats',
    'kid_outfit_': 'kid/companions/outfits',
    'kid_pocket_': 'kid/companions/pockets',
    'kid_toy_': 'kid/companions/toys',
    'pet_': 'kid/companions/pets',
    'outfit_': 'adult/companions/outfits',
    'weapon_': 'adult/companions/weapons',
    'offhand_': 'adult/companions/offhands',
    'hat_': 'adult/companions/hats',
    'head_': 'adult/companions/heads',
    'eyes_': 'adult/companions/eyes',
    'back_': 'adult/companions/backs',
    'cloak_': 'adult/companions/backs',
    'aura_': 'adult/companions/auras',
    'wings_': 'adult/companions/auras',
  };

  /// Maps a part stem (for example `head_aldric`) to the SVG inside its
  /// world and kind folders under `assets/images/`.
  static String assetForStem(String stem) {
    for (final entry in _stemFolders.entries) {
      if (stem.startsWith(entry.key)) {
        return '$kImagesRoot/${entry.value}/$stem.svg';
      }
    }
    return '$kImagesRoot/$stem.svg';
  }

  static String petEyes(String species) => assetForStem(switch (species) {
    'bunny' || 'kitten' || 'owl' => 'pet_eyes_lashes',
    _ => 'pet_eyes_round',
  });
}
