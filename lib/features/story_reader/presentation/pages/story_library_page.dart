import 'package:lexicon_realms/features/home/presentation/widgets/library_tab.dart';
import 'package:lexicon_realms/features/library/presentation/widgets/mini_player.dart';
import 'package:material_ui/material_ui.dart';

/// Compatibility route for callers of the original story shelf.
final class StoryLibraryPage extends StatelessWidget {
  const StoryLibraryPage({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(
    body: LibraryTab(initialFilter: ShelfFilter.stories),
    bottomNavigationBar: LibraryMiniPlayer(),
  );
}
