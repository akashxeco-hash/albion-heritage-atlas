import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/heritage_repository.dart';
import '../models/heritage_item.dart';
import '../theme/heritage_theme.dart';
import 'painting_viewer_screen.dart';

/// Dedicated Victorian Morals Gallery — every single one of the 16 virtues
/// displays its OWN unique museum oil painting with Roman numerals, motto,
/// animated daily reflection tracker, and fullscreen zoom inspection.
class MoralsScreen extends StatefulWidget {
  final HeritageCatalog catalog;
  final Map<String, CollectionRecord> collection;
  final void Function(HeritageItem item) onOpenItem;
  final void Function(String id, String status, String note) onTogglePracticed;

  const MoralsScreen({
    super.key,
    required this.catalog,
    required this.collection,
    required this.onOpenItem,
    required this.onTogglePracticed,
  });

  @override
  State<MoralsScreen> createState() => _MoralsScreenState();
}

class _MoralsScreenState extends State<MoralsScreen> {
  static const _roman = [
    'I',
    'II',
    'III',
    'IV',
    'V',
    'VI',
    'VII',
    'VIII',
    'IX',
    'X',
    'XI',
    'XII',
    'XIII',
    'XIV',
    'XV',
    'XVI',
  ];
  Map<String, PaintingItem> _paintingByPath = {};

  @override
  void initState() {
    super.initState();
    _loadMeta();
  }

  Future<void> _loadMeta() async {
    try {
      final raw =
          await rootBundle.loadString('assets/data/paintings_meta.json');
      final list = (jsonDecode(raw) as List)
          .map((e) => PaintingItem.fromJson(e as Map<String, dynamic>))
          .toList();
      if (mounted) {
        setState(() {
          _paintingByPath = {for (final p in list) p.path: p};
        });
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final morals = widget.catalog.items
        .where((i) => i.category == 'morals')
        .toList()
      ..sort((a, b) => a.id.compareTo(b.id));
    final practiced = morals.where((m) {
      final st = widget.collection[m.id]?.status;
      return st == 'studied' || st == 'experienced';
    }).length;
    final pct = morals.isEmpty ? 0.0 : practiced / morals.length;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cs = Theme.of(context).colorScheme;

    return CustomScrollView(
      slivers: [
        // Prestige Header with animated virtue completion ring
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'A CODE OF VIRTUE & HONOUR',
                        style: TextStyle(
                          color: HeritageTheme.gold,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.9,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'The 16 Victorian Morals',
                        style:
                            Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontFamily: 'Georgia',
                                  fontWeight: FontWeight.w700,
                                ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '“Live righteously, love kindly, act with integrity, and strive for a better world.”',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontStyle: FontStyle.italic,
                              color: cs.onSurface.withValues(alpha: 0.68),
                              height: 1.35,
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                // Animated Circular Progress Ring
                TweenAnimationBuilder<double>(
                  duration: const Duration(milliseconds: 520),
                  tween: Tween(begin: 0, end: pct),
                  curve: Curves.easeOutCubic,
                  builder: (_, val, __) => SizedBox(
                    width: 66,
                    height: 66,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 66,
                          height: 66,
                          child: CircularProgressIndicator(
                            value: val,
                            strokeWidth: 5,
                            backgroundColor: isDark
                                ? HeritageTheme.midnightBorder
                                : HeritageTheme.warmHairline,
                            color: HeritageTheme.gold,
                          ),
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '$practiced/16',
                              style: const TextStyle(
                                fontFamily: 'Georgia',
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              'KEPT',
                              style: TextStyle(
                                fontSize: 8.5,
                                letterSpacing: 1,
                                color: cs.onSurface.withValues(alpha: 0.55),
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
        ),

        // 16 Unique Painting Virtue Cards (ZERO duplicated images!)
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 14,
              childAspectRatio: 0.68,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, idx) {
                final item = morals[idx];
                final cleanTitle =
                    item.title.replaceFirst(RegExp(r'^\d+\.\s*'), '');
                final roman = idx < _roman.length ? _roman[idx] : '${idx + 1}';
                final st = widget.collection[item.id]?.status;
                final isDone = st == 'studied' || st == 'experienced';
                final paint = _paintingByPath[item.image];

                return TweenAnimationBuilder<double>(
                  duration: Duration(milliseconds: 240 + (idx % 6) * 55),
                  tween: Tween(begin: 0, end: 1),
                  curve: Curves.easeOutCubic,
                  builder: (_, val, child) => Opacity(
                    opacity: val,
                    child: Transform.translate(
                      offset: Offset(0, (1 - val) * 14),
                      child: child,
                    ),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      color: Theme.of(context).cardTheme.color,
                      border: Border.all(
                        color: isDone
                            ? HeritageTheme.gold
                            : (isDark
                                ? HeritageTheme.midnightBorder
                                : HeritageTheme.warmHairline),
                        width: isDone ? 1.4 : 0.9,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => widget.onOpenItem(item),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Unique Museum Oil Painting
                          Expanded(
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                Hero(
                                  tag: 'moral-${item.id}',
                                  child: Image.asset(
                                    item.image,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                Container(
                                  decoration: const BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        Color(0x55000000),
                                        Colors.transparent,
                                        Color(0x99000000),
                                      ],
                                    ),
                                  ),
                                ),
                                // Roman Numeral Medallion
                                Positioned(
                                  top: 8,
                                  left: 8,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: const Color(0xD90E1117),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: HeritageTheme.goldBright
                                            .withValues(alpha: 0.6),
                                      ),
                                    ),
                                    child: Text(
                                      roman,
                                      style: const TextStyle(
                                        fontFamily: 'Georgia',
                                        color: HeritageTheme.goldBright,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                                // Fullscreen zoom button
                                Positioned(
                                  bottom: 8,
                                  right: 8,
                                  child: InkWell(
                                    onTap: () {
                                      HapticFeedback.selectionClick();
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) => PaintingViewerScreen(
                                            painting: paint ??
                                                PaintingItem(
                                                  key: item.id,
                                                  path: item.image,
                                                  title: cleanTitle,
                                                  artist: 'Victorian Heritage',
                                                  date: item.year,
                                                  museum:
                                                      'Victoria & Albert Museum, London',
                                                ),
                                            heroTag: 'moral-${item.id}',
                                            virtueLabel:
                                                'Virtue $roman · $cleanTitle',
                                            virtueNote: item.summary,
                                          ),
                                        ),
                                      );
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.all(5),
                                      decoration: BoxDecoration(
                                        color: Colors.black
                                            .withValues(alpha: 0.55),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(Icons.zoom_in,
                                          color: Colors.white, size: 15),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  cleanTitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontFamily: 'Georgia',
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  item.summary,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    height: 1.3,
                                    color: cs.onSurface.withValues(alpha: 0.68),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                InkWell(
                                  borderRadius: BorderRadius.circular(18),
                                  onTap: () {
                                    HapticFeedback.lightImpact();
                                    widget.onTogglePracticed(
                                      item.id,
                                      isDone ? 'saved' : 'experienced',
                                      widget.collection[item.id]?.note ?? '',
                                    );
                                  },
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 220),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 5),
                                    decoration: BoxDecoration(
                                      color: isDone
                                          ? HeritageTheme.gold
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(18),
                                      border: Border.all(
                                        color: isDone
                                            ? HeritageTheme.gold
                                            : cs.onSurface
                                                .withValues(alpha: 0.25),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          isDone
                                              ? Icons.check_circle_rounded
                                              : Icons.circle_outlined,
                                          size: 13,
                                          color: isDone
                                              ? Colors.white
                                              : cs.onSurface
                                                  .withValues(alpha: 0.6),
                                        ),
                                        const SizedBox(width: 5),
                                        Text(
                                          isDone ? 'Practiced' : 'Mark Kept',
                                          style: TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w700,
                                            color: isDone
                                                ? Colors.white
                                                : cs.onSurface
                                                    .withValues(alpha: 0.72),
                                          ),
                                        ),
                                      ],
                                    ),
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
              childCount: morals.length,
            ),
          ),
        ),

        // Original Illustrated 16-Virtue Charter at the bottom (inspectable fullscreen!)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
            child: Card(
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const PaintingViewerScreen(
                      painting: PaintingItem(
                        key: 'victorian-charter',
                        path: 'assets/images/victorian_morals.jpg',
                        title: 'Victorian Morals — Illustrated Charter',
                        artist: 'Complete 16-Virtue Reference Plate',
                        date: '1837–1901 Tradition',
                        museum: 'Midnight White Archive',
                      ),
                      heroTag: 'charter-full',
                    ),
                  ),
                ),
                child: Column(
                  children: [
                    Hero(
                      tag: 'charter-full',
                      child: Image.asset(
                        'assets/images/victorian_morals.jpg',
                        fit: BoxFit.cover,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Complete Illustrated Charter',
                                  style: TextStyle(
                                    fontFamily: 'Georgia',
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  'Tap to pinch & zoom the full 16-virtue poster',
                                  style: TextStyle(fontSize: 11),
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.open_in_full,
                              size: 18, color: HeritageTheme.gold),
                        ],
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
