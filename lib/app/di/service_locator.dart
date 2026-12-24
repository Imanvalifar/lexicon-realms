import 'package:get_it/get_it.dart';
import 'package:lexicon_realms/core/services/audio_service.dart';
import 'package:lexicon_realms/core/services/speech_service.dart';
import 'package:lexicon_realms/core/services/storage_service.dart';
import 'package:lexicon_realms/features/curriculum/data/datasources/curriculum_local_data_source.dart';
import 'package:lexicon_realms/features/curriculum/data/repositories/curriculum_repository_impl.dart';
import 'package:lexicon_realms/features/curriculum/domain/repositories/curriculum_repository.dart';
import 'package:lexicon_realms/features/curriculum/domain/usecases/load_curriculum.dart';
import 'package:lexicon_realms/features/curriculum/presentation/cubit/curriculum_cubit.dart';
import 'package:lexicon_realms/features/progression/data/repositories/progression_repository_impl.dart';
import 'package:lexicon_realms/features/progression/domain/repositories/progression_repository.dart';
import 'package:lexicon_realms/features/progression/domain/services/progression_domain_service.dart';
import 'package:lexicon_realms/features/progression/domain/services/stage_unlock_policy.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_bloc.dart';
import 'package:lexicon_realms/features/session/domain/entities/session_config.dart';
import 'package:lexicon_realms/features/session/domain/services/challenge_factory.dart';
import 'package:lexicon_realms/features/session/domain/services/difficulty_adjuster.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_bloc.dart';
import 'package:lexicon_realms/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:lexicon_realms/features/srs/data/repositories/srs_repository_impl.dart';
import 'package:lexicon_realms/features/srs/domain/repositories/srs_repository.dart';
import 'package:lexicon_realms/features/srs/domain/services/sm2_scheduler.dart';
import 'package:lexicon_realms/features/srs/domain/usecases/srs_use_cases.dart';
import 'package:lexicon_realms/features/srs/presentation/cubit/srs_cubit.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Global service locator — used ONLY as the composition root at widget
/// boundaries (BlocProviders and page constructors), never inside domain logic.
final GetIt sl = GetIt.instance;

Future<void> initServiceLocator() async {
  // 1. Core infrastructure
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerSingleton<StorageService>(SharedPreferencesStorageService(sharedPreferences));
  sl.registerLazySingleton<AudioService>(() => AudioplayersAudioService());
  sl.registerLazySingleton<SpeechService>(() => FlutterTtsSpeechService());

  // 2. Curriculum (data -> domain -> presentation)
  sl.registerLazySingleton<CurriculumLocalDataSource>(() => CurriculumLocalDataSourceImpl());
  sl.registerLazySingleton<CurriculumRepository>(() => CurriculumRepositoryImpl(sl()));
  sl.registerLazySingleton<LoadCurriculumUseCase>(() => LoadCurriculumUseCase(sl()));
  sl.registerFactory<CurriculumCubit>(() => CurriculumCubit(sl()));

  // 3. SRS / Spaced Repetition
  sl.registerLazySingleton<SrsRepository>(() => SrsRepositoryImpl(sl()));
  sl.registerLazySingleton<ReviewScheduler>(() => const Sm2ReviewScheduler());
  sl.registerLazySingleton<ReviewBatchUseCase>(() => ReviewBatchUseCase(sl(), sl()));
  sl.registerLazySingleton<GetDueCardsUseCase>(() => GetDueCardsUseCase(sl()));
  sl.registerFactory<SrsCubit>(() => SrsCubit(repository: sl(), reviewBatch: sl()));

  // 4. Progression
  sl.registerLazySingleton<ProgressionRepository>(() => ProgressionRepositoryImpl(sl()));
  sl.registerLazySingleton<ProgressionDomainService>(() => const ProgressionDomainService());
  sl.registerLazySingleton<StageUnlockPolicy>(() => const StageUnlockPolicy());
  sl.registerFactory<ProgressionBloc>(
    () => ProgressionBloc(repository: sl(), domainService: sl()),
  );

  // 5. Settings
  sl.registerLazySingleton<SettingsCubit>(
    () => SettingsCubit(storage: sl(), audioService: sl(), speechService: sl()),
  );

  // 6. Game session domain services & factory params
  sl.registerLazySingleton<ChallengeFactory>(() => ChallengeFactory());
  sl.registerLazySingleton<DifficultyStrategy>(() => const FlowDifficultyStrategy());
  sl.registerFactoryParam<GameSessionBloc, SessionConfig, void>(
    (config, _) => GameSessionBloc(
      config: config,
      challengeFactory: sl(),
      loadCurriculum: sl(),
      difficultyStrategy: sl(),
      l10n: lookupAppLocalizations(sl<SettingsCubit>().state.locale),
    ),
  );
}
