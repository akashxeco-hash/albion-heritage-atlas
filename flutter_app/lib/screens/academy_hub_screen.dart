import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/academy_repository.dart';
import '../theme/heritage_theme.dart';
import 'course_detail_screen.dart';
import 'education_screen.dart';
import 'library_resources_screen.dart';

/// The 14-Department English Culture & Tradition Academy Hub (Sections A–N),
/// plus direct access to Documentary Library, Academic Library,
/// Oxford Lecture / Italy Module, and pathway filtering.
class AcademyHubScreen extends StatefulWidget {
  final AcademyData data;
  final Set<String> completed;
  final Set<String> quizPassed;
  final void Function(String courseId) onToggleComplete;
  final void Function(String courseId) onQuizPassed;
  final VoidCallback onOpenMorals;
  final String? initialDeptId;

  const AcademyHubScreen({
    super.key,
    required this.data,
    required this.completed,
    required this.quizPassed,
    required this.onToggleComplete,
    required this.onQuizPassed,
    required this.onOpenMorals,
    this.initialDeptId,
  });

  @override
  State<AcademyHubScreen> createState() => _AcademyHubScreenState();
}

class _AcademyHubScreenState extends State<AcademyHubScreen> {
  String _level = 'All';
  String _query = '';

  void _openDept(AcademyDepartment dept) {
    HapticFeedback.selectionClick();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _DepartmentScreen(
          dept: dept,
          completed: widget.completed,
          quizPassed: widget.quizPassed,
          onToggleComplete: widget.onToggleComplete,
          onQuizPassed: widget.onQuizPassed,
        ),
      ),
    );
  }

  void _openCourse(AcademyCourse c) {
    HapticFeedback.selectionClick();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CourseDetailScreen(
          course: c,
          isCompleted: widget.completed.contains(c.id),
          quizPassed: widget.quizPassed.contains(c.id),
          onToggleComplete: () => widget.onToggleComplete(c.id),
          onQuizPassed: () => widget.onQuizPassed(c.id),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final allCourses = widget.data.allCourses;
    final total = allCourses.length;
    final done = widget.completed.length;

    final matches = (_query.isNotEmpty || _level != 'All')
        ? allCourses.where((c) {
            if (_level != 'All' && c.level != _level) return false;
            if (_query.isNotEmpty) {
              final q = _query.toLowerCase();
              return '${c.title} ${c.deptName} ${c.intro} ${c.personalities}'
                  .toLowerCase()
                  .contains(q);
            }
            return true;
          }).toList()
        : <AcademyCourse>[];

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'ENGLISH CULTURE & TRADITION ACADEMY',
                  style: TextStyle(
                    color: HeritageTheme.gold,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.9,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '14 Departments · $total Courses',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontFamily: 'Georgia',
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Teach the complete culture—not merely the language. Progress: $done of $total completed.',
                  style: TextStyle(
                    fontSize: 12.6,
                    color: cs.onSurface.withValues(alpha: 0.68),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  onChanged: (v) => setState(() => _query = v.trim()),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search, size: 20),
                    hintText: 'Search 161 courses, authors, recipes, eras…',
                    isDense: true,
                    filled: true,
                    fillColor: isDark
                        ? HeritageTheme.midnightSurface
                        : HeritageTheme.pureWhite,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(13),
                      borderSide: BorderSide(
                        color: isDark
                            ? HeritageTheme.midnightBorder
                            : HeritageTheme.warmHairline,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: ['All', 'Beginner', 'Intermediate', 'Advanced']
                        .map((lvl) {
                      final active = _level == lvl;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(
                            lvl == 'All' ? 'All Pathways' : lvl,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: active
                                  ? (isDark
                                      ? HeritageTheme.midnightBg
                                      : Colors.white)
                                  : cs.onSurface,
                            ),
                          ),
                          selected: active,
                          onSelected: (_) {
                            HapticFeedback.selectionClick();
                            setState(() => _level = lvl);
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Quick-access Pillars: Documentary Library, Academic Library, Oxford Lecture, 16 Morals
        if (_query.isEmpty && _level == 'All')
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
              child: GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 2.05,
                children: [
                  _pillarTile(
                    'Documentaries',
                    'BBC · Oxford · MIT',
                    Icons.ondemand_video_outlined,
                    HeritageTheme.burgundy,
                    isDark,
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => LibraryResourcesScreen(
                            data: widget.data, initialTab: 0),
                      ),
                    ),
                  ),
                  _pillarTile(
                    'Academic Library',
                    'OUP · CUP · BL · V&A',
                    Icons.account_balance_outlined,
                    HeritageTheme.navy,
                    isDark,
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => LibraryResourcesScreen(
                            data: widget.data, initialTab: 1),
                      ),
                    ),
                  ),
                  _pillarTile(
                    'Oxford & Italy',
                    'Lecture uol4V1Wa8B0',
                    Icons.school_outlined,
                    HeritageTheme.royalBlue,
                    isDark,
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const EducationScreen()),
                    ),
                  ),
                  _pillarTile(
                    '16 Victorian Morals',
                    'Daily Virtue Tracker',
                    Icons.auto_awesome_outlined,
                    HeritageTheme.gold,
                    isDark,
                    widget.onOpenMorals,
                  ),
                ],
              ),
            ),
          ),

        // Search / Pathway filtered list
        if (_query.isNotEmpty || _level != 'All')
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (_, i) {
                  final c = matches[i];
                  final isDone = widget.completed.contains(c.id);
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.asset(c.image,
                            width: 52, height: 52, fit: BoxFit.cover),
                      ),
                      title: Text(
                        c.title,
                        style: const TextStyle(
                          fontFamily: 'Georgia',
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      subtitle: Text(
                        '${c.deptName} · ${c.level}',
                        style: const TextStyle(fontSize: 11.5),
                      ),
                      trailing: Icon(
                        isDone ? Icons.check_circle : Icons.arrow_forward_ios,
                        size: isDone ? 20 : 14,
                        color: isDone ? HeritageTheme.emerald : null,
                      ),
                      onTap: () => _openCourse(c),
                    ),
                  );
                },
                childCount: matches.length,
              ),
            ),
          )
        else
          // All 14 Departments (A–N)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 30),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (_, i) {
                  final d = widget.data.departments[i];
                  final dDone = d.courses
                      .where((c) => widget.completed.contains(c.id))
                      .length;
                  final frac =
                      d.courses.isEmpty ? 0.0 : dDone / d.courses.length;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: isDark
                          ? HeritageTheme.midnightSurface
                          : HeritageTheme.pureWhite,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isDark
                            ? HeritageTheme.midnightBorder
                            : HeritageTheme.warmHairline,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => _openDept(d),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 96,
                            height: 112,
                            child: Image.asset(d.heroImage, fit: BoxFit.cover),
                          ),
                          Expanded(
                            child: Padding(
                              padding:
                                  const EdgeInsets.fromLTRB(14, 11, 12, 11),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'DEPT ${d.code} · ${d.courses.length} COURSES',
                                    style: const TextStyle(
                                      color: HeritageTheme.gold,
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 1.3,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    d.name,
                                    style: const TextStyle(
                                      fontFamily: 'Georgia',
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    d.subtitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color:
                                          cs.onSurface.withValues(alpha: 0.65),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(4),
                                          child: LinearProgressIndicator(
                                            value: frac,
                                            minHeight: 4,
                                            backgroundColor: HeritageTheme.gold
                                                .withValues(alpha: 0.16),
                                            color: HeritageTheme.gold,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        '$dDone/${d.courses.length}',
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w700,
                                          color: cs.onSurface
                                              .withValues(alpha: 0.6),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
                childCount: widget.data.departments.length,
              ),
            ),
          ),
      ],
    );
  }

  Widget _pillarTile(String title, String sub, IconData icon, Color color,
      bool isDark, VoidCallback onTap) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
        decoration: BoxDecoration(
          color:
              isDark ? HeritageTheme.midnightSurface : HeritageTheme.pureWhite,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isDark
                ? HeritageTheme.midnightBorder
                : HeritageTheme.warmHairline,
          ),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 17,
              backgroundColor: color.withValues(alpha: 0.14),
              child: Icon(icon,
                  size: 17, color: isDark ? HeritageTheme.goldBright : color),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Georgia',
                      fontSize: 12.2,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    sub,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 9.8,
                      color: HeritageTheme.slateMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DepartmentScreen extends StatefulWidget {
  final AcademyDepartment dept;
  final Set<String> completed;
  final Set<String> quizPassed;
  final void Function(String id) onToggleComplete;
  final void Function(String id) onQuizPassed;

  const _DepartmentScreen({
    required this.dept,
    required this.completed,
    required this.quizPassed,
    required this.onToggleComplete,
    required this.onQuizPassed,
  });

  @override
  State<_DepartmentScreen> createState() => _DepartmentScreenState();
}

class _DepartmentScreenState extends State<_DepartmentScreen> {
  @override
  Widget build(BuildContext context) {
    final d = widget.dept;
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 225,
            pinned: true,
            backgroundColor: HeritageTheme.navy,
            foregroundColor: Colors.white,
            title: Text(
              d.name,
              style: const TextStyle(
                  fontFamily: 'Georgia', fontSize: 16.5, color: Colors.white),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(d.heroImage, fit: BoxFit.cover),
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0x660A0C11), Color(0xEE0A0C11)],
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
                        Text(
                          'DEPARTMENT ${d.code} · ${d.courses.length} COURSES',
                          style: const TextStyle(
                            color: HeritageTheme.goldBright,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.6,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          d.description,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12.8,
                            height: 1.38,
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
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (_, i) {
                  final c = d.courses[i];
                  final isDone = widget.completed.contains(c.id);
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: isDark
                          ? HeritageTheme.midnightSurface
                          : HeritageTheme.pureWhite,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isDone
                            ? HeritageTheme.emerald.withValues(alpha: 0.55)
                            : (isDark
                                ? HeritageTheme.midnightBorder
                                : HeritageTheme.warmHairline),
                      ),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(9),
                        child: Image.asset(c.image,
                            width: 60, height: 60, fit: BoxFit.cover),
                      ),
                      title: Text(
                        '${i + 1}. ${c.title}',
                        style: const TextStyle(
                          fontFamily: 'Georgia',
                          fontWeight: FontWeight.w700,
                          fontSize: 14.2,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 2),
                          Text(
                            '${c.level} · ${c.period}',
                            style: const TextStyle(
                              color: HeritageTheme.gold,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            c.intro,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.8,
                              color: cs.onSurface.withValues(alpha: 0.68),
                            ),
                          ),
                        ],
                      ),
                      trailing: Icon(
                        isDone ? Icons.check_circle : Icons.arrow_forward_ios,
                        color: isDone ? HeritageTheme.emerald : null,
                        size: isDone ? 22 : 14,
                      ),
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => CourseDetailScreen(
                              course: c,
                              isCompleted: widget.completed.contains(c.id),
                              quizPassed: widget.quizPassed.contains(c.id),
                              onToggleComplete: () {
                                widget.onToggleComplete(c.id);
                                if (mounted) setState(() {});
                              },
                              onQuizPassed: () {
                                widget.onQuizPassed(c.id);
                                if (mounted) setState(() {});
                              },
                            ),
                          ),
                        );
                        if (mounted) setState(() {});
                      },
                    ),
                  );
                },
                childCount: d.courses.length,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
