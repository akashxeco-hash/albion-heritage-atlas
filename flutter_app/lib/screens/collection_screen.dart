import 'package:flutter/material.dart';

import '../data/heritage_repository.dart';
import '../models/heritage_item.dart';

class CollectionScreen extends StatefulWidget {
  final HeritageCatalog catalog;
  final Map<String, CollectionRecord> collection;
  final void Function(HeritageItem item) onOpenItem;

  const CollectionScreen({
    super.key,
    required this.catalog,
    required this.collection,
    required this.onOpenItem,
  });

  @override
  State<CollectionScreen> createState() => _CollectionScreenState();
}

class _CollectionScreenState extends State<CollectionScreen> {
  String _filter = 'all';

  @override
  Widget build(BuildContext context) {
    final ids = widget.collection.keys
        .where(
          (id) => _filter == 'all' || widget.collection[id]?.status == _filter,
        )
        .toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'My Collection',
          style: Theme.of(context)
              .textTheme
              .headlineSmall
              ?.copyWith(fontFamily: 'Georgia', fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          children: [
            ChoiceChip(
              label: Text('All (${widget.collection.length})'),
              selected: _filter == 'all',
              onSelected: (_) => setState(() => _filter = 'all'),
            ),
            ChoiceChip(
              label: const Text('Saved'),
              selected: _filter == 'saved',
              onSelected: (_) => setState(() => _filter = 'saved'),
            ),
            ChoiceChip(
              label: const Text('Studied'),
              selected: _filter == 'studied',
              onSelected: (_) => setState(() => _filter = 'studied'),
            ),
            ChoiceChip(
              label: const Text('Visited'),
              selected: _filter == 'experienced',
              onSelected: (_) => setState(() => _filter = 'experienced'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (ids.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'No tracked items yet. Open any entry to mark it Saved, Studied, or Visited / Kept.',
              ),
            ),
          )
        else
          ...ids.map((id) {
            final item = widget.catalog.itemById(id);
            if (item == null) return const SizedBox.shrink();
            final rec = widget.collection[id]!;
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.asset(
                    item.image,
                    width: 62,
                    height: 52,
                    fit: BoxFit.cover,
                  ),
                ),
                title: Text(
                  item.title,
                  style: const TextStyle(
                    fontFamily: 'Georgia',
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(
                  '${rec.status.toUpperCase()} · ${item.nation}${rec.note.isNotEmpty ? '\n${rec.note}' : ''}',
                ),
                isThreeLine: rec.note.isNotEmpty,
                trailing: const Icon(Icons.chevron_right),
                onTap: () => widget.onOpenItem(item),
              ),
            );
          }),
      ],
    );
  }
}
