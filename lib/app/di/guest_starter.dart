import 'dart:async';

import 'package:lexicon_realms/features/session/domain/entities/session_config.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_bloc.dart';

/// One opt-in guest launch. The home curriculum is released only after the
/// authoritative connection contains the full dictionary. The one approved
/// game can load its own curriculum earlier, on that same connection.
final class GuestStarter {
  final _offer = Completer<SessionConfig?>();
  final _choice = Completer<bool Function()?>();
  final _playable = Completer<bool>();
  final _full = Completer<void>();

  Future<SessionConfig?> get offer => _offer.future;
  Future<void> get full => _full.future;
  void Function(GameSessionBloc)? observe;
  void Function(int wordCount)? onCurriculumReady;

  Future<bool Function()?> requestPlay(SessionConfig config) {
    _offer.complete(config);
    return _choice.future.timeout(
      const Duration(minutes: 2),
      onTimeout: () {
        decline();
        return null;
      },
    );
  }

  /// Keep a live check for the initializer, including changes during fetch.
  Future<bool> choose(bool Function() stillEligible) async {
    if (_choice.isCompleted) return false;
    _choice.complete(stillEligible);
    return await _playable.future && stillEligible();
  }

  void decline() {
    if (!_choice.isCompleted) _choice.complete(null);
  }

  void allowGame() => _playable.complete(true);

  void releaseHome() {
    decline();
    if (!_offer.isCompleted) _offer.complete(null);
    if (!_playable.isCompleted) _playable.complete(false);
    observe = null;
    _full.complete();
  }
}
