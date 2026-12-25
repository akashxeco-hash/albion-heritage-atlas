import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme/heritage_theme.dart';
import 'painting_viewer_screen.dart';

/// Prestigious 3-Collection Museum Hub:
///  1. British Canon (49 unique works across 7 wings, Pre-Raphaelite spotlight)
///  2. Sacred & Celestial (Angels, God, Christ, Heaven, Lucifer, Hell, Saints, Myth + 10 World Museums)
///  3. V&A & Virtues (16 unique Virtue Studies + V&A London highlights)
class GalleryScreen extends StatefulWidget {
  const GalleryScreen({super.key});

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  List<PaintingItem> _canon = [];
  List<PaintingItem> _sacred = [];
  List<Map<String, dynamic>> _museums = [];
  List<PaintingItem> _va = [];

  int _collection = 0; // 0=Canon, 1=Sacred & Celestial, 2=V&A & Virtues
  String _subFilter = 'All';

  static const _canonWings = [
    ['All', 'All Canon'],
    ['Victorian & Pre-Raphaelite', 'Pre-Raphaelite ★'],
    ['Royal & Classical', 'Royal & Classical'],
    ['Romantic Landscapes', 'Romantic'],
    ['Historical & Moral', 'Historical & Moral'],
    ['Aestheticism & Edwardian', 'Aestheticism'],
    ['Modern & Contemporary', 'Modern British'],
    ['Distinguished Additions', 'Distinguished'],
  ];

  static const _sacredWings = [
    ['All', 'All Sacred'],
    ['Angels & Archangels', 'Angels ★'],
    ['God & Divine Majesty', 'God & Majesty'],
    ['Christ & Holy Family', 'Jesus Christ'],
    ['Heaven & Paradise', 'Heaven & Paradise'],
    ['Fallen Angels & Lucifer', 'Fallen Angels'],
    ['Hell & Judgement', 'Hell & Judgement'],
    ['Bible & Saints', 'Bible & Saints'],
    ['Classical Mythology', 'Mythology'],
    ['Victorian Spiritual', 'Victorian Spiritual'],
    ['Museums', '10 Museums'],
  ];

  static const _vaWings = [
    ['All', 'All V&A'],
    ['Virtues', '16 Virtue Studies'],
    ['Masters', 'British Masters'],
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final vaRaw =
        await rootBundle.loadString('assets/data/paintings_meta.json');
    final vaList = (jsonDecode(vaRaw) as List)
        .map((e) => PaintingItem.fromJson(e as Map<String, dynamic>))
        .toList();

    List<PaintingItem> canonList = [];
    try {
      final canonRaw =
          await rootBundle.loadString('assets/data/canon_paintings.json');
      canonList = (jsonDecode(canonRaw) as List)
          .map((e) => PaintingItem.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {}

    List<PaintingItem> sacredList = [];
    List<Map<String, dynamic>> museumList = [];
    try {
      final sacredRaw =
          await rootBundle.loadString('assets/data/sacred_art.json');
      final decoded = jsonDecode(sacredRaw) as Map<String, dynamic>;
      sacredList = (decoded['works'] as List)
          .map((e) => PaintingItem.fromJson(e as Map<String, dynamic>))
          .toList();
      museumList = (decoded['museums'] as List).cast<Map<String, dynamic>>();
    } catch (_) {}

    if (mounted) {
      setState(() {
        _va = vaList;
        _canon = canonList;
        _sacred = sacredList;
        _museums = museumList;
      });
    }
  }

  List<List<String>> get _activeWings => _collection == 0
      ? _canonWings
      : (_collection == 1 ? _sacredWings : _vaWings);

  List<PaintingItem> get _filtered {
    if (_collection == 0) {
      if (_subFilter == 'All') return _canon;
      return _canon.where((p) => p.wing == _subFilter).toList();
    }
    if (_collection == 1) {
      if (_subFilter == 'All') return _sacred;
      if (_subFilter == 'Museums') return [];
      return _sacred.where((p) => p.wing == _subFilter).toList();
    }
    if (_subFilter == 'Virtues') {
      return _va.where((p) => p.key.startsWith('m')).toList();
    }
    if (_subFilter == 'Masters') {
      return _va.where((p) => p.key.startsWith('art_')).toList();
    }
    return _va;
  }

  void _openPainting(PaintingItem p) {
    HapticFeedback.selectionClick();
    Navigator.of(context).push(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 300),
        pageBuilder: (_, anim, __) => FadeTransition(
          opacity: anim,
          child: PaintingViewerScreen(
            painting: p,
            heroTag: 'gallery-${p.key}',
          ),
        ),
      ),
    );
  }

  Future<void> _openUrl(String url) async {
    final uri = Uri.tryParse(url);
    if (uri != null) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final items = _filtered;
    final totalAll = _canon.length + _sacred.length + _va.length;

    // Pick spotlight hero matching current collection
    PaintingItem? lead;
    String leadKicker = '';
    if (_collection == 0 && _subFilter == 'All') {
      final pr = _canon
          .where((p) => p.wing == 'Victorian & Pre-Raphaelite' && !p.isPlate)
          .toList();
      if (pr.isNotEmpty) {
        lead = pr.firstWhere(
          (p) => p.key == 'c18_lady_shalott',
          orElse: () => pr.first,
        );
        leadKicker = 'PRE-RAPHAELITE SPOTLIGHT · TAP TO ZOOM';
      }
    } else if (_collection == 1 && _subFilter == 'All') {
      final ang = _sacred
          .where((p) => p.wing == 'Angels & Archangels' && !p.isPlate)
          .toList();
      if (ang.isNotEmpty) {
        lead = ang.firstWhere(
          (p) => p.key == 's01_song_angels',
          orElse: () => ang.first,
        );
        leadKicker = 'CELESTIAL SPOTLIGHT · ANGELS & ARCHANGELS';
      }
    } else if (_collection == 2 && _subFilter == 'All' && _va.isNotEmpty) {
      lead = _va.firstWhere(
        (p) => p.key == 'art_constable',
        orElse: () => _va.first,
      );
      leadKicker = 'VICTORIA & ALBERT COLLECTION · LONDON';
    }

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'THE PERMANENT COLLECTION',
                  style: TextStyle(
                    color: HeritageTheme.gold,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2.0,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Fine Art Gallery',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontFamily: 'Georgia',
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.2,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$totalAll curated works across British Canon, Sacred & Celestial Art, and V&A Museum London.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: cs.onSurface.withValues(alpha: 0.65),
                        height: 1.38,
                      ),
                ),
                const SizedBox(height: 14),
                // Prestige 3-Collection Segmented Selector
                Container(
                  padding: const EdgeInsets.all(4),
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
                      (0, 'British Canon'),
                      (1, 'Sacred & Myth'),
                      (2, 'V&A · Virtues'),
                    ].map((seg) {
                      final active = _collection == seg.$1;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() {
                              _collection = seg.$1;
                              _subFilter = 'All';
                            });
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            padding: const EdgeInsets.symmetric(vertical: 9),
                            decoration: BoxDecoration(
                              color: active
                                  ? (isDark
                                      ? HeritageTheme.goldBright
                                      : HeritageTheme.midnightInk)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              seg.$2,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 11.3,
                                fontWeight:
                                    active ? FontWeight.w700 : FontWeight.w600,
                                color: active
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
                const SizedBox(height: 12),
                // Wing Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _activeWings.map((pair) {
                      final active = _subFilter == pair[0];
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(
                            pair[1],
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
                            setState(() => _subFilter = pair[0]);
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

        // Lead Spotlight Artwork
        if (lead != null)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 2, 16, 14),
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => _openPainting(lead!),
                child: Container(
                  height: 235,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black
                            .withValues(alpha: isDark ? 0.45 : 0.14),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Hero(
                        tag: 'gallery-${lead.key}',
                        child: Image.asset(lead.path, fit: BoxFit.cover),
                      ),
                      Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Colors.transparent, Color(0xEB0A0C11)],
                          ),
                        ),
                      ),
                      Positioned(
                        left: 18,
                        right: 18,
                        bottom: 16,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              leadKicker,
                              style: const TextStyle(
                                color: HeritageTheme.goldBright,
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.5,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              lead.title,
                              style: const TextStyle(
                                fontFamily: 'Georgia',
                                color: Colors.white,
                                fontSize: 21,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              '${lead.artist} · ${lead.date} · ${lead.museum}',
                              style: const TextStyle(
                                  color: Colors.white70, fontSize: 11.2),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

        // 10 Great World Museums Directory (inside Sacred & Myth -> 10 Museums)
        if (_collection == 1 && _subFilter == 'Museums')
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 30),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (_, i) {
                  final m = _museums[i];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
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
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor:
                            HeritageTheme.gold.withValues(alpha: 0.16),
                        child: const Icon(Icons.museum_outlined,
                            color: HeritageTheme.gold, size: 20),
                      ),
                      title: Text(
                        m['name'] as String,
                        style: const TextStyle(
                          fontFamily: 'Georgia',
                          fontWeight: FontWeight.w700,
                          fontSize: 14.5,
                        ),
                      ),
                      subtitle: Text(
                        m['city'] as String,
                        style: const TextStyle(fontSize: 12),
                      ),
                      trailing: const Icon(Icons.open_in_new, size: 17),
                      onTap: () => _openUrl(m['url'] as String),
                    ),
                  );
                },
                childCount: _museums.length,
              ),
            ),
          )
        else
          // Museum Wall Grid
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 14,
                childAspectRatio: 0.76,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, idx) {
                  final p = items[idx];
                  return TweenAnimationBuilder<double>(
                    duration: Duration(milliseconds: 220 + (idx % 6) * 40),
                    tween: Tween(begin: 0, end: 1),
                    curve: Curves.easeOutCubic,
                    builder: (_, val, child) => Opacity(
                      opacity: val,
                      child: Transform.translate(
                        offset: Offset(0, (1 - val) * 10),
                        child: child,
                      ),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => _openPainting(p),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          color: p.isPlate
                              ? (isDark
                                  ? HeritageTheme.midnightElevated
                                  : const Color(0xFFF3EFE6))
                              : Theme.of(context).cardTheme.color,
                          border: Border.all(
                            color: p.isPlate
                                ? HeritageTheme.gold.withValues(alpha: 0.55)
                                : (isDark
                                    ? HeritageTheme.midnightBorder
                                    : HeritageTheme.warmHairline),
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: p.isPlate || p.path.isEmpty
                                  ? Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(14),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          const Icon(Icons.museum_outlined,
                                              color: HeritageTheme.gold,
                                              size: 28),
                                          const SizedBox(height: 8),
                                          const Text(
                                            'CATALOGUE\nPLATE',
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              color: HeritageTheme.gold,
                                              fontSize: 9.5,
                                              fontWeight: FontWeight.w700,
                                              letterSpacing: 1.5,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            p.date,
                                            style: TextStyle(
                                              fontSize: 10.5,
                                              color: cs.onSurface
                                                  .withValues(alpha: 0.58),
                                            ),
                                          ),
                                        ],
                                      ),
                                    )
                                  : Padding(
                                      padding: const EdgeInsets.all(6),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(9),
                                        child: Hero(
                                          tag: 'gallery-${p.key}',
                                          child: Image.asset(
                                            p.path,
                                            width: double.infinity,
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                      ),
                                    ),
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(10, 2, 10, 10),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    p.title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontFamily: 'Georgia',
                                      fontSize: 12.1,
                                      fontWeight: FontWeight.w700,
                                      height: 1.18,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    p.artist,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 10.2,
                                      color:
                                          cs.onSurface.withValues(alpha: 0.6),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
                childCount: items.length,
              ),
            ),
          ),
      ],
    );
  }
}
