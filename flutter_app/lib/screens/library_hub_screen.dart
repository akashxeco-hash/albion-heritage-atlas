import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/heritage_repository.dart';
import '../models/heritage_item.dart';
import '../theme/heritage_theme.dart';
import 'collection_screen.dart';
import 'education_screen.dart';
import 'focus_mode_screen.dart';
import 'learn_screen.dart';
import 'quiz_screen.dart';

/// Clean Library Hub unifying Focus Mode, Study Paths, Quiz, and Saved Collection
/// so the main navigation bar stays uncluttered and prestige.
class LibraryHubScreen extends StatelessWidget {
  final HeritageCatalog catalog;
  final Map<String, CollectionRecord> collection;
  final void Function(HeritageItem item) onOpenItem;

  const LibraryHubScreen({
    super.key,
    required this.catalog,
    required this.collection,
    required this.onOpenItem,
  });

  void _push(BuildContext context, String title, Widget child,
      {bool immersive = false}) {
    HapticFeedback.selectionClick();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: immersive ? null : AppBar(title: Text(title)),
          body: child,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final studied = collection.values
        .where((r) => r.status == 'studied' || r.status == 'experienced')
        .length;

    final cards = [
      (
        'History of Education',
        'Oxford lecture · Italy age-14 fork · Classical track finder',
        'assets/images/education/edu_oxford.jpg',
        Icons.school_outlined,
        () => _push(
              context,
              'History of Education',
              const EducationScreen(),
              immersive: true,
            ),
      ),
      (
        'Study Paths',
        '6 curated journeys over dramatic photography',
        'assets/images/hero_cathedral.jpg',
        Icons.auto_stories_outlined,
        () => _push(
              context,
              'Study Paths',
              LearnScreen(
                catalog: catalog,
                collection: collection,
                onOpenItem: onOpenItem,
              ),
              immersive: true,
            ),
      ),
      (
        'Focus Mode',
        '5-layer filter by Nation, County, Era & Vocation',
        'assets/images/cat_literature.jpg',
        Icons.tune_rounded,
        () => _push(
              context,
              'Focus Mode',
              FocusModeScreen(catalog: catalog, onOpenItem: onOpenItem),
            ),
      ),
      (
        'Heritage Quiz',
        '${catalog.quizQuestions.length} questions with streaks & scholarly notes',
        'assets/images/cat_hymns.jpg',
        Icons.quiz_outlined,
        () => _push(
              context,
              'Heritage Quiz',
              QuizScreen(catalog: catalog),
            ),
      ),
      (
        'My Collection',
        '${collection.length} tracked · $studied studied or practiced',
        'assets/images/cat_food.jpg',
        Icons.bookmark_outline,
        () => _push(
              context,
              'My Collection',
              CollectionScreen(
                catalog: catalog,
                collection: collection,
                onOpenItem: onOpenItem,
              ),
            ),
      ),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
      children: [
        const Text(
          'CURATED STUDY & ARCHIVE',
          style: TextStyle(
            color: HeritageTheme.gold,
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 2.0,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Library',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontFamily: 'Georgia',
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          '${catalog.items.length} entries across ${catalog.categories.length} disciplines.',
          style: TextStyle(
              fontSize: 13, color: cs.onSurface.withValues(alpha: 0.65)),
        ),
        const SizedBox(height: 18),
        ...cards.map((c) => Container(
              margin: const EdgeInsets.only(bottom: 14),
              height: 132,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.14),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: c.$5,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(c.$3, fit: BoxFit.cover),
                    Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: [
                            Color(0xE80A0C11),
                            Color(0xB80A0C11),
                            Color(0x400A0C11),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(c.$4,
                                    color: HeritageTheme.goldBright, size: 22),
                                const SizedBox(height: 8),
                                Text(
                                  c.$1,
                                  style: const TextStyle(
                                    fontFamily: 'Georgia',
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  c.$2,
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.arrow_forward_ios,
                              color: Colors.white70, size: 16),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            )),
      ],
    );
  }
}
