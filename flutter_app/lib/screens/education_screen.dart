import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme/heritage_theme.dart';

/// Prestigious History of Education & Comparative Scholarship Screen.
/// Features Chris Day's Kellogg College Oxford lecture (uol4V1Wa8B0),
/// interactive 800-year Oxford timeline, Italy's age-14 track fork,
/// UK vs. Italy vs. Medieval comparison, and an animated Track Explorer.
class EducationScreen extends StatefulWidget {
  const EducationScreen({super.key});

  @override
  State<EducationScreen> createState() => _EducationScreenState();
}

class _EducationScreenState extends State<EducationScreen> {
  Map<String, dynamic>? _data;
  int _section = 0; // 0=Oxford, 1=Italy, 2=Compare, 3=Find Track
  int _quizStep = 0;
  final Map<String, int> _scores = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final raw =
        await rootBundle.loadString('assets/data/education_history.json');
    if (mounted) {
      setState(() => _data = jsonDecode(raw) as Map<String, dynamic>);
    }
  }

  Future<void> _open(String url) async {
    final uri = Uri.tryParse(url);
    if (uri != null) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _pickOption(Map<String, dynamic> opt) {
    HapticFeedback.selectionClick();
    final pts = (opt['points'] as Map).cast<String, dynamic>();
    setState(() {
      pts.forEach((k, v) {
        _scores[k] = (_scores[k] ?? 0) + (v as num).toInt();
      });
      _quizStep++;
    });
  }

  void _resetQuiz() {
    HapticFeedback.lightImpact();
    setState(() {
      _scores.clear();
      _quizStep = 0;
    });
  }

  String _bestTrack() {
    if (_scores.isEmpty) return 'classico';
    final entries = _scores.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return entries.first.key;
  }

  @override
  Widget build(BuildContext context) {
    final data = _data;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cs = Theme.of(context).colorScheme;

    if (data == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final lecture = data['lecture'] as Map<String, dynamic>;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Cinematic Hero SliverAppBar featuring William Turner of Oxford (V&A)
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            backgroundColor: HeritageTheme.midnightBg,
            foregroundColor: Colors.white,
            title: const Text(
              'History of Education',
              style: TextStyle(
                fontFamily: 'Georgia',
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    lecture['heroImage'] as String,
                    fit: BoxFit.cover,
                  ),
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0x660A0C11),
                          Color(0x220A0C11),
                          Color(0xEE0A0C11),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 20,
                    right: 20,
                    bottom: 22,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'OXFORD · BOLOGNA · ITALY · BRITAIN',
                          style: TextStyle(
                            color: HeritageTheme.goldBright,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.9,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'How Scholars Are\nFormed Across Centuries',
                          style: TextStyle(
                            fontFamily: 'Georgia',
                            color: Colors.white,
                            fontSize: 25,
                            fontWeight: FontWeight.w700,
                            height: 1.12,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          lecture['heroCaption'] as String,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 10.5,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Refined Segmented Section Strip
          SliverToBoxAdapter(
            child: Container(
              height: 50,
              decoration: BoxDecoration(
                color:
                    isDark ? HeritageTheme.midnightBg : HeritageTheme.pureWhite,
                border: Border(
                  bottom: BorderSide(
                    color: isDark
                        ? HeritageTheme.midnightBorder
                        : HeritageTheme.warmHairline,
                  ),
                ),
              ),
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  (0, 'Oxford Lecture'),
                  (1, 'Italy (Age 14)'),
                  (2, 'Compare'),
                  (3, 'Find Your Track'),
                ].map((tab) {
                  final active = _section == tab.$1;
                  return InkWell(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _section = tab.$1);
                    },
                    child: Container(
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: active
                                ? (isDark
                                    ? HeritageTheme.goldBright
                                    : HeritageTheme.midnightInk)
                                : Colors.transparent,
                            width: 2.2,
                          ),
                        ),
                      ),
                      child: Text(
                        tab.$2,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight:
                              active ? FontWeight.w700 : FontWeight.w500,
                          color: active
                              ? cs.onSurface
                              : cs.onSurface.withValues(alpha: 0.55),
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 36),
            sliver: SliverToBoxAdapter(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 280),
                child: KeyedSubtree(
                  key: ValueKey('edu-sec-$_section-$_quizStep'),
                  child: [
                    _buildOxfordSection(context, data, isDark, cs),
                    _buildItalySection(context, data, isDark, cs),
                    _buildCompareSection(context, data, isDark, cs),
                    _buildTrackFinder(context, data, isDark, cs),
                  ][_section],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOxfordSection(
    BuildContext context,
    Map<String, dynamic> data,
    bool isDark,
    ColorScheme cs,
  ) {
    final lec = data['lecture'] as Map<String, dynamic>;
    final highlights = (lec['highlights'] as List).cast<Map<String, dynamic>>();
    final timeline =
        (data['oxfordTimeline'] as List).cast<Map<String, dynamic>>();
    final arts = (data['classicalArts'] as List).cast<Map<String, dynamic>>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Featured Lecture Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isDark
                ? HeritageTheme.midnightSurface
                : HeritageTheme.alabaster,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: HeritageTheme.gold.withValues(alpha: 0.45),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: HeritageTheme.burgundy,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      'FEATURED LECTURE',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${lec['duration']} · ${lec['recorded']}',
                    style: TextStyle(
                      fontSize: 11,
                      color: cs.onSurface.withValues(alpha: 0.6),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                lec['title'] as String,
                style: const TextStyle(
                  fontFamily: 'Georgia',
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                lec['subtitle'] as String,
                style: TextStyle(
                  fontFamily: 'Georgia',
                  fontStyle: FontStyle.italic,
                  fontSize: 14,
                  color: cs.onSurface.withValues(alpha: 0.72),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${lec['speaker']}\n${lec['affiliation']}',
                style: TextStyle(
                  fontSize: 12,
                  color: HeritageTheme.gold,
                  fontWeight: FontWeight.w600,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '“${lec['thesis']}”',
                style: TextStyle(
                  fontFamily: 'Georgia',
                  fontSize: 13.5,
                  height: 1.55,
                  fontStyle: FontStyle.italic,
                  color: cs.onSurface.withValues(alpha: 0.88),
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: HeritageTheme.burgundy,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () => _open(lec['youtubeUrl'] as String),
                    icon: const Icon(Icons.play_circle_outline, size: 18),
                    label: const Text('Watch Full Lecture (YouTube)'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _open(lec['oxfordPodcastUrl'] as String),
                    icon: const Icon(Icons.podcasts_outlined, size: 17),
                    label: const Text('Oxford Podcasts'),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                lec['sourceNote'] as String,
                style: TextStyle(
                  fontSize: 10.5,
                  height: 1.35,
                  color: cs.onSurface.withValues(alpha: 0.52),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),
        _sectionHeading('Key Ideas from the Lecture',
            'Myth, architecture & the paradox of endurance'),
        const SizedBox(height: 10),
        ...highlights.map((h) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: isDark ? HeritageTheme.midnightSurface : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isDark
                      ? HeritageTheme.midnightBorder
                      : HeritageTheme.warmHairline,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    h['title'] as String,
                    style: const TextStyle(
                      fontFamily: 'Georgia',
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    h['detail'] as String,
                    style: TextStyle(
                      fontSize: 12.5,
                      height: 1.48,
                      color: cs.onSurface.withValues(alpha: 0.78),
                    ),
                  ),
                ],
              ),
            )),

        const SizedBox(height: 20),
        _sectionHeading('Nine Centuries of Scholarship',
            'From Bologna 1088 to modern Oxford'),
        const SizedBox(height: 12),
        ...timeline.map((step) => Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: isDark
                    ? HeritageTheme.midnightSurface
                    : HeritageTheme.alabaster,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  color: isDark
                      ? HeritageTheme.midnightBorder
                      : HeritageTheme.warmHairline,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: Row(
                children: [
                  SizedBox(
                    width: 88,
                    height: 108,
                    child: Image.asset(
                      step['image'] as String,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 13, vertical: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${step['year']}  ·  ${(step['era'] as String).toUpperCase()}',
                            style: const TextStyle(
                              color: HeritageTheme.gold,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.9,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            step['title'] as String,
                            style: const TextStyle(
                              fontFamily: 'Georgia',
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            step['detail'] as String,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.5,
                              height: 1.38,
                              color: cs.onSurface.withValues(alpha: 0.72),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            )),

        const SizedBox(height: 18),
        _sectionHeading('The Seven Liberal Arts',
            'Curriculum shared by Bologna, Paris & Oxford'),
        const SizedBox(height: 10),
        ...arts.map((g) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    g['group'] as String,
                    style: const TextStyle(
                      color: HeritageTheme.gold,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.4,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...(g['items'] as List).cast<Map<String, dynamic>>().map(
                        (a) => Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                margin:
                                    const EdgeInsets.only(top: 6, right: 10),
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: HeritageTheme.gold,
                                ),
                              ),
                              Expanded(
                                child: RichText(
                                  text: TextSpan(
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      height: 1.42,
                                      color:
                                          cs.onSurface.withValues(alpha: 0.85),
                                    ),
                                    children: [
                                      TextSpan(
                                        text: '${a['name']} ',
                                        style: const TextStyle(
                                          fontFamily: 'Georgia',
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      TextSpan(
                                        text: '(${a['latin']}) — ',
                                        style: TextStyle(
                                          fontStyle: FontStyle.italic,
                                          color: cs.onSurface
                                              .withValues(alpha: 0.6),
                                        ),
                                      ),
                                      TextSpan(text: a['role'] as String),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                ],
              ),
            )),
      ],
    );
  }

  Widget _buildItalySection(
    BuildContext context,
    Map<String, dynamic> data,
    bool isDark,
    ColorScheme cs,
  ) {
    final italy = data['italySystem'] as Map<String, dynamic>;
    final milestones =
        (italy['historyMilestones'] as List).cast<Map<String, dynamic>>();
    final tracks = (italy['tracks'] as List).cast<Map<String, dynamic>>();
    final decide = (italy['howFamiliesDecide'] as List).cast<String>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeading(
          italy['headline'] as String,
          'Scuola Secondaria di Secondo Grado · Ages 14–19',
        ),
        const SizedBox(height: 10),
        Text(
          italy['overview'] as String,
          style: TextStyle(
            fontSize: 13.5,
            height: 1.55,
            color: cs.onSurface.withValues(alpha: 0.82),
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'HOW FAMILIES ACTUALLY DECIDE',
          style: TextStyle(
            color: HeritageTheme.gold,
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 8),
        ...decide.asMap().entries.map((e) => Container(
              margin: const EdgeInsets.only(bottom: 9),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark
                    ? HeritageTheme.midnightSurface
                    : HeritageTheme.alabaster,
                borderRadius: BorderRadius.circular(13),
                border: Border.all(
                  color: isDark
                      ? HeritageTheme.midnightBorder
                      : HeritageTheme.warmHairline,
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 13,
                    backgroundColor: HeritageTheme.royalBlue,
                    child: Text(
                      '${e.key + 1}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      e.value,
                      style: TextStyle(
                        fontSize: 12.5,
                        height: 1.45,
                        color: cs.onSurface.withValues(alpha: 0.85),
                      ),
                    ),
                  ),
                ],
              ),
            )),
        const SizedBox(height: 20),
        _sectionHeading('The Seven Italian Tracks',
            'All five-year paths lead to the Maturità exam'),
        const SizedBox(height: 10),
        ...tracks.map((t) {
          final fam = t['family'] as String;
          final badgeColor = fam.startsWith('Liceo')
              ? HeritageTheme.burgundy
              : fam.contains('Tecnico')
                  ? HeritageTheme.royalBlue
                  : HeritageTheme.emerald;
          return Container(
            margin: const EdgeInsets.only(bottom: 11),
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: isDark ? HeritageTheme.midnightSurface : Colors.white,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: isDark
                    ? HeritageTheme.midnightBorder
                    : HeritageTheme.warmHairline,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: badgeColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        fam.toUpperCase(),
                        style: TextStyle(
                          color: isDark ? Colors.white : badgeColor,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                Text(
                  t['name'] as String,
                  style: const TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  t['focus'] as String,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: HeritageTheme.gold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  t['outcome'] as String,
                  style: TextStyle(
                    fontSize: 12.3,
                    height: 1.42,
                    color: cs.onSurface.withValues(alpha: 0.78),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Ethos: ${t['weeklyVibe']}',
                  style: TextStyle(
                    fontSize: 11.2,
                    fontStyle: FontStyle.italic,
                    color: cs.onSurface.withValues(alpha: 0.56),
                  ),
                ),
              ],
            ),
          );
        }),
        const SizedBox(height: 16),
        _sectionHeading(
            'Historical Reforms', 'From unified Italy to modern 4+2 pathways'),
        const SizedBox(height: 10),
        ...milestones.map((m) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 68,
                    child: Text(
                      m['year'] as String,
                      style: const TextStyle(
                        fontFamily: 'Georgia',
                        fontWeight: FontWeight.w700,
                        color: HeritageTheme.gold,
                        fontSize: 13.5,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          m['label'] as String,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          m['note'] as String,
                          style: TextStyle(
                            fontSize: 12,
                            height: 1.4,
                            color: cs.onSurface.withValues(alpha: 0.72),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )),
      ],
    );
  }

  Widget _buildCompareSection(
    BuildContext context,
    Map<String, dynamic> data,
    bool isDark,
    ColorScheme cs,
  ) {
    final rows = (data['comparison'] as List).cast<Map<String, dynamic>>();
    final uk = (data['ukMilestones'] as List).cast<Map<String, dynamic>>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeading(
          'Three Great Traditions',
          'Italy vs. United Kingdom vs. Medieval Christendom',
        ),
        const SizedBox(height: 12),
        ...rows.map((r) => Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: isDark
                    ? HeritageTheme.midnightSurface
                    : HeritageTheme.alabaster,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  color: isDark
                      ? HeritageTheme.midnightBorder
                      : HeritageTheme.warmHairline,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    (r['dimension'] as String).toUpperCase(),
                    style: const TextStyle(
                      color: HeritageTheme.gold,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.4,
                    ),
                  ),
                  const SizedBox(height: 9),
                  _compareLine(
                      'Italy', r['italy'] as String, HeritageTheme.emerald, cs),
                  const SizedBox(height: 6),
                  _compareLine(
                      'Britain', r['uk'] as String, HeritageTheme.burgundy, cs),
                  const SizedBox(height: 6),
                  _compareLine('Medieval', r['medieval'] as String,
                      HeritageTheme.royalBlue, cs),
                ],
              ),
            )),
        const SizedBox(height: 16),
        _sectionHeading('Key British Milestones',
            'Parish literacy, Butler Act & national exams'),
        const SizedBox(height: 10),
        ...uk.map((m) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 58,
                    child: Text(
                      m['year'] as String,
                      style: const TextStyle(
                        fontFamily: 'Georgia',
                        fontWeight: FontWeight.w700,
                        color: HeritageTheme.gold,
                        fontSize: 13.5,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          m['label'] as String,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          m['note'] as String,
                          style: TextStyle(
                            fontSize: 12,
                            height: 1.4,
                            color: cs.onSurface.withValues(alpha: 0.72),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )),
      ],
    );
  }

  Widget _compareLine(String label, String text, Color dot, ColorScheme cs) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 72,
          child: Row(
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(shape: BoxShape.circle, color: dot),
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                    fontSize: 11.5, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 12.2,
              height: 1.38,
              color: cs.onSurface.withValues(alpha: 0.8),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTrackFinder(
    BuildContext context,
    Map<String, dynamic> data,
    bool isDark,
    ColorScheme cs,
  ) {
    final quiz = (data['trackQuiz'] as List).cast<Map<String, dynamic>>();
    final results = data['trackResults'] as Map<String, dynamic>;

    if (_quizStep < quiz.length) {
      final q = quiz[_quizStep];
      final opts = (q['options'] as List).cast<Map<String, dynamic>>();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeading(
            'Find Your Classical Track',
            'Question ${_quizStep + 1} of ${quiz.length} · Italy · Britain · Medieval',
          ),
          const SizedBox(height: 10),
          LinearProgressIndicator(
            value: (_quizStep + 1) / quiz.length,
            backgroundColor: HeritageTheme.gold.withValues(alpha: 0.16),
            color: HeritageTheme.gold,
            minHeight: 5,
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: 22),
          Text(
            q['question'] as String,
            style: const TextStyle(
              fontFamily: 'Georgia',
              fontSize: 21,
              fontWeight: FontWeight.w700,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 16),
          ...opts.map((opt) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => _pickOption(opt),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark
                          ? HeritageTheme.midnightSurface
                          : HeritageTheme.alabaster,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isDark
                            ? HeritageTheme.midnightBorder
                            : HeritageTheme.warmHairline,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            opt['label'] as String,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              height: 1.35,
                            ),
                          ),
                        ),
                        const Icon(Icons.arrow_forward_ios, size: 14),
                      ],
                    ),
                  ),
                ),
              )),
        ],
      );
    }

    final bestKey = _bestTrack();
    final res = results[bestKey] as Map<String, dynamic>;

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: isDark ? HeritageTheme.midnightSurface : HeritageTheme.alabaster,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: HeritageTheme.gold, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'YOUR SCHOLARLY PATHWAY',
            style: TextStyle(
              color: HeritageTheme.gold,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.8,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            res['italian'] as String,
            style: const TextStyle(
              fontFamily: 'Georgia',
              fontSize: 24,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            res['summary'] as String,
            style: TextStyle(
              fontSize: 13.5,
              height: 1.5,
              color: cs.onSurface.withValues(alpha: 0.85),
            ),
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 10),
          _compareLine(
              'Britain', res['uk'] as String, HeritageTheme.burgundy, cs),
          const SizedBox(height: 8),
          _compareLine('Medieval', res['medieval'] as String,
              HeritageTheme.royalBlue, cs),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _resetQuiz,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Explore Another Path'),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeading(String title, String sub) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontFamily: 'Georgia',
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          sub,
          style: const TextStyle(
            fontSize: 12,
            color: HeritageTheme.slateMuted,
          ),
        ),
      ],
    );
  }
}
