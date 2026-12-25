import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/game_mode.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/stage.dart';
import 'package:lexicon_realms/features/placement/domain/services/placement_exam_builder.dart';
import 'package:lexicon_realms/features/session/domain/services/game_mode_selector.dart';

import '../helpers/test_fixtures.dart';

void main() {
  test('PlacementExamBuilder builds exam, evaluates B1, and returns A1/A2 as previous levels', () {
    final bundle = loadBundleFromDisk();
    const builder = PlacementExamBuilder();
    final questions = builder.buildExam(bundle.words);
    expect(questions.length, greaterThanOrEqualTo(6));

    // Simulate answering A1, A2, and B1 questions correctly
    final results = [
      for (final q in questions)
        q.cefrLevel == 'A1' || q.cefrLevel == 'A2' || q.cefrLevel == 'B1',
    ];
    final placed = builder.evaluateLevel(questions, results);
    expect(placed, 'B1');
    expect(PlacementExamBuilder.previousLevelsFor('B1'), ['A1', 'A2']);
    expect(PlacementExamBuilder.previousLevelsFor('A1'), isEmpty);
  });

  test('GameModeSelector avoids repeating the same mode consecutively and includes user CEFR level', () {
    const stage = Stage(
      id: 's1',
      realmId: 'woods',
      index: 1,
      title: 'Test Stage',
      mode: GameMode.wordCatcher,
      cefrLevels: ['A1'],
      categories: [],
      goalCount: 6,
      maxHearts: 4,
      rewardCoins: 30,
      rewardXp: 60,
    );

    final first = GameModeSelector.pickModeForStage(
      stage: stage,
      worldMode: WorldMode.children,
    );
    final second = GameModeSelector.pickModeForStage(
      stage: stage,
      worldMode: WorldMode.children,
    );
    expect(second, isNot(first));

    final levels = GameModeSelector.effectiveCefrLevels(['A1'], 'B1');
    expect(levels, containsAll(['A1', 'B1']));
  });
}
