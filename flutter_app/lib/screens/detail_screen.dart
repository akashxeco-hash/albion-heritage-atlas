import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/heritage_repository.dart';
import '../models/heritage_item.dart';

class DetailScreen extends StatefulWidget {
  final HeritageItem item;
  final HeritageCatalog catalog;
  final CollectionRecord? record;
  final void Function(String status, String note) onUpdateCollection;
  final VoidCallback onRemoveCollection;

  const DetailScreen({
    super.key,
    required this.item,
    required this.catalog,
    required this.record,
    required this.onUpdateCollection,
    required this.onRemoveCollection,
  });

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late final TextEditingController _noteCtrl;
  String? _status;

  @override
  void initState() {
    super.initState();
    _status = widget.record?.status;
    _noteCtrl = TextEditingController(text: widget.record?.note ?? '');
  }

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _openUrl(String url) async {
    final uri = Uri.tryParse(url);
    if (uri != null) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _toggleStatus(String target) {
    setState(() {
      if (_status == target) {
        _status = null;
        widget.onRemoveCollection();
      } else {
        _status = target;
        widget.onUpdateCollection(target, _noteCtrl.text);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final item = widget.item;
    final catName =
        widget.catalog.categoryById(item.category)?.name ?? item.category;

    return Scaffold(
      appBar: AppBar(title: Text(catName)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (item.category == 'morals') ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.asset(
                'assets/images/victorian_morals.jpg',
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 16),
          ],
          Text(
            '${item.nation} · ${item.county} · ${item.year}',
            style: Theme.of(context).textTheme.labelMedium
                ?.copyWith(color: cs.primary),
          ),
          const SizedBox(height: 6),
          Text(
            item.title,
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontFamily: 'Georgia', fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            item.subtitle,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              Chip(label: Text(item.era, style: const TextStyle(fontSize: 11))),
              ...item.occupations.map(
                (o) =>
                    Chip(label: Text(o, style: const TextStyle(fontSize: 11))),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(item.summary, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Christian & Historic Heritage',
                    style: Theme.of(context).textTheme.labelLarge
                        ?.copyWith(color: cs.primary),
                  ),
                  const SizedBox(height: 6),
                  Text(item.christianHeritageNote),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Custom, Visiting & Etiquette',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 6),
                  Text(item.etiquetteOrTip),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Track in My Collection',
            style: Theme.of(context).textTheme.labelLarge,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ChoiceChip(
                label: const Text('Save'),
                selected: _status == 'saved',
                onSelected: (_) => _toggleStatus('saved'),
              ),
              ChoiceChip(
                label: const Text('Studied'),
                selected: _status == 'studied',
                onSelected: (_) => _toggleStatus('studied'),
              ),
              ChoiceChip(
                label: const Text('Visited / Kept'),
                selected: _status == 'experienced',
                onSelected: (_) => _toggleStatus('experienced'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _noteCtrl,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Personal note',
              hintText: 'Reflections, visit date, hymn verse, or edition…',
              border: OutlineInputBorder(),
            ),
            onChanged: (val) =>
                widget.onUpdateCollection(_status ?? 'saved', val),
          ),
          const SizedBox(height: 20),
          Text(
            'Official Archives & Buying Links',
            style: Theme.of(context).textTheme.labelLarge,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: item.links.map((lk) {
              if (lk.type == 'official') {
                return FilledButton.icon(
                  onPressed: () => _openUrl(lk.url),
                  icon: const Icon(Icons.open_in_new, size: 16),
                  label: Text(lk.label),
                );
              }
              return OutlinedButton.icon(
                onPressed: () => _openUrl(lk.url),
                icon: const Icon(Icons.shopping_bag_outlined, size: 16),
                label: Text(lk.label),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
