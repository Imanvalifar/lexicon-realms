import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:get_it/get_it.dart';
import 'package:lexicon_realms/app/di/guest_starter.dart';
import 'package:lexicon_realms/app/di/platform_database.dart';
import 'package:lexicon_realms/core/services/audio_service.dart';
import 'package:lexicon_realms/core/services/speech_service.dart';
import 'package:lexicon_realms/core/services/storage_service.dart';
import 'package:lexicon_realms/core/services/tts/native_voice_provider.dart';
import 'package:lexicon_realms/core/services/tts/voice_provider.dart';
import 'package:lexicon_realms/core/services/tts/voice_router.dart';
import 'package:lexicon_realms/core/services/tts/voice_storage.dart';
import 'package:lexicon_realms/features/billing/data/config/billing_config.dart';
import 'package:lexicon_realms/features/billing/data/config/store_distribution.dart';
import 'package:lexicon_realms/features/billing/data/datasources/billing_backend.dart';
import 'package:lexicon_realms/features/billing/data/datasources/billing_platform_datasource.dart';
import 'package:lexicon_realms/features/billing/data/datasources/sibapp_launcher.dart';
import 'package:lexicon_realms/features/billing/data/repositories/billing_repository_impl.dart';
import 'package:lexicon_realms/features/billing/data/repositories/local_billing_repository.dart';
import 'package:lexicon_realms/features/billing/data/repositories/sibapp_repository.dart';
import 'package:lexicon_realms/features/billing/data/services/entitlement_store.dart';
import 'package:lexicon_realms/features/billing/data/services/hmac_redeem_code_codec.dart';
import 'package:lexicon_realms/features/billing/data/services/platform_purchase_verifier.dart';
import 'package:lexicon_realms/features/billing/domain/entities/billing_models.dart';
import 'package:lexicon_realms/features/billing/domain/repositories/billing_repository.dart';
import 'package:lexicon_realms/features/billing/domain/services/purchase_verifier.dart';
import 'package:lexicon_realms/features/billing/domain/services/redeem_code_codec.dart';
import 'package:lexicon_realms/features/billing/presentation/cubit/billing_cubit.dart';
import 'package:lexicon_realms/features/books/data/datasources/book_local_data_source.dart';
import 'package:lexicon_realms/features/books/data/datasources/gutenberg_api.dart';
import 'package:lexicon_realms/features/books/data/datasources/librivox_api.dart';
import 'package:lexicon_realms/features/books/data/repositories/book_repository_impl.dart';
import 'package:lexicon_realms/features/books/domain/repositories/book_repository.dart';
import 'package:lexicon_realms/features/books/presentation/cubit/book_reader_cubit.dart';
import 'package:lexicon_realms/features/cloud/data/datasources/arianet_api_client.dart';
import 'package:lexicon_realms/features/cloud/data/repositories/cloud_auth_repository_impl.dart';
import 'package:lexicon_realms/features/cloud/data/repositories/cloud_sync_repository_impl.dart';
import 'package:lexicon_realms/features/cloud/data/services/arianet_login_notifier.dart';
import 'package:lexicon_realms/features/cloud/data/services/local_sync_source_impl.dart';
import 'package:lexicon_realms/features/cloud/data/services/sync_state_store.dart';
import 'package:lexicon_realms/features/cloud/data/services/token_store.dart';
import 'package:lexicon_realms/features/cloud/domain/repositories/cloud_auth_repository.dart';
import 'package:lexicon_realms/features/cloud/domain/repositories/cloud_sync_repository.dart';
import 'package:lexicon_realms/features/cloud/domain/services/local_sync_source.dart';
import 'package:lexicon_realms/features/cloud/domain/services/login_notifier.dart';
import 'package:lexicon_realms/features/cloud/presentation/cubit/cloud_cubit.dart';
import 'package:lexicon_realms/features/curriculum/data/datasources/curriculum_local_data_source.dart';
import 'package:lexicon_realms/features/curriculum/data/repositories/curriculum_repository_impl.dart';
import 'package:lexicon_realms/features/curriculum/domain/repositories/curriculum_repository.dart';
import 'package:lexicon_realms/features/curriculum/domain/usecases/load_curriculum.dart';
import 'package:lexicon_realms/features/curriculum/presentation/cubit/curriculum_cubit.dart';
import 'package:lexicon_realms/features/guides/data/local_guides.dart';
import 'package:lexicon_realms/features/guides/domain/guide.dart';
import 'package:lexicon_realms/features/library/data/edition_store.dart';
import 'package:lexicon_realms/features/library/data/library_repository.dart';
import 'package:lexicon_realms/features/library/data/listening_catalog.dart';
import 'package:lexicon_realms/features/library/data/recording_transport.dart';
import 'package:lexicon_realms/features/library/data/speech/platform_speech_stub.dart'
    if (dart.library.io) 'package:lexicon_realms/features/library/data/speech/platform_speech_io.dart';
import 'package:lexicon_realms/features/library/data/sqlite_progress_store.dart';
import 'package:lexicon_realms/features/library/domain/reader_preferences.dart';
import 'package:lexicon_realms/features/library/domain/reading_position.dart';
import 'package:lexicon_realms/features/library/presentation/cubit/download_cubit.dart';
import 'package:lexicon_realms/features/library/presentation/cubit/library_cubit.dart';
import 'package:lexicon_realms/features/library/presentation/cubit/playback_cubit.dart';
import 'package:lexicon_realms/features/library/presentation/cubit/reader_preferences_cubit.dart';
import 'package:lexicon_realms/features/library/presentation/media_session.dart';
import 'package:lexicon_realms/features/onboarding/domain/services/guest_first_play.dart';
import 'package:lexicon_realms/features/progression/data/repositories/progression_repository_impl.dart';
import 'package:lexicon_realms/features/progression/data/repositories/wallet_storage.dart';
import 'package:lexicon_realms/features/progression/domain/repositories/progression_repository.dart';
import 'package:lexicon_realms/features/progression/domain/services/progression_domain_service.dart';
import 'package:lexicon_realms/features/progression/domain/services/stage_unlock_policy.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_bloc.dart';
import 'package:lexicon_realms/features/session/domain/entities/session_config.dart';
import 'package:lexicon_realms/features/session/domain/services/challenge_factory.dart';
import 'package:lexicon_realms/features/session/domain/services/difficulty_adjuster.dart';
import 'package:lexicon_realms/features/session/domain/services/session_question_source.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_bloc.dart';
import 'package:lexicon_realms/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:lexicon_realms/features/srs/data/repositories/srs_repository_impl.dart';
import 'package:lexicon_realms/features/srs/domain/repositories/srs_repository.dart';
import 'package:lexicon_realms/features/srs/domain/services/sm2_scheduler.dart';
import 'package:lexicon_realms/features/srs/domain/usecases/srs_use_cases.dart';
import 'package:lexicon_realms/features/srs/presentation/cubit/srs_cubit.dart';
import 'package:lexicon_realms/features/story_reader/data/datasources/local_story_data_source.dart';
import 'package:lexicon_realms/features/story_reader/data/datasources/story_lemma_data_source.dart';
import 'package:lexicon_realms/features/story_reader/data/repositories/story_repository_impl.dart';
import 'package:lexicon_realms/features/story_reader/data/services/story_knowledge_store.dart';
import 'package:lexicon_realms/features/story_reader/data/services/story_word_lookup.dart';
import 'package:lexicon_realms/features/story_reader/domain/repositories/story_repository.dart';
import 'package:lexicon_realms/features/story_reader/domain/services/story_lemma_resolver.dart';
import 'package:lexicon_realms/features/story_reader/presentation/cubit/story_reader_cubit.dart';
import 'package:lexicon_realms/features/vocabulary/data/database/app_database.dart';
import 'package:lexicon_realms/features/vocabulary/data/database/dataset_meta_keys.dart';
import 'package:lexicon_realms/features/vocabulary/data/datasources/local_vocabulary_data_source.dart';
import 'package:lexicon_realms/features/vocabulary/data/datasources/remote_vocabulary_data_source.dart';
import 'package:lexicon_realms/features/vocabulary/data/repositories/player_progress_repository_impl.dart';
import 'package:lexicon_realms/features/vocabulary/data/repositories/vocabulary_repository_impl.dart';
import 'package:lexicon_realms/features/vocabulary/data/services/audio_cache_service.dart';
import 'package:lexicon_realms/features/vocabulary/data/services/vocabulary_sync_service.dart';
import 'package:lexicon_realms/features/vocabulary/domain/repositories/vocabulary_repository.dart';
import 'package:lexicon_realms/features/vocabulary/domain/services/game_question_generator.dart';
import 'package:lexicon_realms/features/vocabulary/domain/services/vocabulary_question_source.dart';
import 'package:lexicon_realms/features/vocabulary/domain/services/vocabulary_sync.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Global service locator — used ONLY as the composition root at widget
/// boundaries (BlocProviders and page constructors), never inside domain logic.
final GetIt sl = GetIt.instance;

typedef SpeechInstaller = OfflineSpeech Function(AppDatabase db);

/// [databaseOverride] lets widget/unit tests inject an in-memory database and
/// skip the bundled-seed extraction + background sync. Only the opt-in web
/// probe returns a pending onboarding decision to the app root.
Future<GuestFirstPlay?> initServiceLocator({
  AppDatabase? databaseOverride,
  SpeechInstaller? installSpeech,
}) async {
  final preferences = await SharedPreferences.getInstance();
  final database = databaseOverride == null
      ? await openPlatformDatabase()
      : PlatformDatabaseHandle(database: databaseOverride);
  final guest = database.guestFirstPlay;
  if (guest != null && preferences.getKeys().isNotEmpty) guest.cancel();
  final speech = installSpeech != null
      ? installSpeech(database.database)
      : await platformSpeech(database.database);
  final legacy = SharedPreferencesStorageService(preferences);
  final mobile =
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);
  final storage = mobile
      ? await WalletStorage.open(
          legacy,
          database.database,
          EntitlementStore.storageKey,
        )
      : legacy;
  _registerCore(storage, speech);
  _registerVocabulary(database);
  _registerCurriculum();
  _registerSrs();
  _registerProgression();
  _registerSettings();
  _registerGameSessions(database.starter);

  final loadStoryLemmaResolver = _createStoryLemmaResolverLoader();
  _registerStoryReader(loadStoryLemmaResolver);
  _registerBilling();
  _registerCloud();
  _registerBooks(loadStoryLemmaResolver);
  return guest;
}

Future<StoryLemmaResolver> Function() _createStoryLemmaResolverLoader() {
  Future<StoryLemmaResolver>? storyLemmaFuture;
  String? storyLemmaVersion;
  Future<StoryLemmaResolver> loadStoryLemmaResolver() async {
    final db = sl<AppDatabase>();
    final version =
        await db.readAppMeta(DatasetMetaKeys.localVersion) ?? 'default';
    if (storyLemmaFuture == null || storyLemmaVersion != version) {
      storyLemmaVersion = version;
      storyLemmaFuture = StoryLemmaDataSource.load(db)
          .then(StoryLemmaResolver.new);
    }
    return storyLemmaFuture!;
  }

  return loadStoryLemmaResolver;
}

void _registerCore(StorageService storage, OfflineSpeech? speech) {
  if (speech != null) {
    sl.registerSingleton<VoiceStorage>(
      speech.storage,
      dispose: (s) => s.dispose(),
    );
  }
  sl.registerSingleton<StorageService>(storage);
  sl.registerSingleton<GuideRepository>(LocalGuides(storage));
  sl.registerLazySingleton<AudioService>(
    () => AudioplayersAudioService(),
    dispose: (audio) => audio.dispose(),
  );
  sl.registerLazySingleton<VoiceProvider>(
    () => VoiceRouter(
      native: NativeVoiceProvider(),
      cached: speech?.cache,
      primary: speech?.primary,
      secondary: speech?.secondary,
    ),
    dispose: (p) => p.dispose(),
  );
  sl.registerLazySingleton<ReaderPreferencesCubit>(
    () => ReaderPreferencesCubit(sl()),
    dispose: (c) => c.close(),
  );
  sl.registerLazySingleton<SpeechService>(
    () => GameSpeechService(
      sl(),
      () => sl<ReaderPreferencesCubit>().state.english,
    ),
  );
}

void _registerVocabulary(PlatformDatabaseHandle handle) {
  final databaseFile = handle.databaseFile;
  sl.registerSingleton<AppDatabase>(handle.database);
  sl.registerLazySingleton<LocalVocabularyDataSource>(
    () => LocalVocabularyDataSource(sl()),
  );
  sl.registerLazySingleton<RemoteVocabularyDataSource>(
    () => RemoteVocabularyDataSource(),
  );
  sl.registerLazySingleton<VocabularyRepository>(
    () => VocabularyRepositoryImpl(local: sl(), remote: sl()),
  );
  sl.registerLazySingleton<PlayerProgressRepository>(
    () => PlayerProgressRepositoryImpl(db: sl()),
  );
  sl.registerLazySingleton<GameQuestionGenerator>(
    () => const GameQuestionGenerator(),
  );
  if (!kIsWeb) {
    // File-backed pronunciation cache is native-only; the web plays audio URLs
    // directly instead of caching MP3 files on disk.
    sl.registerLazySingleton<AudioCacheService>(
      () => AudioCacheService(
        download: (url) => sl<RemoteVocabularyDataSource>().downloadBytes(url),
        directoryProvider: getApplicationCacheDirectory,
      ),
    );
  }
  if (databaseFile != null) {
    sl.registerLazySingleton<VocabularySync>(
      () => VocabularySyncService(
        db: sl(),
        local: sl(),
        remote: sl(),
        databaseFile: databaseFile,
      ),
    );
  }
}

void _registerCurriculum() {
  sl.registerLazySingleton<CurriculumLocalDataSource>(
    () => CurriculumLocalDataSourceImpl(),
  );
  sl.registerLazySingleton<CurriculumRepository>(
    () => CurriculumRepositoryImpl(sl(), sl()),
  );
  sl.registerLazySingleton<LoadCurriculumUseCase>(
    () => LoadCurriculumUseCase(sl()),
  );
  sl.registerFactory<CurriculumCubit>(() => CurriculumCubit(sl()));
}

void _registerSrs() {
  sl.registerLazySingleton<SrsRepository>(() => SrsRepositoryImpl(sl()));
  sl.registerLazySingleton<ReviewScheduler>(() => const Sm2ReviewScheduler());
  sl.registerLazySingleton<ReviewBatchUseCase>(
    () => ReviewBatchUseCase(sl(), sl()),
  );
  sl.registerLazySingleton<GetDueCardsUseCase>(() => GetDueCardsUseCase(sl()));
  sl.registerFactory<SrsCubit>(
    () => SrsCubit(repository: sl(), reviewBatch: sl()),
  );
}

void _registerProgression() {
  sl.registerLazySingleton<ProgressionRepository>(
    () => ProgressionRepositoryImpl(sl()),
  );
  sl.registerLazySingleton<ProgressionDomainService>(
    () => const ProgressionDomainService(),
  );
  sl.registerLazySingleton<StageUnlockPolicy>(() => const StageUnlockPolicy());
  sl.registerLazySingleton<ProgressionBloc>(() {
    final storage = sl<StorageService>();
    return ProgressionBloc(
      repository: sl(),
      domainService: sl(),
      canChooseFirstHero: (id) => sl<SettingsCubit>().canChooseFirstHero(id),
      commitCredit: storage is WalletStorage ? storage.commitCredit : null,
    );
  });
}

void _registerSettings() {
  sl.registerLazySingleton<SettingsCubit>(
    () => SettingsCubit(storage: sl(), audioService: sl(), speechService: sl()),
  );
}

void _registerGameSessions(GuestStarter? starter) {
  if (starter != null) sl.registerSingleton<GuestStarter>(starter);
  sl.registerLazySingleton<ChallengeFactory>(() => ChallengeFactory());
  sl.registerLazySingleton<DifficultyStrategy>(
    () => const FlowDifficultyStrategy(),
  );
  sl.registerLazySingleton<SessionQuestionSource>(
    () => VocabularyQuestionSource(
      repository: sl(),
      progressRepository: sl(),
      generator: sl(),
    ),
  );
  sl.registerFactoryParam<GameSessionBloc, SessionConfig, int?>(
    (config, playerLevel) {
      final bloc = GameSessionBloc(
        playerLevel: playerLevel ?? 1,
        config: config,
        challengeFactory: sl(),
        loadCurriculum: sl(),
        difficultyStrategy: sl(),
        questionSource: sl(),
        progressRepository: sl(),
        l10n: lookupAppLocalizations(sl<SettingsCubit>().state.locale),
      );
      starter?.observe?.call(bloc);
      return bloc;
    },
  );
}

void _registerStoryReader(
  Future<StoryLemmaResolver> Function() loadStoryLemmaResolver,
) {
  sl.registerLazySingleton<LocalStoryDataSource>(
    () => LocalStoryDataSource(sl<AppDatabase>()),
  );
  sl.registerLazySingleton<StoryKnowledgeStore>(
    () => StoryKnowledgeStore(
      local: sl(),
      srsProgress: sl<PlayerProgressRepository>(),
    ),
  );
  sl.registerLazySingleton<StoryWordLookup>(
    () => StoryWordLookup(
      repository: sl<VocabularyRepository>(),
      local: sl<LocalVocabularyDataSource>(),
    ),
  );
  sl.registerLazySingleton<StoryRepository>(
    () => StoryRepositoryImpl(
      editions: sl<ReviewedCatalog>().read,
      local: sl(),
      resolverProvider: loadStoryLemmaResolver,
      audioDirectoryProvider: getApplicationSupportDirectory,
    ),
  );
  sl.registerFactory<StoryReaderCubit>(
    () => StoryReaderCubit(repository: sl(), knowledge: sl(), speech: sl()),
  );
}

void _registerBilling() {
  final provider = providerFor(
    defaultTargetPlatform,
    web: kIsWeb,
    distribution: const String.fromEnvironment('BILLING_DISTRIBUTION'),
  );
  sl.registerLazySingleton<RedeemCodeCodec>(
    () => HmacRedeemCodeCodec(BillingConfig.redeemCodeKey),
  );
  sl.registerLazySingleton<EntitlementStore>(() => EntitlementStore(sl()));
  if (provider == StoreProvider.cafeBazaar) {
    sl.registerLazySingleton<BillingPlatformDataSource>(
      () => CafeBazaarMethodChannelDataSource(),
    );
    sl.registerLazySingleton<PurchaseVerifier>(
      () => PlatformPurchaseVerifier(
        platform: sl(),
        expectedPackageName: BillingConfig.packageName,
      ),
    );
  } else if (provider == StoreProvider.sibApp &&
      sl.isRegistered<BillingBackend>()) {
    sl.registerLazySingleton<SibAppLauncher>(
      () => SibAppLauncher(),
      dispose: (l) => l.dispose(),
    );
  }
  sl.registerLazySingleton<BillingRepository>(() {
    if (provider == StoreProvider.cafeBazaar) {
      return BillingRepositoryImpl(
        platform: sl(),
        verifier: sl(),
        redeemCodec: sl(),
        store: sl(),
        credit: sl<ProgressionBloc>().creditPurchase,
        isSupportedPlatform: true,
      );
    }
    // No backend is registered in production. A distribution flag alone
    // must never enable payments or prompt a free user for a phone number.
    if (provider == StoreProvider.sibApp && sl.isRegistered<SibAppLauncher>()) {
      return SibAppRepository(
        store: sl(),
        redeemCodec: sl(),
        backend: sl(),
        launcher: sl<SibAppLauncher>(),
        cache: const SecureBillingCache(),
        credit: sl<ProgressionBloc>().creditPurchase,
      );
    }
    return LocalBillingRepository(
      store: sl(),
      redeemCodec: sl(),
      provider: provider,
    );
  }, dispose: (repository) => repository.dispose());
  sl.registerLazySingleton<BillingCubit>(
    () => BillingCubit(repository: sl()),
    dispose: (cubit) => cubit.close(),
  );
}

void _registerCloud() {
  sl.registerLazySingleton<ArianetApiClient>(() => ArianetApiClient());
  sl.registerLazySingleton<TokenStore>(() => SecureTokenStore());
  sl.registerLazySingleton<SyncStateStore>(() => SyncStateStore(sl()));
  sl.registerLazySingleton<CloudAuthRepository>(
    () => CloudAuthRepositoryImpl(api: sl(), tokenStore: sl()),
  );
  sl.registerLazySingleton<LocalSyncSource>(
    () => LocalSyncSourceImpl(storage: sl(), db: sl(), storyLocal: sl()),
  );
  sl.registerLazySingleton<CloudSyncRepository>(
    () => CloudSyncRepositoryImpl(
      api: sl(),
      local: sl(),
      stateStore: sl(),
      auth: sl(),
    ),
  );
  sl.registerLazySingleton<LoginNotifier>(
    () => ArianetLoginNotifier(api: sl()),
  );
  sl.registerLazySingleton<CloudCubit>(
    () => CloudCubit(auth: sl(), sync: sl(), loginNotifier: sl()),
  );
}

void _registerBooks(
  Future<StoryLemmaResolver> Function() loadStoryLemmaResolver,
) {
  sl.registerLazySingleton<BookLocalDataSource>(
    () => BookLocalDataSource(sl<AppDatabase>()),
  );
  sl.registerLazySingleton<LibriVoxApi>(() => LibriVoxApi());
  sl.registerLazySingleton<GutendexClient>(() => GutendexClient());
  sl.registerLazySingleton<GutenbergOpdsClient>(() => GutenbergOpdsClient());
  sl.registerLazySingleton<BookRepository>(
    () => BookRepositoryImpl(
      local: sl(),
      librivox: sl(),
      gutendex: sl(),
      opds: sl(),
      resolverProvider: loadStoryLemmaResolver,
      audioDirectoryProvider: getApplicationSupportDirectory,
    ),
  );
  sl.registerLazySingleton<ReviewedCatalog>(ReviewedCatalog.new);
  sl.registerLazySingleton<ProgressStore>(() => SqliteProgressStore(sl()));
  sl.registerLazySingleton<EditionStore>(
    () => EditionStore(sl(), getApplicationSupportDirectory),
    dispose: (s) => s.dispose(),
  );
  sl.registerLazySingleton<LibraryRepository>(
    () => LibraryRepository(sl(), sl(), sl(), sl(), sl(), sl()),
    dispose: (r) => r.dispose(),
  );
  sl.registerLazySingleton<ListeningCatalog>(() => ListeningCatalog(sl()));
  sl.registerLazySingleton<DownloadCubit>(
    () => DownloadCubit(sl()),
    dispose: (c) => c.close(),
  );
  sl.registerLazySingleton<LibraryCubit>(
    () => LibraryCubit(sl(), sl()),
    dispose: (c) => c.close(),
  );
  sl.registerLazySingleton<LibraryMediaSession>(
    () => LibraryMediaSession(
      sl(),
      labels: () => lookupAppLocalizations(sl<SettingsCubit>().state.locale),
      junior: () => switch (sl<ReaderPreferencesCubit>().state.experience) {
        ReadingExperience.junior => true,
        ReadingExperience.world => !sl<SettingsCubit>().state.worldMode.isAdult,
        _ => false,
      },
    ),
    dispose: (s) => s.dispose(),
  );
  sl.registerLazySingleton<PlaybackCubit>(
    () => PlaybackCubit(
      transport: RecordingTransport(),
      voice: sl(),
      progress: sl(),
      preferences: () => sl<ReaderPreferencesCubit>().state,
      enabled: () => sl<SettingsCubit>().state.ttsEnabled,
      activate: sl<LibraryMediaSession>().activate,
    ),
    dispose: (p) => p.close(),
  );
  sl.registerFactory<BookReaderCubit>(
    () => BookReaderCubit(repository: sl(), knowledge: sl(), speech: sl()),
  );
}
