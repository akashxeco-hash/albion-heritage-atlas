import 'package:flutter/material.dart';

import '../data/heritage_repository.dart';
import '../models/heritage_item.dart';

class LearnScreen extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Guided Study Paths',
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(fontFamily: 'Georgia', fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          'Structured courses including The 16 Victorian Morals, The Choral Year, and A Thousand Years of Stone & Glass.',
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: cs.onSurfaceVariant),
        ),
        const SizedBox(height: 14),
        ...catalog.studyPaths.map((p) {
          final done = p.itemIds.where((id) {
            final st = collection[id]?.status;
            return st == 'studied' || st == 'experienced';
          }).length;
          final pct = p.itemIds.isEmpty ? 0.0 : done / p.itemIds.length;
          return Card(
            margin: const EdgeInsets.only(bottom: 14),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${p.level} · ${p.duration}',
                    style: Theme.of(context).textTheme.labelSmall
                        ?.copyWith(color: cs.primary),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    p.title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontFamily: 'Georgia',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    p.subtitle,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: LinearProgressIndicator(
                          value: pct,
                          minHeight: 6,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '$done/${p.itemIds.length}',
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: p.itemIds.map((id) {
                      final it = catalog.itemById(id);
                      if (it == null) return const SizedBox.shrink();
                      final isDone =
                          collection[id]?.status == 'studied' ||
                          collection[id]?.status == 'experienced';
                      return ActionChip(
                        avatar: isDone
                            ? Icon(
                                Icons.check_circle,
                                size: 16,
                                color: cs.primary,
                              )
                            : null,
                        label: Text(
                          it.title,
                          style: const TextStyle(fontSize: 11),
                        ),
                        onPressed: () => onOpenItem(it),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}
