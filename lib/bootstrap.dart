import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/app.dart';
import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/core/services/audio_service.dart';
import 'package:lexicon_realms/core/services/speech_service.dart';
import 'package:lexicon_realms/core/utils/app_logger.dart';
import 'package:lexicon_realms/features/library/presentation/cubit/playback_cubit.dart';
import 'package:lexicon_realms/features/library/presentation/media_session.dart';
import 'package:lexicon_realms/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:lexicon_realms/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:lexicon_realms/features/vocabulary/domain/services/vocabulary_sync.dart';
import 'package:material_ui/material_ui.dart';

Future<void> bootstrap({SpeechInstaller? installSpeech}) async {
  WidgetsFlutterBinding.ensureInitialized();

  Bloc.observer = const AppBlocObserver();
  final guest = await initServiceLocator(installSpeech: installSpeech);

  // Render the first frame immediately: TTS engine binding and audio player
  // pool creation can take several seconds on MIUI/Android and must never
  // block `runApp` (the old black screen on cold start). Both warm up in the
  // background; `SpeechService.speak` also lazily awaits init on demand.
  runApp(
    guest == null
        ? const LexiconRealmsApp()
        : LexiconRealmsApp(guestFirstPlay: guest),
  );
  unawaited(sl<LibraryMediaSession>().connect(sl<PlaybackCubit>()));

  final audio = sl<AudioService>();
  final settings = sl<SettingsCubit>();
  unawaited(() async {
    await Future.wait([
      audio.init().catchError((Object _) {}),
      sl<SpeechService>().init().catchError((Object _) {}),
    ]);
    if (settings.state.musicEnabled) {
      try {
        await audio.startMusic();
      } catch (_) {
        // Background music is best-effort.
      }
    }
  }());

  // Background dataset update check. Local-first: the bundled database is
  // already open and gameplay never waits for the network. Throttled to once
  // per day and silently keeps the current dataset when offline.
  if (sl.isRegistered<VocabularySync>()) {
    unawaited(
      sl<VocabularySync>().syncIfNeeded().catchError(
        (_) =>
            const SyncOutcome(success: false, code: VocabularySyncCode.error),
      ),
    );
  }
}
