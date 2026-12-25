import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/heritage_repository.dart';
import '../models/heritage_item.dart';
import '../theme/heritage_theme.dart';

/// White — Home Showcase.
/// Gallery-grade minimalism inspired by classic museums and prestige editorial apps:
/// auto-breathing parallax Hero Carousel, crisp category pills, real oil paintings,
/// and smooth staggered visual shelves.
class ExploreScreen extends StatefulWidget {
  final HeritageCatalog catalog;
  final Map<String, CollectionRecord> collection;
  final void Function(HeritageItem item) onOpenItem;
  final VoidCallback onOpenGallery;
  final VoidCallback onOpenMorals;
  final VoidCallback onOpenMap;
  final VoidCallback onOpenEducation;
  final VoidCallback onOpenAcademy;

  const ExploreScreen({
    super.key,
    required this.catalog,
    required this.collection,
    required this.onOpenItem,
    required this.onOpenGallery,
    required this.onOpenMorals,
    required this.onOpenMap,
    required this.onOpenEducation,
    required this.onOpenAcademy,
  });

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final PageController _heroCtrl = PageController();
  Timer? _heroTimer;
  int _heroIdx = 0;
  String _selectedCat = 'All';
  String _selectedNation = 'All';
  String _query = '';
  bool _showSearch = false;

  final List<Map<String, String>> _heroes = const [
    {
      'kicker': 'ENGLISH CULTURE & TRADITION ACADEMY',
      'title': '14 Departments,\n161 Courses',
      'sub':
          'History, Food, Fashion, Literature, Etiquette, Art, Music & Language',
      'image': 'assets/images/academy/arch_cambridge_kings.jpg',
      'action': 'academy',
      'cta': 'Enter the Academy',
    },
    {
      'kicker': 'WHITE · PERMANENT COLLECTION',
      'title': 'British Canon,\nAngels & Sacred Art',
      'sub': '150+ paintings across Pre-Raphaelite, Celestial & V&A wings',
      'image': 'assets/images/hero_heritage_painting.jpg',
      'action': 'gallery',
      'cta': 'Enter Gallery',
    },
    {
      'kicker': 'OXFORD · BOLOGNA · ITALY',
      'title': 'History of\nEducation',
      'sub': 'Chris Day’s Oxford lecture & Italy’s age-14 track explorer',
      'image': 'assets/images/education/edu_oxford.jpg',
      'action': 'education',
      'cta': 'Open Lecture & Guide',
    },
    {
      'kicker': 'SACRED ARCHITECTURE',
      'title': 'A Thousand Years\nof Stone & Choir',
      'sub': 'Cathedrals, abbeys & Evensong across all four nations',
      'image': 'assets/images/hero_cathedral.jpg',
      'action': 'map',
      'cta': 'Open UK Atlas',
    },
    {
      'kicker': 'SIXTEEN UNIQUE PAINTINGS',
      'title': 'The 16\nVictorian Morals',
      'sub': 'Faith, honour, kindness, discipline & daily virtue tracker',
      'image': 'assets/images/paintings/m01_faith.jpg',
      'action': 'morals',
      'cta': 'Explore Virtues',
    },
  ];

  static const _tabs = [
    ['All', 'Curated'],
    ['architecture', 'Cathedrals'],
    ['hymns', 'Hymns'],
    ['literature', 'Literature'],
    ['music', 'Music'],
    ['royal', 'Royal'],
    ['food', 'Table'],
    ['sports', 'Sports'],
    ['etiquette', 'Manners'],
  ];

  @override
  void initState() {
    super.initState();
    _heroTimer = Timer.periodic(const Duration(seconds: 6), (_) {
      if (!mounted || !_heroCtrl.hasClients) return;
      final next = (_heroIdx + 1) % _heroes.length;
      _heroCtrl.animateToPage(
        next,
        duration: const Duration(milliseconds: 650),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _heroTimer?.cancel();
    _heroCtrl.dispose();
    super.dispose();
  }

  bool _matchesNation(HeritageItem i) =>
      _selectedNation == 'All' ||
      i.nation == _selectedNation ||
      i.nation == 'All Britain';

  List<HeritageItem> _byCat(String id) => widget.catalog.items
      .where((i) => i.category == id && _matchesNation(i))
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
        // 1. Minimalist Prestige Parallax Hero Carousel
        SliverToBoxAdapter(
          child: SizedBox(
            height: 285,
            child: Stack(
              children: [
                PageView.builder(
                  controller: _heroCtrl,
                  itemCount: _heroes.length,
                  onPageChanged: (i) => setState(() => _heroIdx = i),
                  itemBuilder: (_, idx) {
                    final h = _heroes[idx];
                    return Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(h['image']!, fit: BoxFit.cover),
                        Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Color(0x550A0C11),
                                Color(0x330A0C11),
                                Color(0xE80A0C11),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          left: 20,
                          right: 20,
                          bottom: 34,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                h['kicker']!,
                                style: const TextStyle(
                                  color: HeritageTheme.goldBright,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.8,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                h['title']!,
                                style: const TextStyle(
                                  fontFamily: 'Georgia',
                                  fontSize: 28,
                                  height: 1.1,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                h['sub']!,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12.5,
                                ),
                              ),
                              const SizedBox(height: 14),
                              FilledButton.icon(
                                style: FilledButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: HeritageTheme.midnightInk,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 9),
                                ),
                                onPressed: () {
                                  HapticFeedback.lightImpact();
                                  final act = h['action'];
                                  if (act == 'academy') widget.onOpenAcademy();
                                  if (act == 'gallery') widget.onOpenGallery();
                                  if (act == 'morals') widget.onOpenMorals();
                                  if (act == 'map') widget.onOpenMap();
                                  if (act == 'education') {
                                    widget.onOpenEducation();
                                  }
                                },
                                icon: const Icon(Icons.arrow_forward_rounded,
                                    size: 16),
                                label: Text(
                                  h['cta']!,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
                // Top Overlay Search Bar Trigger
                Positioned(
                  top: 12,
                  right: 12,
                  child: IconButton.filled(
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.black.withValues(alpha: 0.42),
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      setState(() => _showSearch = !_showSearch);
                    },
                    icon: Icon(_showSearch ? Icons.close : Icons.search,
                        size: 20),
                  ),
                ),
                // Animated Page Indicator Dots
                Positioned(
                  bottom: 14,
                  left: 20,
                  child: Row(
                    children: List.generate(_heroes.length, (i) {
                      final active = i == _heroIdx;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 260),
                        margin: const EdgeInsets.only(right: 6),
                        width: active ? 22 : 6,
                        height: 4,
                        decoration: BoxDecoration(
                          color: active
                              ? HeritageTheme.goldBright
                              : Colors.white38,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      );
                    }),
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
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: TextField(
                autofocus: true,
                onChanged: (v) => setState(() => _query = v.trim()),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: 'Search paintings, cathedrals, hymns, virtues…',
                  isDense: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ),

        // Clean Category Underline Tabs
        SliverToBoxAdapter(
          child: Container(
            height: 46,
            decoration: BoxDecoration(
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
              children: _tabs.map((pair) {
                final active = _selectedCat == pair[0];
                return InkWell(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _selectedCat = pair[0]);
                  },
                  child: Container(
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: active
                              ? (isDark
                                  ? HeritageTheme.goldBright
                                  : HeritageTheme.midnightInk)
                              : Colors.transparent,
                          width: 2.0,
                        ),
                      ),
                    ),
                    child: Text(
                      pair[1],
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: active ? FontWeight.w700 : FontWeight.w500,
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

        if (_selectedCat == 'All' && _query.isEmpty) ...[
          // Nation Segmented Switch
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 2),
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
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(
                          n == 'All' ? 'All Britain' : n,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: sel
                                ? (isDark
                                    ? HeritageTheme.midnightBg
                                    : Colors.white)
                                : cs.onSurface,
                          ),
                        ),
                        selected: sel,
                        onSelected: (_) {
                          HapticFeedback.selectionClick();
                          setState(() => _selectedNation = n);
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ),

          // Featured Prestigious Modules Strip: History of Education & Sacred/Canon Gallery
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 2),
              child: Row(
                children: [
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () {
                        HapticFeedback.lightImpact();
                        widget.onOpenEducation();
                      },
                      child: Container(
                        height: 112,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.asset(
                                'assets/images/education/edu_oxford.jpg',
                                fit: BoxFit.cover),
                            Container(
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Color(0x440A0C11),
                                    Color(0xE00A0C11)
                                  ],
                                ),
                              ),
                            ),
                            const Positioned(
                              left: 12,
                              right: 10,
                              bottom: 11,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'OXFORD & ITALY',
                                    style: TextStyle(
                                      color: HeritageTheme.goldBright,
                                      fontSize: 8.5,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 1.4,
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'History of Education',
                                    style: TextStyle(
                                      fontFamily: 'Georgia',
                                      color: Colors.white,
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      height: 1.15,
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
                  const SizedBox(width: 10),
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () {
                        HapticFeedback.lightImpact();
                        widget.onOpenGallery();
                      },
                      child: Container(
                        height: 112,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.asset(
                                'assets/images/hero_heritage_painting.jpg',
                                fit: BoxFit.cover),
                            Container(
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Color(0x440A0C11),
                                    Color(0xE00A0C11)
                                  ],
                                ),
                              ),
                            ),
                            const Positioned(
                              left: 12,
                              right: 10,
                              bottom: 11,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'CANON · ANGELS · MYTH',
                                    style: TextStyle(
                                      color: HeritageTheme.goldBright,
                                      fontSize: 8.5,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 1.4,
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'Fine Art Gallery',
                                    style: TextStyle(
                                      fontFamily: 'Georgia',
                                      color: Colors.white,
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      height: 1.15,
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
                ],
              ),
            ),
          ),

          // 16 Unique Victorian Morals Teaser Strip
          _buildCarousel(
            'The 16 Victorian Morals',
            'Each virtue paired with its own museum painting',
            _byCat('morals'),
            onMore: widget.onOpenMorals,
          ),
          _buildCarousel(
            'Sacred Cathedrals & Abbeys',
            'Gothic stone, stained glass & daily Evensong',
            _byCat('architecture'),
            onMore: widget.onOpenMap,
          ),
          _buildCarousel(
            'Literature, Poetry & Allegory',
            'From Beowulf & Shakespeare to Austen & Lewis',
            _byCat('literature'),
          ),
          _buildCarousel(
            'Hymns, Carols & Choral Heritage',
            'King’s College, Welsh chapels & Scottish Psalms',
            [..._byCat('hymns'), ..._byCat('music')],
          ),
          _buildCarousel(
            'Royal Ceremony & Calendar',
            'Coronations, Maundy alms & patron saints',
            [..._byCat('royal'), ..._byCat('festivals')],
          ),
          _buildCarousel(
            'The British Table & Countryside',
            'Tea, roasts, sports, pubs & proper etiquette',
            [..._byCat('food'), ..._byCat('sports'), ..._byCat('etiquette')],
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 28)),
        ] else ...[
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 14,
                crossAxisSpacing: 12,
                childAspectRatio: 0.84,
              ),
              delegate: SliverChildBuilderDelegate(
                (_, idx) => _buildCard(filtered[idx]),
                childCount: filtered.length,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildCarousel(String title, String subtitle, List<HeritageItem> items,
      {VoidCallback? onMore}) {
    if (items.isEmpty) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }
    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 22, 14, 10),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontFamily: 'Georgia',
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 11.5,
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.58),
                        ),
                      ),
                    ],
                  ),
                ),
                if (onMore != null)
                  TextButton(
                    onPressed: onMore,
                    child:
                        const Text('See all', style: TextStyle(fontSize: 12)),
                  ),
              ],
            ),
          ),
          SizedBox(
            height: 205,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (_, idx) => SizedBox(
                width: 220,
                child: _buildCard(items[idx]),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard(HeritageItem item) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final rec = widget.collection[item.id];
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        HapticFeedback.selectionClick();
        widget.onOpenItem(item);
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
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
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'item-${item.id}',
                    child: Image.asset(item.image, fit: BoxFit.cover),
                  ),
                  if (rec != null)
                    const Positioned(
                      top: 8,
                      right: 8,
                      child: CircleAvatar(
                        radius: 11,
                        backgroundColor: HeritageTheme.gold,
                        child:
                            Icon(Icons.bookmark, size: 12, color: Colors.white),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(11, 9, 11, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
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
                      Expanded(
                        child: Text(
                          item.county == 'All Counties'
                              ? item.year
                              : item.county,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.4,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withValues(alpha: 0.55),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    item.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Georgia',
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      height: 1.18,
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
