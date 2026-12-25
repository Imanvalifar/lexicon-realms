import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/core/services/svg_picture_cache.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/game_mode.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/stage.dart';
import 'package:lexicon_realms/features/session/domain/services/game_mode_selector.dart';

void main() {
  test('SvgPictureCache parses SVG viewBox, paths, opacity, and fill-rule', () {
    const sample = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 50.00 60.00">
  <path d="M1.00,2.00L10.00,2.00C15.00,5.00 20.00,10.00 25.00,20.00Z" fill="#5981f1"/>
  <path d="M5.00,5.00L15.00,15.00Z" fill="#000000" fill-opacity="0.180" fill-rule="evenodd"/>
</svg>
''';
    final parsed = SvgPictureCache.parseString(sample);
    expect(parsed.viewBox, const Rect.fromLTWH(0, 0, 50, 60));
    expect(parsed.paths.length, 2);
    expect(parsed.paths[0].fillType, PathFillType.nonZero);
    expect(parsed.paths[1].fillType, PathFillType.evenOdd);
    expect(parsed.paths[1].color.a, closeTo(0.18, 0.01));
  });

  test('GameModeSelector can pick GameMode.treasureQuest', () {
    const stage = Stage(
      id: 'stage_test',
      realmId: 'verdant_woods',
      index: 1,
      title: 'Test Stage',
      mode: GameMode.wordCatcher,
      goalCount: 8,
      maxHearts: 4,
      cefrLevels: ['A1'],
      categories: [],
      rewardXp: 50,
      rewardCoins: 25,
    );

    final modes = <GameMode>{};
    for (var i = 0; i < 30; i++) {
      modes.add(
        GameModeSelector.pickModeForStage(
          stage: stage,
          worldMode: WorldMode.adult,
        ),
      );
    }
    expect(modes.contains(GameMode.treasureQuest), isTrue);
  });
}
