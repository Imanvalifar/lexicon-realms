import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

abstract final class AppLogger {
  static void info(String message, {String tag = 'LexiconRealms'}) {
    developer.log(message, name: tag);
  }

  static void error(String message, {Object? error, StackTrace? stackTrace}) {
    developer.log(message, name: 'LexiconRealms.Error', error: error, stackTrace: stackTrace);
  }
}

class AppBlocObserver extends BlocObserver {
  const AppBlocObserver();

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    AppLogger.error('BLoC error in ${bloc.runtimeType}', error: error, stackTrace: stackTrace);
    super.onError(bloc, error, stackTrace);
  }

  @override
  void onTransition(Bloc<dynamic, dynamic> bloc, Transition<dynamic, dynamic> transition) {
    if (kDebugMode) {
      AppLogger.info('${bloc.runtimeType}: ${transition.event.runtimeType} -> ${transition.nextState.runtimeType}');
    }
    super.onTransition(bloc, transition);
  }
}
