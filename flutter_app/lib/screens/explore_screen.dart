import 'package:flutter/material.dart';

import '../data/heritage_repository.dart';
import '../models/heritage_item.dart';

class ExploreScreen extends StatefulWidget {
  final HeritageCatalog catalog;
  final Map<String, CollectionRecord> collection;
  final void Function(HeritageItem item) onOpenItem;

  const ExploreScreen({
    super.key,
    required this.catalog,
    required this.collection,
    required this.onOpenItem,
  });

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  String _query = '';
  String _category = 'All';
  String _nation = 'All';

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final items = widget.catalog.items.where((i) {
      if (_category != 'All' && i.category != _category) return false;
      if (_nation != 'All' &&
          i.nation != _nation &&
          i.nation != 'All Britain') {
        return false;
      }
      if (_query.isNotEmpty) {
        final q = _query.toLowerCase();
        final hay =
            '${i.title} ${i.subtitle} ${i.region} ${i.county} ${i.summary} ${i.tags.join(' ')}'
                .toLowerCase();
        if (!hay.contains(q)) return false;
      }
      return true;
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            onChanged: (v) => setState(() => _query = v.trim()),
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: 'Search hymns, sites, Victorian Morals, etiquette…',
              isDense: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        SizedBox(
          height: 40,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children:
                ['All', 'England', 'Scotland', 'Wales', 'Northern Ireland']
                    .map(
                      (n) => Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          label: Text(
                            n == 'All' ? 'All UK' : n,
                            style: const TextStyle(fontSize: 12),
                          ),
                          selected: _nation == n,
                          onSelected: (_) => setState(() => _nation = n),
                        ),
                      ),
                    )
                    .toList(),
          ),
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 40,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: FilterChip(
                  label: Text(
                    'All (${widget.catalog.items.length})',
                    style: const TextStyle(fontSize: 12),
                  ),
                  selected: _category == 'All',
                  onSelected: (_) => setState(() => _category = 'All'),
                ),
              ),
              ...widget.catalog.categories.map((c) {
                final count = widget.catalog.items
                    .where((i) => i.category == c.id)
                    .length;
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: FilterChip(
                    label: Text(
                      '${c.name} ($count)',
                      style: const TextStyle(fontSize: 12),
                    ),
                    selected: _category == c.id,
                    onSelected: (_) => setState(() => _category = c.id),
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
            children: [
              if (_category == 'morals') ...[
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      Image.asset(
                        'assets/images/victorian_morals.jpg',
                        fit: BoxFit.cover,
                      ),
                      Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          children: [
                            Text(
                              'The Essence of Victorian Morals',
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(
                                    fontFamily: 'Georgia',
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '“Live righteously, love kindly, act with integrity, and strive for a better world. These are the true virtues of the Victorian way.”',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(fontStyle: FontStyle.italic),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],
              ...items.map((item) {
                final rec = widget.collection[item.id];
                final cat = widget.catalog.categoryById(item.category);
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => widget.onOpenItem(item),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${cat?.name ?? item.category} · ${item.nation}',
                                  style: Theme.of(context).textTheme.labelSmall
                                      ?.copyWith(color: cs.primary),
                                ),
                              ),
                              if (rec != null)
                                Icon(
                                  Icons.bookmark,
                                  size: 16,
                                  color: cs.secondary,
                                ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item.title,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  fontFamily: 'Georgia',
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          Text(
                            '${item.subtitle} · ${item.year}',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: cs.onSurfaceVariant),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            item.summary,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }
}
