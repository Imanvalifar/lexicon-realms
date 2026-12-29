import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:lexicon_realms/features/companions/presentation/painters/foot_contact.dart';

import 'courtyard.dart';

/// One camera for the live layers, feet and interface. All rectangles are
/// logical pixels relative to the full, unpadded Home surface.
class HomeFrame {
  const HomeFrame._(
    this.painting,
    this.window,
    this.image,
    this.hero,
    this.header,
    this.identity,
    this.message,
    this.bonuses,
    this.tools,
    this.play,
    this.landscape,
    this.depth,
  );

  final HomePainting painting;
  final Rect window,
      image,
      hero,
      header,
      identity,
      message,
      bonuses,
      tools,
      play;
  final bool landscape;
  final double depth;

  Offset project(double x, double y) =>
      Offset(image.left + x * image.width, image.top + y * image.height);

  static HomeFrame fit(HomePainting painting, Size size, EdgeInsets insets) {
    final w = size.width;
    final h = size.height;
    final ground = painting.ground;
    final aspect = painting.art.width / painting.art.height;
    final safe = insets.deflateRect(Offset.zero & size);
    final side =
        safe.width >= 462 &&
        (safe.width > 1.08 * safe.height || safe.height < 405);
    final compact = safe.height < 385;
    final pad = (safe.width * .028).clamp(8.0, 24.0);
    final top = safe.top + (compact ? 0 : 6);
    final bottom = safe.bottom - (compact ? 4 : 13);
    final edge = math.max(pad, (safe.width - 1580) / 2);
    final left = safe.left + edge;
    final right = safe.right - edge;
    final header = Rect.fromLTRB(
      left - 6,
      top,
      right + 6,
      top + (compact ? 52 : 56),
    );
    final lane = side
        ? ((right - left) * .34).clamp(203.0, 372.0)
        : math.min(368.0, safe.width - 2 * pad);
    final leading = side && ground.x > .54;
    final cx = side
        ? (leading ? left + lane / 2 : right - lane / 2)
        : safe.center.dx;
    final playHeight = compact ? 48.0 : (safe.height * .09).clamp(56.0, 66.0);
    Rect centered(double y, double height) =>
        Rect.fromLTWH(cx - lane / 2, y, lane, height);
    final play = centered(bottom - playHeight, playHeight);

    final toolSize = compact
        ? 44.0
        : (safe.width < 430
              ? 46.0
              : safe.height > 840
              ? 62.0
              : 53.0);
    final statWidth = compact || safe.width < 430
        ? 46.0
        : safe.height > 840
        ? 60.0
        : 54.0;
    final innerLeft = left + (leading ? lane : statWidth) + 4;
    final innerRight =
        right -
        (!side
            ? toolSize
            : leading
            ? statWidth
            : lane) -
        4;

    final toolTop = play.top - toolSize - (compact ? 5 : 12);
    final textRoom = toolTop - header.bottom;
    final separate = side && textRoom < 76;
    final nameHeight = side
        ? (textRoom - 44).clamp(32.0, 68.0)
        : (safe.height * .089).clamp(48.0, 78.0);
    final messageHeight = side
        ? (textRoom - nameHeight).clamp(44.0, 58.0)
        : 52.0;
    final identity = separate
        ? Rect.fromLTRB(
            innerLeft,
            header.bottom,
            innerRight,
            header.bottom + nameHeight,
          )
        : centered(
            side
                ? math.max(
                    header.bottom,
                    toolTop - nameHeight - messageHeight - 12,
                  )
                : header.bottom + (safe.height < 550 ? 1 : 10),
            nameHeight,
          );
    final stageTop = side
        ? (separate ? identity.bottom : header.bottom)
        : identity.bottom + messageHeight;
    final stageBottom = side ? bottom : play.top - 6;
    final span = math.max(44.0, innerRight - innerLeft);
    // Allow for the full width of a wheeling halo and a raised staff.
    // Size to the ink envelope, leaving the original rig aspect untouched.
    final heroHeight = [
      span / FootContact.aspect,
      math.max(44.0, stageBottom - stageTop),
      math.min(920.0, safe.height * (side ? .87 : .465) * ground.scale),
    ].reduce(math.min);
    final heroWidth = heroHeight * FootContact.aspect;
    const base = FootContact.baseline;
    final minX = innerLeft + heroWidth / 2;
    final maxX = innerRight - heroWidth / 2;
    final minY = stageTop + heroHeight * base;
    final maxY = stageBottom - heroHeight * (1 - base);
    final wantY = math.max(minY, math.min(maxY, h * (side ? .825 : .78)));

    // Keep the largest possible field of view. In portrait the sharp scene
    // covers the entire stage, with its edges continuing through the HUD.
    final portrait = w < h && !side;
    final window = Rect.fromLTRB(
      0,
      portrait ? math.min(h * .16, identity.center.dy) : 0,
      w,
      portrait ? play.center.dy : safe.bottom,
    );
    final ih = [
      window.height,
      w / aspect,
      (window.bottom - maxY) / (1 - ground.far),
      (minY - window.top) / ground.near,
      minX / (ground.x * aspect),
      (w - maxX) / ((1 - ground.x) * aspect),
    ].reduce(math.max);
    final iw = ih * aspect;
    final desiredX = (minX + maxX) / 2 + (ground.x - .5) * (maxX - minX);
    final dx = (desiredX - ground.x * iw)
        .clamp(math.min(0.0, w - iw), 0.0)
        .toDouble();
    final back = (wantY - window.top) / ih;
    final front = (wantY + ih - window.bottom) / ih;
    final depth = (ground.far + (ground.near - ground.far) * .34)
        .clamp(back, math.max(back, front))
        .clamp(ground.far, ground.near)
        .toDouble();
    final dy = (wantY - depth * ih)
        .clamp(math.min(window.top, window.bottom - ih), window.top)
        .toDouble();
    final image = Rect.fromLTWH(dx, dy, iw, ih);
    final feet = Offset(dx + ground.x * iw, dy + depth * ih);
    final hero = Rect.fromLTWH(
      feet.dx - heroWidth / 2,
      feet.dy - heroHeight * base,
      heroWidth,
      heroHeight,
    );
    final railHeight = math.max(0.0, stageBottom - header.bottom);
    Rect rail(double x, double width, double height) {
      final length = math.min(height, railHeight);
      // Set the portrait rails beside the lower body so the horizon and
      // landmarks either side of the face remain visible.
      final drop = side ? 0.0 : math.min(80.0, hero.height * .27);
      final y = (hero.center.dy + drop - length / 2).clamp(
        header.bottom,
        math.max(header.bottom, stageBottom - length),
      );
      return Rect.fromLTWH(x, y.toDouble(), width, length);
    }

    final tools = side
        ? centered(toolTop, toolSize)
        : rail(right - toolSize, toolSize, 3 * toolSize + 22);
    final bonuses = rail(
      leading ? right - statWidth : left,
      statWidth,
      3 * statWidth + 18,
    );
    final messageWidth = math.min(lane, span);
    final message = side
        ? centered(
            separate ? toolTop - messageHeight : identity.bottom,
            messageHeight,
          )
        : Rect.fromLTWH(
            (innerLeft + innerRight - messageWidth) / 2,
            math.max(identity.bottom, hero.top - messageHeight),
            messageWidth,
            messageHeight,
          );
    return HomeFrame._(
      painting,
      window,
      image,
      hero,
      header,
      identity,
      message,
      bonuses,
      tools,
      play,
      side,
      depth,
    );
  }
}
