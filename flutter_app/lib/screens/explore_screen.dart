import 'package:flutter/material.dart';
import '../data/heritage_repository.dart';
import '../models/heritage_item.dart';
import '../theme/heritage_theme.dart';

class ExploreScreen extends StatefulWidget {
  final HeritageCatalog catalog;
  final Map<String, CollectionRecord> collection;
  final void Function(HeritageItem item) onOpenItem;
  final VoidCallback onOpenMap;
  final VoidCallback onOpenPaths;

  const ExploreScreen({
    super.key,
    required this.catalog,
    required this.collection,
    required this.onOpenItem,
    required this.onOpenMap,
    required this.onOpenPaths,
  });

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  String _selectedCat = 'All';
  String _selectedNation = 'All';
  String _query = '';
  bool _showSearch = false;

  static const _topTabs = [
    ['All', 'Featured'],
    ['architecture', 'Cathedrals'],
    ['hymns', 'Hymns'],
    ['literature', 'Literature'],
    ['morals', 'Morals'],
    ['royal', 'Royal'],
    ['food', 'Food'],
    ['sports', 'Sports'],
    ['etiquette', 'Etiquette'],
  ];

  bool _matchesNation(HeritageItem i) =>
      _selectedNation == 'All' ||
      i.nation == _selectedNation ||
      i.nation == 'All Britain';

  List<HeritageItem> _byCategory(String catId) => widget.catalog.items
      .where((i) => i.category == catId && _matchesNation(i))
      .toList();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cs = Theme.of(context).colorScheme;
    final filtered = widget.catalog.items.where((i) {
      if (_selectedCat != 'All' && i.category != _selectedCat) return false;
      if (!_matchesNation(i)) return false;
      if (_query.isNotEmpty) {
        final q = _query.toLowerCase();
        final hay =
            '${i.title} ${i.subtitle} ${i.region} ${i.county} ${i.summary} ${i.tags.join(' ')}'
                .toLowerCase();
        if (!hay.contains(q)) return false;
      }
      return true;
    }).toList();

    return CustomScrollView(
      slivers: [
        // 1. Full-bleed Painted Heritage Header + Translucent Tab Bar (CS50 Style)
        SliverToBoxAdapter(
          child: SizedBox(
            height: 225,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  'assets/images/hero_heritage_painting.jpg',
                  fit: BoxFit.cover,
                ),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.25),
                        Colors.black.withValues(alpha: 0.15),
                        Colors.black.withValues(alpha: 0.78),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: 16,
                  right: 16,
                  top: 14,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Text(
                          'ALBION HERITAGE ATLAS',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 2.0,
                            shadows: [
                              Shadow(blurRadius: 8, color: Colors.black87)
                            ],
                          ),
                        ),
                      ),
                      IconButton.filledTonal(
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.black.withValues(alpha: 0.45),
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () =>
                            setState(() => _showSearch = !_showSearch),
                        icon: Icon(_showSearch ? Icons.close : Icons.search,
                            size: 20),
                      ),
                    ],
                  ),
                ),
                // Bottom translucent category nav strip
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    height: 46,
                    color: const Color(0xCC12161E),
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      children: _topTabs.map((pair) {
                        final active = _selectedCat == pair[0];
                        return InkWell(
                          onTap: () => setState(() => _selectedCat = pair[0]),
                          child: Container(
                            alignment: Alignment.center,
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            decoration: BoxDecoration(
                              border: Border(
                                bottom: BorderSide(
                                  color: active
                                      ? HeritageTheme.crimsonBright
                                      : Colors.transparent,
                                  width: 2.5,
                                ),
                              ),
                            ),
                            child: Text(
                              pair[1],
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight:
                                    active ? FontWeight.w700 : FontWeight.w500,
                                color: active ? Colors.white : Colors.white70,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Optional Search Input
        if (_showSearch)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: TextField(
                autofocus: true,
                onChanged: (v) => setState(() => _query = v.trim()),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText:
                      'Search cathedrals, hymns, authors, counties, Victorian Morals…',
                  filled: true,
                  isDense: true,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ),

        // 2. Dramatic Cathedral Hero Showcase (Only on Featured with empty search)
        if (_selectedCat == 'All' && _query.isEmpty) ...[
          SliverToBoxAdapter(
            child: Container(
              margin: const EdgeInsets.fromLTRB(14, 14, 14, 10),
              height: 220,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.5 : 0.16),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset('assets/images/hero_cathedral.jpg',
                      fit: BoxFit.cover),
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          Color(0xF50B0D12),
                          Color(0xCC0B0D12),
                          Color(0x330B0D12),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: HeritageTheme.crimson,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'BRITISH & CHRISTIAN HERITAGE',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'A Thousand Years\nof Faith & Culture',
                          style: TextStyle(
                            fontFamily: 'Georgia',
                            fontSize: 22,
                            height: 1.15,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${widget.catalog.items.length} curated entries · 13 collections · Real UK map',
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 12),
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 8,
                          children: [
                            FilledButton.icon(
                              style: FilledButton.styleFrom(
                                backgroundColor: HeritageTheme.crimson,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 8),
                              ),
                              onPressed: widget.onOpenPaths,
                              icon: const Icon(Icons.play_arrow_rounded,
                                  size: 18),
                              label: const Text('Study Paths',
                                  style: TextStyle(fontSize: 12)),
                            ),
                            OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                side: const BorderSide(color: Colors.white60),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 8),
                              ),
                              onPressed: widget.onOpenMap,
                              icon: const Icon(Icons.map_outlined, size: 16),
                              label: const Text('Open Map',
                                  style: TextStyle(fontSize: 12)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 3. Vibrant Gradient Category Shelf Cards (exact CS50 bottom strip feel)
          SliverToBoxAdapter(
            child: SizedBox(
              height: 106,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                itemCount: widget.catalog.categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (context, idx) {
                  final c = widget.catalog.categories[idx];
                  final grad = HeritageTheme.categoryGradient(c.id);
                  final count = widget.catalog.items
                      .where((i) => i.category == c.id)
                      .length;
                  return InkWell(
                    onTap: () => setState(() => _selectedCat = c.id),
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      width: 164,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: grad,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: grad.first.withValues(alpha: 0.35),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Stack(
                        children: [
                          Positioned(
                            right: -6,
                            bottom: -8,
                            child: Icon(
                              HeritageTheme.categoryIcon(c.id),
                              size: 56,
                              color: Colors.white.withValues(alpha: 0.16),
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '$count ENTRIES',
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.8,
                                ),
                              ),
                              Text(
                                c.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontFamily: 'Georgia',
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  height: 1.15,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          // 4. Segmented Nation Pill Switcher
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 18, 14, 4),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    'All',
                    'England',
                    'Scotland',
                    'Wales',
                    'Northern Ireland'
                  ].map((n) {
                    final sel = _selectedNation == n;
                    return Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                        label: Text(n == 'All' ? 'All Britain' : n,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: sel ? Colors.white : cs.onSurface,
                            )),
                        selected: sel,
                        selectedColor: HeritageTheme.crimson,
                        onSelected: (_) => setState(() => _selectedNation = n),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ),

          // 5. Visual Media Carousels (CS50 16:9 Card Shelves)
          _buildCarouselShelf(
              'Sacred Cathedrals & Abbeys', _byCategory('architecture')),
          _buildVictorianMoralsPosterBanner(),
          _buildCarouselShelf('The 16 Victorian Morals', _byCategory('morals')),
          _buildCarouselShelf('Hymns & Christmas Carols', _byCategory('hymns')),
          _buildCarouselShelf(
              'Literature & Classic Poetry', _byCategory('literature')),
          _buildCarouselShelf(
              'Royal Traditions & Ceremony', _byCategory('royal')),
          _buildCarouselShelf(
              'Festivals & Christian Calendar', _byCategory('festivals')),
          _buildCarouselShelf('Music, Choral & Opera', _byCategory('music')),
          _buildCarouselShelf(
              'Food, Tea & Traditional Table', _byCategory('food')),
          _buildCarouselShelf(
              'Sports, Pastimes & Outdoors', _byCategory('sports')),
          _buildCarouselShelf('Etiquette & Country Code',
              [..._byCategory('etiquette'), ..._byCategory('civic')]),
          const SliverToBoxAdapter(child: SizedBox(height: 28)),
        ] else ...[
          // Category / Search Visual Grid View
          if (_selectedCat == 'morals') _buildVictorianMoralsPosterBanner(),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.92,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, idx) =>
                    _buildVisualCard(filtered[idx], compact: true),
                childCount: filtered.length,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildVictorianMoralsPosterBanner() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 18, 14, 4),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => setState(() => _selectedCat = 'morals'),
          child: Container(
            height: 185,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border:
                  Border.all(color: HeritageTheme.gold.withValues(alpha: 0.45)),
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  'assets/images/victorian_morals.jpg',
                  fit: BoxFit.cover,
                ),
                Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Color(0xE60B0D12)],
                    ),
                  ),
                ),
                const Positioned(
                  left: 16,
                  right: 16,
                  bottom: 14,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'CODE OF VIRTUE, DISCIPLINE & HONOUR',
                        style: TextStyle(
                          color: HeritageTheme.gold,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.4,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'The 16 Victorian Morals',
                        style: TextStyle(
                          fontFamily: 'Georgia',
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCarouselShelf(String title, List<HeritageItem> items) {
    if (items.isEmpty)
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontFamily: 'Georgia',
                        fontWeight: FontWeight.w700,
                      ),
                ),
                Text(
                  '${items.length}',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 178,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (_, idx) => SizedBox(
                width: 230,
                child: _buildVisualCard(items[idx]),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVisualCard(HeritageItem item, {bool compact = false}) {
    final rec = widget.collection[item.id];
    final grad = HeritageTheme.categoryGradient(item.category);
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => widget.onOpenItem(item),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: Theme.of(context).cardTheme.color,
          border: Border.all(
            color: Theme.of(context).brightness == Brightness.dark
                ? HeritageTheme.slateBorder
                : const Color(0xFFE2E5EC),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    item.image,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: grad),
                      ),
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.72),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: HeritageTheme.nationColor(item.nation),
                            ),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            item.nation == 'All Britain' ? 'UK' : item.nation,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (rec != null)
                    const Positioned(
                      top: 8,
                      right: 8,
                      child: CircleAvatar(
                        radius: 11,
                        backgroundColor: HeritageTheme.crimson,
                        child:
                            Icon(Icons.bookmark, size: 12, color: Colors.white),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.all(compact ? 9 : 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: compact ? 2 : 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Georgia',
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${item.county == "All Counties" ? item.year : item.county}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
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
