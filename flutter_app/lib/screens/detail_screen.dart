import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../data/heritage_repository.dart';
import '../models/heritage_item.dart';
import '../theme/heritage_theme.dart';

class DetailScreen extends StatefulWidget {
  final HeritageItem item;
  final HeritageCatalog catalog;
  final CollectionRecord? record;
  final void Function(String status, String note) onUpdateCollection;
  final VoidCallback onRemoveCollection;
  final void Function(String itemId)? onViewOnMap;

  const DetailScreen({
    super.key,
    required this.item,
    required this.catalog,
    required this.record,
    required this.onUpdateCollection,
    required this.onRemoveCollection,
    this.onViewOnMap,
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
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 260,
            pinned: true,
            backgroundColor: HeritageTheme.midnightBg,
            foregroundColor: Colors.white,
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'item-${item.id}',
                    child: Image.asset(item.image, fit: BoxFit.cover),
                  ),
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0x66000000),
                          Colors.transparent,
                          Color(0xF00C0E13),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: 16,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${catName.toUpperCase()} · ${item.nation.toUpperCase()}',
                          style: const TextStyle(
                            color: HeritageTheme.gold,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.4,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.title,
                          style: const TextStyle(
                            fontFamily: 'Georgia',
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            height: 1.15,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${item.subtitle} · ${item.year}',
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
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    Chip(
                        label: Text(item.era,
                            style: const TextStyle(fontSize: 11))),
                    if (item.county != 'All Counties')
                      Chip(
                          label: Text(item.county,
                              style: const TextStyle(fontSize: 11))),
                    ...item.occupations.map(
                      (o) => Chip(
                          label: Text(o, style: const TextStyle(fontSize: 11))),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(item.summary,
                    style: Theme.of(context)
                        .textTheme
                        .bodyLarge
                        ?.copyWith(height: 1.45)),
                const SizedBox(height: 16),
                if (item.lat != null &&
                    item.lon != null &&
                    widget.onViewOnMap != null) ...[
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      widget.onViewOnMap!(item.id);
                    },
                    icon: const Icon(Icons.location_on_outlined),
                    label: Text(
                      'View on Real UK Map (${item.county})',
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'CHRISTIAN & HISTORIC HERITAGE',
                          style: TextStyle(
                            color: HeritageTheme.gold,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.0,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(item.christianHeritageNote,
                            style: const TextStyle(height: 1.4)),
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
                          'CUSTOM, VISITING & ETIQUETTE',
                          style: TextStyle(
                            color: cs.primary,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.0,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(item.etiquetteOrTip,
                            style: const TextStyle(height: 1.4)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text('Track in My Collection',
                    style: Theme.of(context).textTheme.labelLarge),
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
                const SizedBox(height: 12),
                TextField(
                  controller: _noteCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Personal note',
                    hintText: 'Reflections, visit date, hymn verse, edition…',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (val) =>
                      widget.onUpdateCollection(_status ?? 'saved', val),
                ),
                const SizedBox(height: 20),
                Text('Official Archives & Buying Links',
                    style: Theme.of(context).textTheme.labelLarge),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: item.links.map((lk) {
                    if (lk.type == 'official') {
                      return FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: HeritageTheme.crimson,
                          foregroundColor: Colors.white,
                        ),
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
                const SizedBox(height: 28),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}
