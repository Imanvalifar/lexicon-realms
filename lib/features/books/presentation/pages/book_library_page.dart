import 'package:lexicon_realms/features/home/presentation/widgets/library_tab.dart';
import 'package:lexicon_realms/features/library/presentation/widgets/mini_player.dart';
import 'package:material_ui/material_ui.dart';

/// Compatibility route for callers of the original book shelf.
final class BookLibraryPage extends StatelessWidget {
  const BookLibraryPage({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(
    body: LibraryTab(initialFilter: ShelfFilter.books),
    bottomNavigationBar: LibraryMiniPlayer(),
  );
}
