import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'data/academy_repository.dart';
import 'data/heritage_repository.dart';
import 'models/heritage_item.dart';
import 'screens/academy_hub_screen.dart';
import 'screens/detail_screen.dart';
import 'screens/education_screen.dart';
import 'screens/explore_screen.dart';
import 'screens/gallery_screen.dart';
import 'screens/morals_screen.dart';
import 'screens/progress_dashboard_screen.dart';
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
  // Oxford Ivory default — one-tap toggle to Bodleian Midnight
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
  final _academyRepo = AcademyRepository();

  HeritageCatalog? _catalog;
  AcademyData? _academy;
  Map<String, CollectionRecord> _collection = {};
  Set<String> _completedCourses = {};
  Set<String> _passedQuizzes = {};

  int _tab = 0; // 0=Discover, 1=Academy, 2=Gallery, 3=Atlas, 4=Progress
  String? _focusMapItemId;
  bool _showSplash = true;

  @override
  void initState() {
    super.initState();
    _load();
    Future.delayed(const Duration(milliseconds: 1100), () {
      if (mounted) setState(() => _showSplash = false);
    });
  }

  Future<void> _load() async {
    final results = await Future.wait([
      _repo.loadCatalog(),
      _repo.loadCollection(),
      _academyRepo.load(),
      _academyRepo.loadCompleted(),
      _academyRepo.loadQuizPassed(),
    ]);
    if (mounted) {
      setState(() {
        _catalog = results[0] as HeritageCatalog;
        _collection = results[1] as Map<String, CollectionRecord>;
        _academy = results[2] as AcademyData;
        _completedCourses = results[3] as Set<String>;
        _passedQuizzes = results[4] as Set<String>;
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

  void _toggleCourseComplete(String courseId) {
    setState(() {
      if (_completedCourses.contains(courseId)) {
        _completedCourses.remove(courseId);
      } else {
        _completedCourses.add(courseId);
      }
    });
    _academyRepo.saveCompleted(_completedCourses);
  }

  void _markQuizPassed(String courseId) {
    setState(() => _passedQuizzes.add(courseId));
    _academyRepo.saveQuizPassed(_passedQuizzes);
  }

  void _viewOnMap(String itemId) {
    setState(() {
      _focusMapItemId = itemId;
      _tab = 3;
    });
  }

  void _openMorals() {
    final cat = _catalog;
    if (cat == null) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: const Text('16 Victorian Morals')),
          body: MoralsScreen(
            catalog: cat,
            collection: _collection,
            onOpenItem: _openItem,
            onTogglePracticed: _updateCollection,
          ),
        ),
      ),
    );
  }

  void _openItem(HeritageItem item) {
    final cat = _catalog;
    if (cat == null) return;
    Navigator.of(context).push(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 280),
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
    final academy = _academy;

    final ready = catalog != null && academy != null;

    final body = !ready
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
                  onOpenGallery: () => setState(() => _tab = 2),
                  onOpenMorals: _openMorals,
                  onOpenMap: () => setState(() => _tab = 3),
                  onOpenEducation: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const EducationScreen(),
                    ),
                  ),
                  onOpenAcademy: () => setState(() => _tab = 1),
                ),
                AcademyHubScreen(
                  data: academy,
                  completed: _completedCourses,
                  quizPassed: _passedQuizzes,
                  onToggleComplete: _toggleCourseComplete,
                  onQuizPassed: _markQuizPassed,
                  onOpenMorals: _openMorals,
                ),
                const GalleryScreen(),
                UkMapScreen(
                  catalog: catalog,
                  onOpenItem: _openItem,
                  focusItemId: _focusMapItemId,
                ),
                ProgressDashboardScreen(
                  academy: academy,
                  catalog: catalog,
                  completed: _completedCourses,
                  quizPassed: _passedQuizzes,
                  collection: _collection,
                  onOpenItem: _openItem,
                  onOpenAcademy: () => setState(() => _tab = 1),
                  onOpenMorals: _openMorals,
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
                    letterSpacing: 0.8,
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: '16 Victorian Morals',
                onPressed: _openMorals,
                icon: const Icon(Icons.auto_awesome_outlined, size: 21),
              ),
              IconButton(
                tooltip: widget.isDark
                    ? 'Switch to Oxford Ivory'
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
                  width: 0.8,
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
                  icon: Icon(Icons.explore_outlined),
                  selectedIcon: Icon(Icons.explore_rounded),
                  label: 'Discover',
                ),
                NavigationDestination(
                  icon: Icon(Icons.school_outlined),
                  selectedIcon: Icon(Icons.school_rounded),
                  label: 'Academy',
                ),
                NavigationDestination(
                  icon: Icon(Icons.collections_outlined),
                  selectedIcon: Icon(Icons.collections_rounded),
                  label: 'Gallery',
                ),
                NavigationDestination(
                  icon: Icon(Icons.map_outlined),
                  selectedIcon: Icon(Icons.map_rounded),
                  label: 'Atlas',
                ),
                NavigationDestination(
                  icon: Icon(Icons.insights_outlined),
                  selectedIcon: Icon(Icons.insights_rounded),
                  label: 'Progress',
                ),
              ],
            ),
          ),
        ),
        // Prestige Oxford Ivory Opening Splash
        IgnorePointer(
          ignoring: !_showSplash,
          child: AnimatedOpacity(
            opacity: _showSplash ? 1 : 0,
            duration: const Duration(milliseconds: 480),
            curve: Curves.easeOut,
            child: GestureDetector(
              onTap: () => setState(() => _showSplash = false),
              child: Container(
                color: HeritageTheme.ivoryBg,
                alignment: Alignment.center,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TweenAnimationBuilder<double>(
                      duration: const Duration(milliseconds: 620),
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
                        fontSize: 25,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 5.5,
                        color: HeritageTheme.navy,
                        decoration: TextDecoration.none,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: 48,
                      height: 1.5,
                      color: HeritageTheme.gold,
                    ),
                    const SizedBox(height: 9),
                    const Text(
                      'ENGLISH CULTURE & TRADITION ACADEMY',
                      style: TextStyle(
                        fontSize: 9.8,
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
