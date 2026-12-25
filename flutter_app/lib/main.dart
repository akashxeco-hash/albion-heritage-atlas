import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'data/heritage_repository.dart';
import 'models/heritage_item.dart';
import 'screens/detail_screen.dart';
import 'screens/education_screen.dart';
import 'screens/explore_screen.dart';
import 'screens/gallery_screen.dart';
import 'screens/library_hub_screen.dart';
import 'screens/morals_screen.dart';
import 'screens/uk_map_screen.dart';
import 'theme/heritage_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const WhiteApp());
}

class WhiteApp extends StatefulWidget {
  const WhiteApp({super.key});

  @override
  State<WhiteApp> createState() => _WhiteAppState();
}

class _WhiteAppState extends State<WhiteApp> {
  // Gallery White default — seamless toggle to Midnight Mode
  ThemeMode _themeMode = ThemeMode.light;

  void _toggleTheme() {
    HapticFeedback.selectionClick();
    setState(() {
      _themeMode =
          _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'White',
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
  bool _showSplash = true;

  @override
  void initState() {
    super.initState();
    _load();
    Future.delayed(const Duration(milliseconds: 1150), () {
      if (mounted) setState(() => _showSplash = false);
    });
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
      _tab = 3; // Atlas tab
    });
  }

  void _openItem(HeritageItem item) {
    final cat = _catalog;
    if (cat == null) return;
    Navigator.of(context).push(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 300),
        pageBuilder: (_, anim, __) => FadeTransition(
          opacity: anim,
          child: DetailScreen(
            item: item,
            catalog: cat,
            record: _collection[item.id],
            onUpdateCollection: (st, note) =>
                _updateCollection(item.id, st, note),
            onRemoveCollection: () => _removeCollection(item.id),
            onViewOnMap: _viewOnMap,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final catalog = _catalog;
    final body = catalog == null
        ? const Center(child: CircularProgressIndicator())
        : AnimatedSwitcher(
            duration: const Duration(milliseconds: 240),
            child: KeyedSubtree(
              key: ValueKey('tab-$_tab-${_focusMapItemId ?? ""}'),
              child: [
                ExploreScreen(
                  catalog: catalog,
                  collection: _collection,
                  onOpenItem: _openItem,
                  onOpenGallery: () => setState(() => _tab = 1),
                  onOpenMorals: () => setState(() => _tab = 2),
                  onOpenMap: () => setState(() => _tab = 3),
                  onOpenEducation: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const EducationScreen(),
                    ),
                  ),
                ),
                const GalleryScreen(),
                MoralsScreen(
                  catalog: catalog,
                  collection: _collection,
                  onOpenItem: _openItem,
                  onTogglePracticed: _updateCollection,
                ),
                UkMapScreen(
                  catalog: catalog,
                  onOpenItem: _openItem,
                  focusItemId: _focusMapItemId,
                ),
                LibraryHubScreen(
                  catalog: catalog,
                  collection: _collection,
                  onOpenItem: _openItem,
                ),
              ][_tab],
            ),
          );

    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(
            title: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(7),
                  child: Image.asset(
                    'assets/images/app_logo.png',
                    width: 26,
                    height: 26,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  'White',
                  style: TextStyle(
                    fontFamily: 'Georgia',
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: widget.isDark
                    ? 'Switch to Gallery White'
                    : 'Switch to Midnight',
                onPressed: widget.onToggleTheme,
                icon: Icon(widget.isDark
                    ? Icons.light_mode_outlined
                    : Icons.dark_mode_outlined),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: body,
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: widget.isDark
                      ? HeritageTheme.midnightBorder
                      : HeritageTheme.warmHairline,
                  width: 0.7,
                ),
              ),
            ),
            child: NavigationBar(
              selectedIndex: _tab,
              onDestinationSelected: (i) {
                HapticFeedback.selectionClick();
                setState(() {
                  if (i != 3) _focusMapItemId = null;
                  _tab = i;
                });
              },
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home_rounded),
                  label: 'Home',
                ),
                NavigationDestination(
                  icon: Icon(Icons.collections_outlined),
                  selectedIcon: Icon(Icons.collections_rounded),
                  label: 'Gallery',
                ),
                NavigationDestination(
                  icon: Icon(Icons.auto_awesome_outlined),
                  selectedIcon: Icon(Icons.auto_awesome_rounded),
                  label: 'Morals',
                ),
                NavigationDestination(
                  icon: Icon(Icons.map_outlined),
                  selectedIcon: Icon(Icons.map_rounded),
                  label: 'Atlas',
                ),
                NavigationDestination(
                  icon: Icon(Icons.local_library_outlined),
                  selectedIcon: Icon(Icons.local_library_rounded),
                  label: 'Library',
                ),
              ],
            ),
          ),
        ),
        // Prestige animated opening overlay
        IgnorePointer(
          ignoring: !_showSplash,
          child: AnimatedOpacity(
            opacity: _showSplash ? 1 : 0,
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeOut,
            child: GestureDetector(
              onTap: () => setState(() => _showSplash = false),
              child: Container(
                color: HeritageTheme.pureWhite,
                alignment: Alignment.center,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TweenAnimationBuilder<double>(
                      duration: const Duration(milliseconds: 650),
                      tween: Tween(begin: 0.88, end: 1),
                      curve: Curves.easeOutCubic,
                      builder: (_, s, child) =>
                          Transform.scale(scale: s, child: child),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: Image.asset(
                          'assets/images/app_logo.png',
                          width: 78,
                          height: 78,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'WHITE',
                      style: TextStyle(
                        fontFamily: 'Georgia',
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 5.0,
                        color: HeritageTheme.midnightInk,
                        decoration: TextDecoration.none,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: 44,
                      height: 1.5,
                      color: HeritageTheme.gold,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'BRITISH HERITAGE · FINE ART · VIRTUE',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 2.0,
                        color: HeritageTheme.slateMuted,
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
