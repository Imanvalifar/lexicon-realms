import 'package:flutter/foundation.dart';

import 'gear_motion.dart';

/// Resolved SVG layer paths for a humanoid companion on the shared 360x460 rig.
@immutable
class HeroLayerSpec {
  const HeroLayerSpec({
    required this.backPath,
    required this.weaponPath,
    required this.bodyPath,
    required this.headPath,
    this.eyesPath,
    this.costumePath,
    this.toyPath,
    this.offhandPath,
    this.hatPath,
    this.accents = const {},
    this.floatingOffhand = false,
    this.steadyGrip = false,
    this.isHalo = false,
    this.isWings = false,
    this.enableBlink = true,
  });

  final String? backPath;
  final String? weaponPath;
  final String bodyPath;
  final String headPath;
  final String? eyesPath;
  final String? costumePath;
  final String? toyPath;

  bool get isAnimal => headPath.contains('/pet_face_');
  final String? offhandPath;
  final String? hatPath;
  final bool floatingOffhand;
  final bool steadyGrip;
  final Map<String, GearAccent> accents;
  final bool isHalo;
  final bool isWings;
  final bool enableBlink;

  List<String> get allPaths => [
    ?backPath,
    bodyPath,
    ?costumePath,
    ?weaponPath,
    ?toyPath,
    ?offhandPath,
    headPath,
    ?eyesPath,
    ?hatPath,
  ];
}
