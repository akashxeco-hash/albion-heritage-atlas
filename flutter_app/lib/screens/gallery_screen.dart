import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/heritage_theme.dart';
import 'painting_viewer_screen.dart';

/// Prestigious Museum Fine Art & Culture Gallery showcasing 20 real
/// public-domain oil paintings with pinch-to-zoom fullscreen inspection.
class GalleryScreen extends StatefulWidget {
  const GalleryScreen({super.key});

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  List<PaintingItem> _paintings = [];
  String _filter = 'All';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final raw = await rootBundle.loadString('assets/data/paintings_meta.json');
    final list = (jsonDecode(raw) as List)
        .map((e) => PaintingItem.fromJson(e as Map<String, dynamic>))
        .toList();
    if (mounted) setState(() => _paintings = list);
  }

  List<PaintingItem> get _filtered {
    if (_filter == 'All') return _paintings;
    if (_filter == 'Virtues') {
      return _paintings.where((p) => p.key.startsWith('m')).toList();
    }
    return _paintings.where((p) => p.key.startsWith('art_')).toList();
  }

  void _openPainting(PaintingItem p) {
    HapticFeedback.selectionClick();
    Navigator.of(context).push(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 340),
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

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final items = _filtered;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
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
                  'Fine Art & Paintings',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontFamily: 'Georgia',
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.2,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Curated oil paintings & cultural studies from the Victoria & Albert Museum, London and Art Institute of Chicago.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: cs.onSurface.withValues(alpha: 0.65),
                        height: 1.4,
                      ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: ['All', 'Masters', 'Virtues'].map((tab) {
                    final active = _filter == tab;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(
                          tab == 'All'
                              ? 'All (${_paintings.length})'
                              : tab == 'Masters'
                                  ? 'British Masters'
                                  : '16 Virtue Studies',
                          style: TextStyle(
                            fontSize: 12,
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
                          setState(() => _filter = tab);
                        },
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ),
        // Featured Lead Masterwork (Constable)
        if (_paintings.isNotEmpty && _filter == 'All')
          SliverToBoxAdapter(
            child: Builder(builder: (_) {
              final lead = _paintings.firstWhere(
                (p) => p.key == 'art_constable',
                orElse: () => _paintings.first,
              );
              return Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => _openPainting(lead),
                  child: Container(
                    height: 240,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black
                              .withValues(alpha: isDark ? 0.45 : 0.14),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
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
                              colors: [Colors.transparent, Color(0xE00A0C11)],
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
                              const Text(
                                'CURATOR’S FEATURE · TAP TO INSPECT',
                                style: TextStyle(
                                  color: HeritageTheme.goldBright,
                                  fontSize: 10,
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
                                '${lead.artist} · ${lead.museum}',
                                style: const TextStyle(
                                    color: Colors.white70, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        // Museum Wall Grid
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 14,
              childAspectRatio: 0.78,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, idx) {
                final p = items[idx];
                return TweenAnimationBuilder<double>(
                  duration: Duration(milliseconds: 260 + (idx % 6) * 55),
                  tween: Tween(begin: 0, end: 1),
                  curve: Curves.easeOutCubic,
                  builder: (_, val, child) => Opacity(
                    opacity: val,
                    child: Transform.translate(
                      offset: Offset(0, (1 - val) * 14),
                      child: child,
                    ),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => _openPainting(p),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        color: Theme.of(context).cardTheme.color,
                        border: Border.all(
                          color: isDark
                              ? HeritageTheme.midnightBorder
                              : HeritageTheme.warmHairline,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Padding(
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
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    height: 1.2,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  p.artist,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    color: cs.onSurface.withValues(alpha: 0.6),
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
