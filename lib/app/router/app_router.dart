import 'package:lexicon_realms/features/home/presentation/pages/root_shell_page.dart';
import 'package:material_ui/material_ui.dart';

/// Route names for application-level destinations.
abstract final class AppRoutes {
  static const String home = '/';
}

/// Central route factory for non-parameterized top-level routes.
/// Parameter-rich gameplay routes are pushed via typed MaterialPageRoute
/// helpers in [SessionLauncher] to preserve strong typing.
abstract final class AppRouter {
  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.home:
        return _buildRoute(const RootShellPage(), settings);
      default:
        return _buildRoute(
          Scaffold(
            body: Center(
              child: Text('Unknown route: ${settings.name}'),
            ),
          ),
          settings,
        );
    }
  }

  static MaterialPageRoute<void> _buildRoute(Widget child, RouteSettings settings) {
    return MaterialPageRoute<void>(builder: (_) => child, settings: settings);
  }
}
