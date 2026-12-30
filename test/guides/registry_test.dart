import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/core/constants/game_svg_assets.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/game_mode.dart';
import 'package:lexicon_realms/features/guides/domain/guide.dart';
import 'package:lexicon_realms/features/guides/presentation/guide_content.dart';
import 'package:lexicon_realms/l10n/l10n.dart';

void main() {
  test('every game has one stable, distinct training lesson', () {
    final games = GuideId.values.where((id) => id.mode != null);
    expect(games.map((id) => id.mode), unorderedEquals(GameMode.values));
    expect(
      GuideId.values.map((id) => id.key).toSet(),
      hasLength(GuideId.values.length),
    );
    for (final mode in GameMode.values) {
      expect(GuideId.game(mode).mode, mode);
    }
  });

  for (final art in GameArt.values) {
    test('all ${art.name} lessons have real art and aligned EN/FA steps', () {
      for (final id in GuideId.values) {
        Lesson content(String code) => id.lesson(
          lookupAppLocalizations(Locale(code)),
          kids: art == GameArt.kid,
        );
        final en = content('en');
        final fa = content('fa');
        expect(id.version, isPositive);
        expect(File(art.icon(en.icon)).existsSync(), isTrue, reason: id.key);
        expect(fa.icon, en.icon);
        expect(fa.title.trim(), isNotEmpty);
        expect(en.title.trim(), isNotEmpty);
        expect(fa.steps, hasLength(en.steps.length));
        expect(en.steps, isNotEmpty);
        for (final (index, step) in en.steps.indexed) {
          final other = fa.steps[index];
          expect(other.exercise, step.exercise);
          expect(step.text.trim(), isNotEmpty);
          expect(other.text.trim(), isNotEmpty);
          expect(other.text, isNot(step.text), reason: id.key);
        }
      }
    });
  }
}
