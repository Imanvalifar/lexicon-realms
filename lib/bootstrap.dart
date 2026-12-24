import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/app.dart';
import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/core/services/audio_service.dart';
import 'package:lexicon_realms/core/services/speech_service.dart';
import 'package:lexicon_realms/core/utils/app_logger.dart';
import 'package:lexicon_realms/features/settings/presentation/cubit/settings_cubit.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  Bloc.observer = const AppBlocObserver();
  await initServiceLocator();

  // Initialize audio and speech services (fault-tolerant internals).
  final audio = sl<AudioService>();
  await audio.init();
  await sl<SpeechService>().init();

  // Load settings early so audio flags are applied before first frame,
  // then start ambient music loop if enabled.
  final settings = sl<SettingsCubit>();
  if (settings.state.musicEnabled) {
    await audio.startMusic();
  }

  runApp(const LexiconRealmsApp());
}
