import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/academy_repository.dart';
import '../data/heritage_repository.dart';
import '../models/heritage_item.dart';
import '../theme/heritage_theme.dart';
import 'collection_screen.dart';
import 'focus_mode_screen.dart';
import 'library_resources_screen.dart';
import 'quiz_screen.dart';

/// My Learning Progress dashboard — combines overall Academy mastery ring,
/// pathway breakdown (Beginner/Intermediate/Advanced), per-department completion,
/// Heritage Quiz, Focus Mode, Saved Collection, and Libraries.
class ProgressDashboardScreen extends StatelessWidget {
  final AcademyData academy;
  final HeritageCatalog catalog;
  final Set<String> completed;
  final Set<String> quizPassed;
  final Map<String, CollectionRecord> collection;
  final void Function(HeritageItem item) onOpenItem;
  final VoidCallback onOpenAcademy;
  final VoidCallback onOpenMorals;

  const ProgressDashboardScreen({
    super.key,
    required this.academy,
    required this.catalog,
    required this.completed,
    required this.quizPassed,
    required this.collection,
    required this.onOpenItem,
    required this.onOpenAcademy,
    required this.onOpenMorals,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final total = academy.allCourses.length;
    final done = completed.length;
    final pct = total == 0 ? 0.0 : done / total;

    int doneFor(String lvl) => academy.allCourses
        .where((c) => c.level == lvl && completed.contains(c.id))
        .length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 30),
      children: [
        const Text(
          'MY LEARNING PROGRESS',
          style: TextStyle(
            color: HeritageTheme.gold,
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 2.0,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Scholar’s Folio',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontFamily: 'Georgia',
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 16),

        // Mastery Hero Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isDark ? HeritageTheme.midnightSurface : HeritageTheme.navy,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 82,
                height: 82,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CircularProgressIndicator(
                      value: pct,
                      strokeWidth: 7,
                      backgroundColor: Colors.white12,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                          HeritageTheme.goldBright),
                    ),
                    Center(
                      child: Text(
                        '${(pct * 100).round()}%',
                        style: const TextStyle(
                          fontFamily: 'Georgia',
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$done / $total Courses Completed',
                      style: const TextStyle(
                        fontFamily: 'Georgia',
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${quizPassed.length} course quizzes passed · ${collection.length} archive bookmarks',
                      style:
                          const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                    const SizedBox(height: 10),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: HeritageTheme.goldBright,
                        foregroundColor: HeritageTheme.navy,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 6),
                        minimumSize: const Size(0, 34),
                      ),
                      onPressed: onOpenAcademy,
                      child: const Text('Continue Studying',
                          style: TextStyle(
                              fontSize: 12, fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Pathway Breakdown
        Row(
          children: ['Beginner', 'Intermediate', 'Advanced'].map((lvl) {
            final tot = academy.countByLevel(lvl);
            final d = doneFor(lvl);
            return Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 3),
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: isDark
                      ? HeritageTheme.midnightSurface
                      : HeritageTheme.pureWhite,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isDark
                        ? HeritageTheme.midnightBorder
                        : HeritageTheme.warmHairline,
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      lvl.toUpperCase(),
                      style: const TextStyle(
                        color: HeritageTheme.gold,
                        fontSize: 8.8,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '$d/$tot',
                      style: const TextStyle(
                        fontFamily: 'Georgia',
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 18),

        // Quick Tools Row
        _actionRow(
          context,
          'Heritage Quiz (${catalog.quizQuestions.length} Questions)',
          'Streaks & scholarly notes across all eras',
          Icons.quiz_outlined,
          isDark,
          () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => Scaffold(
                appBar: AppBar(title: const Text('Heritage Quiz')),
                body: QuizScreen(catalog: catalog),
              ),
            ),
          ),
        ),
        _actionRow(
          context,
          'Focus Mode (5-Layer Filter)',
          'Nation · County · Era · Vocation · Category',
          Icons.tune_rounded,
          isDark,
          () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => Scaffold(
                appBar: AppBar(title: const Text('Focus Mode')),
                body: FocusModeScreen(catalog: catalog, onOpenItem: onOpenItem),
              ),
            ),
          ),
        ),
        _actionRow(
          context,
          'The 16 Victorian Morals',
          'Daily virtue practice tracker with 16 unique V&A oils',
          Icons.auto_awesome_outlined,
          isDark,
          onOpenMorals,
        ),
        _actionRow(
          context,
          'Documentary & Academic Libraries',
          'BBC In Our Time · OUP · CUP · Harvard · MIT · BL',
          Icons.local_library_outlined,
          isDark,
          () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  LibraryResourcesScreen(data: academy, initialTab: 0),
            ),
          ),
        ),
        _actionRow(
          context,
          'My Saved Collection (${collection.length})',
          'Bookmarks, notes & visited sites',
          Icons.bookmark_outline,
          isDark,
          () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => Scaffold(
                appBar: AppBar(title: const Text('My Collection')),
                body: CollectionScreen(
                  catalog: catalog,
                  collection: collection,
                  onOpenItem: onOpenItem,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'PROGRESS BY DEPARTMENT',
          style: TextStyle(
            color: HeritageTheme.gold,
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.6,
          ),
        ),
        const SizedBox(height: 10),
        ...academy.departments.map((d) {
          final dd = d.courses.where((c) => completed.contains(c.id)).length;
          final f = d.courses.isEmpty ? 0.0 : dd / d.courses.length;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${d.code}. ${d.name}',
                        style: const TextStyle(
                            fontSize: 12.6, fontWeight: FontWeight.w600),
                      ),
                    ),
                    Text(
                      '$dd/${d.courses.length}',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: cs.onSurface.withValues(alpha: 0.62),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: f,
                    minHeight: 5,
                    backgroundColor: HeritageTheme.gold.withValues(alpha: 0.14),
                    color: HeritageTheme.deptAccent(d.id),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _actionRow(BuildContext context, String title, String sub,
      IconData icon, bool isDark, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      decoration: BoxDecoration(
        color: isDark ? HeritageTheme.midnightSurface : HeritageTheme.pureWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark
              ? HeritageTheme.midnightBorder
              : HeritageTheme.warmHairline,
        ),
      ),
      child: ListTile(
        leading: Icon(icon, color: HeritageTheme.gold),
        title: Text(
          title,
          style: const TextStyle(
            fontFamily: 'Georgia',
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Text(sub, style: const TextStyle(fontSize: 11.5)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 14),
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
      ),
    );
  }
}
