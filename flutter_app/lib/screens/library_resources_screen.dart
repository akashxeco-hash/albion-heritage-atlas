import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../data/academy_repository.dart';
import '../theme/heritage_theme.dart';

/// Unified Documentary & Lecture Library + Verified Academic Library screen.
class LibraryResourcesScreen extends StatefulWidget {
  final AcademyData data;
  final int initialTab; // 0 = Documentaries, 1 = Academic Library

  const LibraryResourcesScreen({
    super.key,
    required this.data,
    this.initialTab = 0,
  });

  @override
  State<LibraryResourcesScreen> createState() => _LibraryResourcesScreenState();
}

class _LibraryResourcesScreenState extends State<LibraryResourcesScreen> {
  late int _tab;
  String _filter = 'All';

  @override
  void initState() {
    super.initState();
    _tab = widget.initialTab;
  }

  Future<void> _open(String url) async {
    final uri = Uri.tryParse(url);
    if (uri != null) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final docs = widget.data.documentaries;
    final lib = widget.data.academicLibrary;

    final docCats = [
      'All',
      ...{for (final d in docs) d['category'] as String}
    ];
    final libSources = [
      'All',
      ...{for (final l in lib) l['source'] as String}
    ];

    final shownDocs = _filter == 'All'
        ? docs
        : docs.where((d) => d['category'] == _filter).toList();
    final shownLib = _filter == 'All'
        ? lib
        : lib.where((l) => l['source'] == _filter).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(_tab == 0 ? 'Documentary Library' : 'Academic Library'),
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Switcher
                  Container(
                    padding: const EdgeInsets.all(4),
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
                      children: [
                        (0, 'Documentaries (${docs.length})'),
                        (1, 'Academic Library (${lib.length})'),
                      ].map((t) {
                        final act = _tab == t.$1;
                        return Expanded(
                          child: GestureDetector(
                            onTap: () {
                              HapticFeedback.selectionClick();
                              setState(() {
                                _tab = t.$1;
                                _filter = 'All';
                              });
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              padding: const EdgeInsets.symmetric(vertical: 9),
                              decoration: BoxDecoration(
                                color: act
                                    ? (isDark
                                        ? HeritageTheme.goldBright
                                        : HeritageTheme.navy)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(9),
                              ),
                              child: Text(
                                t.$2,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight:
                                      act ? FontWeight.w700 : FontWeight.w600,
                                  color: act
                                      ? (isDark
                                          ? HeritageTheme.midnightBg
                                          : Colors.white)
                                      : cs.onSurface.withValues(alpha: 0.72),
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    widget.data.disclaimer,
                    style: TextStyle(
                      fontSize: 10.8,
                      fontStyle: FontStyle.italic,
                      height: 1.38,
                      color: cs.onSurface.withValues(alpha: 0.58),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: (_tab == 0 ? docCats : libSources).map((f) {
                        final act = _filter == f;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(
                              f,
                              style: TextStyle(
                                fontSize: 11.2,
                                fontWeight: FontWeight.w600,
                                color: act
                                    ? (isDark
                                        ? HeritageTheme.midnightBg
                                        : Colors.white)
                                    : cs.onSurface,
                              ),
                            ),
                            selected: act,
                            onSelected: (_) {
                              HapticFeedback.selectionClick();
                              setState(() => _filter = f);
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
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (_, i) {
                  if (_tab == 0) {
                    final d = shownDocs[i];
                    return _resourceCard(
                      kicker: '${d['category']} · ${d['format']}'.toUpperCase(),
                      title: d['title'] as String,
                      subtitle: d['publisher'] as String,
                      body: d['description'] as String,
                      url: d['url'] as String,
                      icon: Icons.ondemand_video_outlined,
                      isDark: isDark,
                      cs: cs,
                    );
                  } else {
                    final l = shownLib[i];
                    return _resourceCard(
                      kicker:
                          '${l['source']} · ${l['difficulty']}'.toUpperCase(),
                      title: l['title'] as String,
                      subtitle:
                          '${l['author']} · ${l['date']} · ${l['period']}',
                      body: l['description'] as String,
                      url: l['url'] as String,
                      icon: Icons.account_balance_outlined,
                      isDark: isDark,
                      cs: cs,
                    );
                  }
                },
                childCount: _tab == 0 ? shownDocs.length : shownLib.length,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _resourceCard({
    required String kicker,
    required String title,
    required String subtitle,
    required String body,
    required String url,
    required IconData icon,
    required bool isDark,
    required ColorScheme cs,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? HeritageTheme.midnightSurface : HeritageTheme.pureWhite,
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
              Icon(icon, size: 15, color: HeritageTheme.gold),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  kicker,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: HeritageTheme.gold,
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
            title,
            style: const TextStyle(
              fontFamily: 'Georgia',
              fontSize: 16.5,
              fontWeight: FontWeight.w700,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 11.8,
              fontWeight: FontWeight.w600,
              color: cs.onSurface.withValues(alpha: 0.65),
            ),
          ),
          const SizedBox(height: 7),
          Text(
            body,
            style: TextStyle(
              fontSize: 12.6,
              height: 1.44,
              color: cs.onSurface.withValues(alpha: 0.8),
            ),
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: () => _open(url),
              icon: const Icon(Icons.open_in_new, size: 15),
              label: const Text('Open Official Resource',
                  style: TextStyle(fontSize: 12)),
            ),
          ),
        ],
      ),
    );
  }
}
