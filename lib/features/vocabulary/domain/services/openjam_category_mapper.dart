/// Maps Openjam topical category slugs onto the app's curated category labels.
///
/// Mirrors `CATEGORY_LABEL_MAP` in tool/build_openjam_database.py so words
/// fetched at runtime from the live API get the same category labels as words
/// that came from the bundled seed database.
abstract final class OpenjamCategoryMapper {
  static const Map<String, String> slugToLabel = {
    'food': 'Food & Drink',
    'drink': 'Food & Drink',
    'body': 'Body & Clothes',
    'clothing': 'Body & Clothes',
    'home': 'Home & Objects',
    'tool': 'Home & Objects',
    'animal': 'Animals',
    'plant': 'Nature',
    'nature': 'Nature',
    'vehicle': 'Travel',
    'family': 'People & Family',
    'person': 'People & Family',
    'relationship': 'People & Family',
    'profession': 'Work & Jobs',
    'emotion': 'Emotions & Mind',
    'society': 'Society',
    'place': 'Places & Travel',
    'country': 'Places & Travel',
    'city': 'Places & Travel',
    'travel': 'Travel',
    'work': 'Work & Business',
    'school': 'Education',
    'sport': 'Sports & Hobbies',
    'arts': 'History & Culture',
    'religion': 'History & Culture',
    'media': 'Communication',
    'health': 'Health & Feelings',
    'science': 'Advanced Concepts',
    'technology': 'Technology',
    'time': 'Time & Plans',
    'money': 'Shopping & Money',
    'quality': 'Colors & Adjectives',
    'action': 'Daily Actions',
    'abstract': 'Thinking',
    'event': 'Society',
  };

  static String labelForSlug(String? slug) => slugToLabel[slug] ?? 'General';

  static const Map<String, String> emojiByLabel = {
    'Food & Drink': '🍎',
    'Animals': '🐾',
    'Nature': '🌿',
    'Body & Clothes': '👕',
    'Home & Objects': '🏠',
    'People & Family': '👨‍👩‍👧',
    'Places & Travel': '🗺️',
    'Travel': '✈️',
    'Work & Jobs': '💼',
    'Work & Business': '📈',
    'Emotions & Mind': '💭',
    'Society': '🏛️',
    'Education': '🎓',
    'Sports & Hobbies': '⚽',
    'History & Culture': '🏺',
    'Communication': '💬',
    'Health & Feelings': '❤️',
    'Advanced Concepts': '🔬',
    'Technology': '💻',
    'Time & Plans': '⏰',
    'Shopping & Money': '🛒',
    'Colors & Adjectives': '🎨',
    'Daily Actions': '⚡',
    'Thinking': '🧠',
  };

  static String emojiForLabel(String? label) => emojiByLabel[label] ?? '✨';
}
