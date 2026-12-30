import 'package:lexicon_realms/core/constants/game_svg_assets.dart';
import 'package:lexicon_realms/l10n/l10n.dart';

import '../domain/guide.dart';

enum Exercise {
  marker,
  hat,
  gear,
  goals,
  listen,
  recall,
  lookup,
  pair,
  bookmark,
}

class GuideStep {
  const GuideStep(this.text, [this.exercise]);
  final String text;
  final Exercise? exercise;
}

class Lesson {
  const Lesson(this.title, this.icon, this.steps);
  final String title;
  final GameIcon icon;
  final List<GuideStep> steps;
}

extension GuideContent on GuideId {
  Lesson lesson(AppLocalizations l, {required bool kids}) => switch (this) {
    GuideId.journey => Lesson(l.guideJourneyTitle, GameIcon.crown, [
      GuideStep(kids ? l.guideKidWelcome : l.guideJourney1),
      GuideStep(l.guideJourney2),
      GuideStep(l.guideJourneyBonus),
      GuideStep(l.guideJourney3),
    ]),
    GuideId.profile => Lesson(
      l.guideProfileTitle,
      kids ? GameIcon.crown : GameIcon.helmet,
      [GuideStep(l.guideProfile1), GuideStep(l.guideProfile2)],
    ),
    GuideId.scenery => Lesson(
      l.guideSceneryTitle,
      kids ? GameIcon.gem : GameIcon.chest,
      [GuideStep(l.guideScenery1), GuideStep(l.guideScenery2)],
    ),
    GuideId.map => Lesson(
      l.guideMapTitle,
      kids ? GameIcon.star : GameIcon.crown,
      [GuideStep(l.guideMap1, Exercise.marker), GuideStep(l.guideMap2)],
    ),
    GuideId.atlas => Lesson(
      l.guideAtlasTitle,
      kids ? GameIcon.gem : GameIcon.chest,
      [GuideStep(l.guideAtlas1)],
    ),
    GuideId.stage => Lesson(
      l.guideStageTitle,
      kids ? GameIcon.heart : GameIcon.bolt,
      [GuideStep(l.guideStage1), GuideStep(l.guideStage2)],
    ),
    GuideId.armory => Lesson(
      l.guideArmoryTitle,
      kids ? GameIcon.cape : GameIcon.armor,
      [
        GuideStep(kids ? l.guideKidArmory : l.guideArmory1),
        GuideStep(l.guideArmory2),
      ],
    ),
    GuideId.gear => Lesson(
      l.guideGearTitle,
      kids ? GameIcon.cape : GameIcon.helmet,
      [
        GuideStep(kids ? l.guideGearKid : l.guideGear1),
        GuideStep(l.guideGear2, Exercise.gear),
      ],
    ),
    GuideId.fitting => Lesson(l.guideFittingTitle, GameIcon.cape, [
      GuideStep(l.guideFitting1, Exercise.hat),
      GuideStep(l.guideFitting2),
    ]),
    GuideId.lexicon => Lesson(
      l.guideLexiconTitle,
      kids ? GameIcon.gem : GameIcon.chest,
      [
        GuideStep(l.guideLexicon1),
        GuideStep(l.guideLexicon2, Exercise.listen),
        GuideStep(l.guideLexicon3),
      ],
    ),
    GuideId.review => Lesson(l.guideReviewTitle, GameIcon.bolt, [
      GuideStep(l.guideReview1, Exercise.recall),
      GuideStep(l.guideReview2),
    ]),
    GuideId.trophies => Lesson(l.guideTrophiesTitle, GameIcon.crown, [
      GuideStep(l.guideTrophies1),
      GuideStep(l.guideTrophies2),
    ]),
    GuideId.result => Lesson(
      l.guideResultTitle,
      kids ? GameIcon.star : GameIcon.crown,
      [
        GuideStep(l.guideResult1),
        GuideStep(l.guideGoals, Exercise.goals),
        GuideStep(l.guideResult2),
      ],
    ),
    GuideId.library => Lesson(l.guideLibraryTitle, GameIcon.chest, [
      GuideStep(l.guideLibrary1),
      GuideStep(l.guideLibrary2),
    ]),
    GuideId.downloads => Lesson(l.guideDownloadsTitle, GameIcon.chest, [
      GuideStep(l.guideDownloads1),
      GuideStep(l.guideDownloads2),
    ]),
    GuideId.details => Lesson(
      l.guideDetailsTitle,
      kids ? GameIcon.gem : GameIcon.chest,
      [GuideStep(l.guideDetails1), GuideStep(l.guideDetails2)],
    ),
    GuideId.reader => Lesson(
      l.guideReaderTitle,
      kids ? GameIcon.star : GameIcon.crown,
      [
        GuideStep(l.guideReader1, Exercise.lookup),
        GuideStep(l.guideReader2),
        GuideStep(l.guideReader3),
      ],
    ),
    GuideId.bookmarks => Lesson(
      l.libraryBookmarks,
      kids ? GameIcon.star : GameIcon.chest,
      [
        GuideStep(l.guideBookmarks1, Exercise.bookmark),
        GuideStep(l.guideBookmarks2),
      ],
    ),
    GuideId.word => Lesson(
      l.guideWordTitle,
      kids ? GameIcon.gem : GameIcon.chest,
      [GuideStep(l.guideWord1), GuideStep(l.guideWord2, Exercise.recall)],
    ),
    GuideId.player => Lesson(l.guidePlayerTitle, GameIcon.bolt, [
      GuideStep(l.guidePlayer1),
      GuideStep(l.guidePlayer2, Exercise.pair),
      GuideStep(l.guidePlayerOptions),
      GuideStep(l.guidePlayer3),
    ]),
    GuideId.mini => Lesson(
      l.guideMiniTitle,
      kids ? GameIcon.heart : GameIcon.bolt,
      [GuideStep(l.guideMini1)],
    ),
    GuideId.voices => Lesson(l.guideVoicesTitle, GameIcon.bolt, [
      GuideStep(l.guideVoices1),
      GuideStep(l.guideVoices2),
      GuideStep(l.guideVoices3),
    ]),
    GuideId.settings => Lesson(
      l.guideSettingsTitle,
      kids ? GameIcon.star : GameIcon.crown,
      [
        GuideStep(l.guideSettings1),
        GuideStep(l.guideSettings2),
        GuideStep(l.guideSettingsOffline),
        GuideStep(l.guideSettings3),
      ],
    ),
    GuideId.placement => Lesson(
      l.guidePlacementTitle,
      kids ? GameIcon.star : GameIcon.crown,
      [GuideStep(l.guidePlacement1)],
    ),
    GuideId.account => Lesson(
      l.guideAccountTitle,
      kids ? GameIcon.chest : GameIcon.shield,
      [GuideStep(l.guideAccount1), GuideStep(l.guideAccount2)],
    ),
    GuideId.store => Lesson(l.guideStoreTitle, GameIcon.coin, [
      GuideStep(kids ? l.guideStore1 : l.guideAdultStore),
      GuideStep(l.guideStore2),
    ]),
    GuideId.orchard => Lesson(
      l.modeLabel(mode!),
      kids ? GameIcon.heart : GameIcon.bolt,
      [GuideStep(l.guideOrchard1), GuideStep(l.guideOrchard2)],
    ),
    GuideId.forge => Lesson(
      l.modeLabel(mode!),
      kids ? GameIcon.gem : GameIcon.chest,
      [GuideStep(l.guideForge1), GuideStep(l.guideForge2)],
    ),
    GuideId.bridge => Lesson(
      l.modeLabel(mode!),
      kids ? GameIcon.star : GameIcon.crown,
      [GuideStep(l.guideBridge1), GuideStep(l.guideBridge2)],
    ),
    GuideId.boss => Lesson(l.modeLabel(mode!), GameIcon.crown, [
      GuideStep(kids ? l.guideKidBoss : l.guideBoss1),
      GuideStep(l.guideBoss2),
    ]),
    GuideId.prism => Lesson(l.modeLabel(mode!), GameIcon.bolt, [
      GuideStep(l.guidePrism1),
      GuideStep(l.guidePrism2),
    ]),
    GuideId.treasure => Lesson(l.modeLabel(mode!), GameIcon.chest, [
      GuideStep(l.guideTreasure1),
      GuideStep(l.guideTreasure2),
    ]),
  };
}
