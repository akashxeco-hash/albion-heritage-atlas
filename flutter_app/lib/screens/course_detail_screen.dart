import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../data/academy_repository.dart';
import '../theme/heritage_theme.dart';

/// Editorial long-form Course Reader presenting all 12 requested learning components:
/// Intro, History, Detailed Explanation, Photo, Personalities, Significance,
/// Real-World / UK Nations Example, Optional Recipe, Recommended Books,
/// Documentary Link, Interactive Quiz, Progress Toggle & Further Reading.
class CourseDetailScreen extends StatefulWidget {
  final AcademyCourse course;
  final bool isCompleted;
  final bool quizPassed;
  final VoidCallback onToggleComplete;
  final VoidCallback onQuizPassed;

  const CourseDetailScreen({
    super.key,
    required this.course,
    required this.isCompleted,
    required this.quizPassed,
    required this.onToggleComplete,
    required this.onQuizPassed,
  });

  @override
  State<CourseDetailScreen> createState() => _CourseDetailScreenState();
}

class _CourseDetailScreenState extends State<CourseDetailScreen> {
  int? _picked;
  late bool _completed;
  late bool _passed;

  @override
  void initState() {
    super.initState();
    _completed = widget.isCompleted;
    _passed = widget.quizPassed;
  }

  Future<void> _open(String url) async {
    final uri = Uri.tryParse(url);
    if (uri != null) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _selectAnswer(int idx) {
    HapticFeedback.selectionClick();
    setState(() => _picked = idx);
    if (idx == widget.course.quizAnswer && !_passed) {
      _passed = true;
      widget.onQuizPassed();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.course;
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = HeritageTheme.deptAccent(c.deptId);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 265,
            pinned: true,
            backgroundColor: HeritageTheme.navy,
            foregroundColor: Colors.white,
            actions: [
              IconButton(
                tooltip: _completed ? 'Mark Incomplete' : 'Mark Completed',
                onPressed: () {
                  HapticFeedback.mediumImpact();
                  setState(() => _completed = !_completed);
                  widget.onToggleComplete();
                },
                icon: Icon(
                  _completed ? Icons.check_circle : Icons.check_circle_outline,
                  color: _completed ? HeritageTheme.goldBright : Colors.white,
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(c.image, fit: BoxFit.cover),
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0x660A0C11),
                          Color(0x180A0C11),
                          Color(0xED0A0C11),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 20,
                    right: 20,
                    bottom: 20,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: HeritageTheme.gold,
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: Text(
                                c.level.toUpperCase(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.1,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '${c.deptName.toUpperCase()} · ${c.period}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: HeritageTheme.goldBright,
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.1,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          c.title,
                          style: const TextStyle(
                            fontFamily: 'Georgia',
                            color: Colors.white,
                            fontSize: 23,
                            fontWeight: FontWeight.w700,
                            height: 1.16,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(18, 20, 18, 36),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _editorialBlock('01 · INTRODUCTION', c.intro, cs, isDark,
                    leadStyle: true),
                _editorialBlock(
                    '02 · HISTORICAL BACKGROUND', c.history, cs, isDark),
                _editorialBlock(
                    '03 · IN-DEPTH STUDY', c.explanation, cs, isDark),
                if (c.recipe.isNotEmpty)
                  _recipeCard(c.recipe, cs, isDark, accent),
                _editorialBlock(
                    '04 · KEY PERSONALITIES', c.personalities, cs, isDark),
                _editorialBlock(
                    '05 · CULTURAL SIGNIFICANCE', c.significance, cs, isDark),
                _calloutBox(
                  'REAL-WORLD & UK NATIONS NOTE',
                  c.example,
                  Icons.public_outlined,
                  accent,
                  isDark,
                  cs,
                ),
                const SizedBox(height: 18),
                // Recommended Reading
                _sectionHeader('06 · RECOMMENDED READING', cs),
                const SizedBox(height: 8),
                ...c.books.map((b) => Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: isDark
                            ? HeritageTheme.midnightSurface
                            : HeritageTheme.pureWhite,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isDark
                              ? HeritageTheme.midnightBorder
                              : HeritageTheme.warmHairline,
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.menu_book_outlined,
                              color: HeritageTheme.gold, size: 18),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              b,
                              style: const TextStyle(
                                fontFamily: 'Georgia',
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )),
                const SizedBox(height: 16),
                // Documentary & Further Reading
                _sectionHeader('07 · DOCUMENTARY & ACADEMIC SOURCES', cs),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    if (c.docUrl.isNotEmpty)
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: HeritageTheme.burgundy,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () => _open(c.docUrl),
                        icon:
                            const Icon(Icons.ondemand_video_outlined, size: 17),
                        label: Text(
                          c.docTitle,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    if (c.refUrl.isNotEmpty)
                      OutlinedButton.icon(
                        onPressed: () => _open(c.refUrl),
                        icon: const Icon(Icons.open_in_new, size: 16),
                        label: Text(
                          c.refLabel,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 24),
                // 08 Interactive Quiz Assessment
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: isDark
                        ? HeritageTheme.midnightSurface
                        : HeritageTheme.pureWhite,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: HeritageTheme.gold.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text(
                            '08 · KNOWLEDGE CHECK',
                            style: TextStyle(
                              color: HeritageTheme.gold,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.5,
                            ),
                          ),
                          const Spacer(),
                          if (_passed)
                            const Row(
                              children: [
                                Icon(Icons.verified_outlined,
                                    size: 15, color: HeritageTheme.emerald),
                                SizedBox(width: 4),
                                Text(
                                  'Passed',
                                  style: TextStyle(
                                    color: HeritageTheme.emerald,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        c.quizQuestion,
                        style: const TextStyle(
                          fontFamily: 'Georgia',
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          height: 1.28,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...List.generate(c.quizOptions.length, (i) {
                        final isSel = _picked == i;
                        final isCorrect = i == c.quizAnswer;
                        Color borderCol = isDark
                            ? HeritageTheme.midnightBorder
                            : HeritageTheme.warmHairline;
                        Color? fillCol;
                        if (_picked != null) {
                          if (isCorrect) {
                            borderCol = HeritageTheme.emerald;
                            fillCol =
                                HeritageTheme.emerald.withValues(alpha: 0.12);
                          } else if (isSel && !isCorrect) {
                            borderCol = HeritageTheme.burgundy;
                            fillCol =
                                HeritageTheme.burgundy.withValues(alpha: 0.12);
                          }
                        }
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(11),
                            onTap: () => _selectAnswer(i),
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 13, vertical: 11),
                              decoration: BoxDecoration(
                                color: fillCol,
                                borderRadius: BorderRadius.circular(11),
                                border: Border.all(color: borderCol),
                              ),
                              child: Text(
                                c.quizOptions[i],
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                      if (_picked != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          (_picked == c.quizAnswer
                                  ? 'Correct — '
                                  : 'Not quite — ') +
                              c.quizExplanation,
                          style: TextStyle(
                            fontSize: 12.2,
                            height: 1.4,
                            color: _picked == c.quizAnswer
                                ? HeritageTheme.emerald
                                : HeritageTheme.burgundy,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                // Complete Button
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      backgroundColor: _completed
                          ? HeritageTheme.emerald
                          : (isDark
                              ? HeritageTheme.goldBright
                              : HeritageTheme.navy),
                      foregroundColor: isDark && !_completed
                          ? HeritageTheme.midnightBg
                          : Colors.white,
                    ),
                    onPressed: () {
                      HapticFeedback.mediumImpact();
                      setState(() => _completed = !_completed);
                      widget.onToggleComplete();
                    },
                    icon: Icon(_completed
                        ? Icons.check_circle
                        : Icons.check_circle_outline),
                    label: Text(
                      _completed
                          ? 'Completed — Saved to My Progress'
                          : 'Mark Lesson Complete',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _editorialBlock(
    String label,
    String text,
    ColorScheme cs,
    bool isDark, {
    bool leadStyle = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeader(label, cs),
          const SizedBox(height: 6),
          Text(
            text,
            style: TextStyle(
              fontFamily: leadStyle ? 'Georgia' : null,
              fontSize: leadStyle ? 15.8 : 13.8,
              height: 1.56,
              color: cs.onSurface.withValues(alpha: leadStyle ? 0.92 : 0.82),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader(String label, ColorScheme cs) {
    return Text(
      label,
      style: const TextStyle(
        color: HeritageTheme.gold,
        fontSize: 10,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.6,
      ),
    );
  }

  Widget _calloutBox(String title, String body, IconData icon, Color accent,
      bool isDark, ColorScheme cs) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: isDark ? HeritageTheme.midnightSurface : HeritageTheme.alabaster,
        borderRadius: BorderRadius.circular(14),
        border: Border(left: BorderSide(color: accent, width: 3.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: accent),
              const SizedBox(width: 6),
              Text(
                title,
                style: TextStyle(
                  color: isDark ? HeritageTheme.goldBright : accent,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            body,
            style: TextStyle(
              fontSize: 12.8,
              height: 1.48,
              color: cs.onSurface.withValues(alpha: 0.84),
            ),
          ),
        ],
      ),
    );
  }

  Widget _recipeCard(
      List<String> steps, ColorScheme cs, bool isDark, Color accent) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? HeritageTheme.midnightSurface : HeritageTheme.pureWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: HeritageTheme.gold.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.restaurant_menu_outlined,
                  size: 16, color: HeritageTheme.gold),
              SizedBox(width: 6),
              Text(
                'TRADITIONAL RECIPE & METHOD',
                style: TextStyle(
                  color: HeritageTheme.gold,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.4,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...steps.map((s) => Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('•  ',
                        style: TextStyle(
                            color: HeritageTheme.gold,
                            fontWeight: FontWeight.w700)),
                    Expanded(
                      child: Text(
                        s,
                        style: TextStyle(
                          fontSize: 12.8,
                          height: 1.42,
                          color: cs.onSurface.withValues(alpha: 0.84),
                        ),
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}
