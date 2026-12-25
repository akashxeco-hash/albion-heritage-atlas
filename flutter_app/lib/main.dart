import 'package:flutter/material.dart';
import 'data/heritage_repository.dart';
import 'models/heritage_item.dart';
import 'screens/collection_screen.dart';
import 'screens/detail_screen.dart';
import 'screens/explore_screen.dart';
import 'screens/focus_mode_screen.dart';
import 'screens/learn_screen.dart';
import 'screens/quiz_screen.dart';
import 'screens/uk_map_screen.dart';
import 'theme/heritage_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AlbionHeritageApp());
}

class AlbionHeritageApp extends StatefulWidget {
  const AlbionHeritageApp({super.key});

  @override
  State<AlbionHeritageApp> createState() => _AlbionHeritageAppState();
}

class _AlbionHeritageAppState extends State<AlbionHeritageApp> {
  // Default to Harvard CS50-inspired dark cinema theme; user can toggle Crisp White anytime
  ThemeMode _themeMode = ThemeMode.dark;

  void _toggleTheme() {
    setState(() {
      _themeMode =
          _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Albion Heritage Atlas',
      debugShowCheckedModeBanner: false,
      theme: HeritageTheme.light(),
      darkTheme: HeritageTheme.dark(),
      themeMode: _themeMode,
      home: HomeShell(
        isDark: _themeMode == ThemeMode.dark,
        onToggleTheme: _toggleTheme,
      ),
    );
  }
}

class HomeShell extends StatefulWidget {
  final bool isDark;
  final VoidCallback onToggleTheme;

  const HomeShell({
    super.key,
    required this.isDark,
    required this.onToggleTheme,
  });

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  final _repo = HeritageRepository();
  HeritageCatalog? _catalog;
  Map<String, CollectionRecord> _collection = {};
  int _tab = 0;
  String? _focusMapItemId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final catalog = await _repo.loadCatalog();
    final collection = await _repo.loadCollection();
    if (mounted) {
      setState(() {
        _catalog = catalog;
        _collection = collection;
      });
    }
  }

  void _updateCollection(String id, String status, String note) {
    setState(() {
      _collection[id] = CollectionRecord(status: status, note: note);
    });
    _repo.saveCollection(_collection);
  }

  void _removeCollection(String id) {
    setState(() => _collection.remove(id));
    _repo.saveCollection(_collection);
  }

  void _viewOnMap(String itemId) {
    setState(() {
      _focusMapItemId = itemId;
      _tab = 2; // Real UK Map tab
    });
  }

  void _openItem(HeritageItem item) {
    final cat = _catalog;
    if (cat == null) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DetailScreen(
          item: item,
          catalog: cat,
          record: _collection[item.id],
          onUpdateCollection: (st, note) =>
              _updateCollection(item.id, st, note),
          onRemoveCollection: () => _removeCollection(item.id),
          onViewOnMap: _viewOnMap,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final catalog = _catalog;
    if (catalog == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final screens = [
      ExploreScreen(
        catalog: catalog,
        collection: _collection,
        onOpenItem: _openItem,
        onOpenMap: () => setState(() => _tab = 2),
        onOpenPaths: () => setState(() => _tab = 3),
      ),
      FocusModeScreen(catalog: catalog, onOpenItem: _openItem),
      UkMapScreen(
        key: ValueKey('map-${_focusMapItemId ?? "all"}'),
        catalog: catalog,
        onOpenItem: _openItem,
        focusItemId: _focusMapItemId,
      ),
      LearnScreen(
        catalog: catalog,
        collection: _collection,
        onOpenItem: _openItem,
      ),
      QuizScreen(catalog: catalog),
      CollectionScreen(
        catalog: catalog,
        collection: _collection,
        onOpenItem: _openItem,
      ),
    ];

    return Scaffold(
      appBar: _tab == 0 || _tab == 3
          ? null // Explore & Paths use immersive full-bleed headers
          : AppBar(
              title: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(7),
                    child: Image.asset(
                      'assets/images/app_logo.png',
                      width: 28,
                      height: 28,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Flexible(
                    child: Text(
                      'Albion Heritage Atlas',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              actions: [
                IconButton(
                  tooltip: widget.isDark
                      ? 'Switch to Light White'
                      : 'Switch to Dark Cinema',
                  onPressed: widget.onToggleTheme,
                  icon: Icon(widget.isDark
                      ? Icons.light_mode_outlined
                      : Icons.dark_mode_outlined),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: Chip(
                    avatar: const Icon(Icons.bookmark, size: 14),
                    label: Text('${_collection.length}'),
                    visualDensity: VisualDensity.compact,
                  ),
                ),
              ],
            ),
      floatingActionButton: (_tab == 0 || _tab == 3)
          ? FloatingActionButton.small(
              heroTag: 'theme_toggle',
              tooltip: widget.isDark ? 'Light theme' : 'Dark theme',
              backgroundColor: const Color(0xCC161B24),
              foregroundColor: Colors.white,
              onPressed: widget.onToggleTheme,
              child: Icon(widget.isDark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined),
            )
          : null,
      body: screens[_tab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() {
          if (i != 2) _focusMapItemId = null;
          _tab = i;
        }),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.explore_outlined),
              selectedIcon: Icon(Icons.explore),
              label: 'Explore'),
          NavigationDestination(
              icon: Icon(Icons.tune_rounded),
              selectedIcon: Icon(Icons.tune_rounded),
              label: 'Focus'),
          NavigationDestination(
              icon: Icon(Icons.map_outlined),
              selectedIcon: Icon(Icons.map),
              label: 'UK Map'),
          NavigationDestination(
              icon: Icon(Icons.menu_book_outlined),
              selectedIcon: Icon(Icons.menu_book),
              label: 'Paths'),
          NavigationDestination(
              icon: Icon(Icons.quiz_outlined),
              selectedIcon: Icon(Icons.quiz),
              label: 'Quiz'),
          NavigationDestination(
              icon: Icon(Icons.bookmark_border),
              selectedIcon: Icon(Icons.bookmark),
              label: 'Saved'),
        ],
      ),
    );
  }
}
