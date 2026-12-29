import 'package:lexicon_realms/features/companions/presentation/painters/foot_contact.dart';
import 'package:material_ui/material_ui.dart';

import 'home_frame.dart';

/// The HUD and character share a camera. The actor stays mounted while
/// changing orientation, so the rig never restarts or crossfades on rotation.
class ResponsiveSanctuary extends StatelessWidget {
  const ResponsiveSanctuary({
    super.key,
    required this.frame,
    required this.header,
    required this.figure,
    required this.bonuses,
    required this.message,
    required this.controls,
  });

  final HomeFrame frame;
  final Widget header, bonuses, message, controls;
  final Widget Function(double size, FootContact contact) figure;

  @override
  Widget build(BuildContext context) {
    final f = frame;
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fromRect(
          rect: f.hero,
          child: figure(f.hero.height, FootContact(f.painting.ground.cast)),
        ),
        Positioned.fromRect(rect: f.header, child: header),
        Positioned.fromRect(rect: f.bonuses, child: bonuses),
        Positioned.fromRect(rect: f.message, child: message),
        controls,
      ],
    );
  }
}
