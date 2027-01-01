import 'dart:async';

import 'package:lexicon_realms/features/curriculum/domain/entities/game_mode.dart';
import 'package:lexicon_realms/features/session/domain/entities/session_config.dart';

enum _Step { placement, account, confirmed, closed }

/// One launch only. A fresh origin is a prerequisite, never a guest choice.
/// The caller must probe browser storage before DI opens Drift or writes any
/// preferences. Normal startup supplies no probe and always uses full data.
final class GuestFirstPlay {
  GuestFirstPlay._();

  static Future<GuestFirstPlay?> begin({
    bool devOptIn = false,
    required Future<bool?> Function() probeFreshOrigin,
  }) async {
    if (!devOptIn) return null;
    try {
      return await probeFreshOrigin() == true ? GuestFirstPlay._() : null;
    } catch (_) {
      return null;
    }
  }

  _Step _step = _Step.placement;
  final _settled = Completer<void>();

  /// A wake-up for the one pending database connection, never permission
  /// to install a starter. Cancellation and confirmation both release it.
  Future<void> get settled => _settled.future;

  void _settle(_Step next) {
    _step = next;
    if (!_settled.isCompleted) _settled.complete();
  }

  /// This reports the user's action only. It does not establish eligibility.
  bool get guestChoiceSaved => _step == _Step.confirmed;

  void cancel() => _settle(_Step.closed);

  void placementSkipped() {
    if (_step != _Step.placement) {
      cancel();
      return;
    }
    _step = _Step.account;
  }

  /// Only after the explicit guest action and successful hero/settings saves.
  void guestSaved() {
    _settle(_step == _Step.account ? _Step.confirmed : _Step.closed);
  }

  /// Use the final launch configuration, including placement and review IDs.
  /// Consume even on refusal. Supply fresh checks under the writer lock.
  /// Guest UI state alone cannot verify identity because failed account
  /// restoration also falls back to that state. Pass null on uncertainty.
  bool takeFor(
    SessionConfig config, {
    required List<String> priorityWordIds,
    required bool? guestStillVerified,
    required bool? databaseUnopened,
    required bool? starterSupported,
  }) {
    final confirmed = guestChoiceSaved;
    cancel();
    return confirmed &&
        guestStillVerified == true &&
        databaseUnopened == true &&
        starterSupported == true &&
        priorityWordIds.isEmpty &&
        matchesStarterStage(config);
  }

  /// A campaign preview can check content, never authorize an installation.
  static bool matchesStarterStage(SessionConfig config) =>
      !config.isSrsReview &&
      config.stageId == 'wildpaw_isle_1' &&
      config.mode == GameMode.orchardRush &&
      config.cefrLevels.length == 1 &&
      config.cefrLevels.single == 'A1' &&
      config.categories.length == 1 &&
      config.categories.single == 'Animals';
}
