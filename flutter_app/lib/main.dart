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

class AlbionHeritageApp extends StatelessWidget {
  const AlbionHeritageApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Albion Heritage Atlas',
      debugShowCheckedModeBanner: false,
      theme: HeritageTheme.light(),
      darkTheme: HeritageTheme.dark(),
      home: const HomeShell(),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  final _repo = HeritageRepository();
  HeritageCatalog? _catalog;
  Map<String, CollectionRecord> _collection = {};
  int _tab = 0;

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
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final catalog = _catalog;
    if (catalog == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final screens = [
      ExploreScreen(
        catalog: catalog,
        collection: _collection,
        onOpenItem: _openItem,
      ),
      FocusModeScreen(catalog: catalog, onOpenItem: _openItem),
      UkMapScreen(catalog: catalog, onOpenItem: _openItem),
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
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/images/app_logo.png',
                width: 30,
                height: 30,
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
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Chip(
              avatar: const Icon(Icons.bookmark, size: 14),
              label: Text('${_collection.length}'),
              visualDensity: VisualDensity.compact,
            ),
          ),
        ],
      ),
      body: screens[_tab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: Icon(Icons.filter_list),
            selectedIcon: Icon(Icons.filter_alt),
            label: 'Focus',
          ),
          NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map),
            label: 'Map',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book),
            label: 'Learn',
          ),
          NavigationDestination(
            icon: Icon(Icons.quiz_outlined),
            selectedIcon: Icon(Icons.quiz),
            label: 'Quiz',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmark_border),
            selectedIcon: Icon(Icons.bookmark),
            label: 'Saved',
          ),
        ],
      ),
    );
  }
}
