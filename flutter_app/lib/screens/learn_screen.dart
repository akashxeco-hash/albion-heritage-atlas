import 'package:flutter/material.dart';
import '../data/heritage_repository.dart';
import '../models/heritage_item.dart';
import '../theme/heritage_theme.dart';

/// Harvard CS50-inspired atmospheric syllabus view:
/// Background cathedral/morals photography + stacked highlighted pill list.
class LearnScreen extends StatefulWidget {
  final HeritageCatalog catalog;
  final Map<String, CollectionRecord> collection;
  final void Function(HeritageItem item) onOpenItem;

  const LearnScreen({
    super.key,
    required this.catalog,
    required this.collection,
    required this.onOpenItem,
  });

  @override
  State<LearnScreen> createState() => _LearnScreenState();
}

class _LearnScreenState extends State<LearnScreen> {
  int _selectedPathIdx = 0;

  @override
  Widget build(BuildContext context) {
    final paths = widget.catalog.studyPaths;
    final path = paths[_selectedPathIdx];
    final isMorals = path.id == 'path-victorian-morals';
    final bgAsset = isMorals
        ? 'assets/images/victorian_morals.jpg'
        : 'assets/images/hero_cathedral.jpg';

    final doneCount = path.itemIds.where((id) {
      final st = widget.collection[id]?.status;
      return st == 'studied' || st == 'experienced';
    }).length;
    final pct = path.itemIds.isEmpty ? 0.0 : doneCount / path.itemIds.length;

    return Stack(
      fit: StackFit.expand,
      children: [
        // Dramatic atmospheric backdrop (CS50 Screenshot 4 & 6 feel)
        Image.asset(bgAsset, fit: BoxFit.cover),
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                Color(0xEE0B0D12),
                Color(0xCC0B0D12),
                Color(0x880B0D12),
              ],
            ),
          ),
        ),
        SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Horizontal Study Path Selector
              SizedBox(
                height: 46,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                  itemCount: paths.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, idx) {
                    final sel = idx == _selectedPathIdx;
                    return ChoiceChip(
                      label: Text(
                        paths[idx].title.replaceFirst('The 16 ', ''),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: sel ? Colors.black : Colors.white,
                        ),
                      ),
                      selected: sel,
                      selectedColor: Colors.white,
                      backgroundColor: Colors.black.withValues(alpha: 0.45),
                      onSelected: (_) => setState(() => _selectedPathIdx = idx),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${path.level.toUpperCase()} · ${path.duration.toUpperCase()}',
                      style: const TextStyle(
                        color: HeritageTheme.gold,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.4,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      path.title,
                      style: const TextStyle(
                        fontFamily: 'Georgia',
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      path.subtitle,
                      style:
                          const TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: pct,
                              minHeight: 5,
                              backgroundColor: Colors.white24,
                              color: HeritageTheme.gold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          '$doneCount / ${path.itemIds.length} completed',
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 11),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Stacked CS50-style Lecture / Virtue List
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  itemCount: path.itemIds.length,
                  itemBuilder: (_, idx) {
                    final id = path.itemIds[idx];
                    final it = widget.catalog.itemById(id);
                    if (it == null) return const SizedBox.shrink();
                    final done = widget.collection[id]?.status == 'studied' ||
                        widget.collection[id]?.status == 'experienced';
                    final highlight = idx == 0 && !done;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Material(
                        color: highlight
                            ? Colors.white.withValues(alpha: 0.92)
                            : Colors.white.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(10),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () => widget.onOpenItem(it),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 12),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 28,
                                  child: done
                                      ? const Icon(Icons.check_circle,
                                          size: 18, color: HeritageTheme.gold)
                                      : Text(
                                          '${idx + 1}',
                                          style: TextStyle(
                                            color: highlight
                                                ? Colors.black54
                                                : Colors.white54,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                ),
                                Expanded(
                                  child: Text(
                                    it.title,
                                    style: TextStyle(
                                      fontFamily: 'Georgia',
                                      fontSize: 15,
                                      fontWeight: highlight
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: highlight
                                          ? Colors.black
                                          : Colors.white,
                                    ),
                                  ),
                                ),
                                Text(
                                  it.year,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: highlight
                                        ? Colors.black54
                                        : Colors.white54,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
