import 'dart:async';

import 'package:audio_service/audio_service.dart' as media;
import 'package:flutter/widgets.dart';
import 'package:lexicon_realms/app/di/service_locator.dart';

import '../../settings/presentation/cubit/settings_cubit.dart';
import '../domain/library_item.dart';
import 'cubit/playback_cubit.dart';
import 'cubit/reader_preferences_cubit.dart';
import 'library_actions.dart';
import 'media_session.dart';
import 'pages/player_page.dart';

/// Notification taps reveal the live queue; they never start a second reader.
class PlayerNavigation extends NavigatorObserver {
  final _subscriptions = <StreamSubscription<dynamic>>[];
  Route<dynamic>? _route;
  bool _scheduled = false;

  void connect(SettingsCubit settings) {
    if (!sl.isRegistered<LibraryMediaSession>()) return;
    _subscriptions.add(
      media.AudioService.notificationClicked
          .where((click) => click)
          .listen((_) => _show(settings)),
    );
    _subscriptions.add(
      settings.stream.map((s) => (s.locale, s.worldMode)).distinct().listen((
        _,
      ) {
        if (_permitted(settings)) {
          sl<LibraryMediaSession>().refresh();
        } else {
          unawaited(sl<PlaybackCubit>().dismiss());
        }
      }),
    );
    _subscriptions.add(
      sl<ReaderPreferencesCubit>().stream
          .map((s) => s.experience)
          .distinct()
          .listen((_) => sl<LibraryMediaSession>().refresh()),
    );
  }

  bool _permitted(SettingsCubit settings) {
    final item = sl<PlaybackCubit>().state.title?.item;
    return item == null ||
        settings.state.worldMode.isAdult ||
        const CatalogPolicy(children: true).permits(item);
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route.settings.name == PlayerPage.routeName) _route = route;
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route == _route) _route = null;
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route == _route) _route = null;
  }

  void _show(SettingsCubit settings) {
    final title = sl<PlaybackCubit>().state.title;
    if (title == null || _scheduled) return;
    _scheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scheduled = false;
      final nav = navigator;
      final context = nav?.overlay?.context;
      if (nav == null ||
          context == null ||
          !context.mounted ||
          _route?.isCurrent == true ||
          !_permitted(settings) ||
          sl<PlaybackCubit>().state.title != title) {
        return;
      }
      final prior = _route;
      if (prior != null && prior.isActive) nav.removeRoute(prior);
      unawaited(showPlayer(context));
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  void dispose() {
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
  }
}
