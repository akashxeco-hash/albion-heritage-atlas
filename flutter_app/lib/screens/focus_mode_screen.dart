import 'package:flutter/material.dart';

import '../models/heritage_item.dart';

class FocusModeScreen extends StatefulWidget {
  final HeritageCatalog catalog;
  final void Function(HeritageItem item) onOpenItem;

  const FocusModeScreen({
    super.key,
    required this.catalog,
    required this.onOpenItem,
  });

  @override
  State<FocusModeScreen> createState() => _FocusModeScreenState();
}

class _FocusModeScreenState extends State<FocusModeScreen> {
  String _nation = 'All';
  String _county = 'All';
  String _era = 'All';
  String _occupation = 'All';
  String _category = 'All';
  bool _readerMode = false;
  int _readerIdx = 0;

  List<HeritageItem> get _filtered => widget.catalog.items.where((i) {
        if (_nation != 'All' &&
            i.nation != _nation &&
            i.nation != 'All Britain') {
          return false;
        }
        if (_county != 'All' && i.county != _county) return false;
        if (_era != 'All' && i.era != _era) return false;
        if (_occupation != 'All' && !i.occupations.contains(_occupation)) {
          return false;
        }
        if (_category != 'All' && i.category != _category) return false;
        return true;
      }).toList();

  @override
  Widget build(BuildContext context) {
    final list = _filtered;
    if (_readerIdx >= list.length) _readerIdx = 0;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Focus Mode',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontFamily: 'Georgia',
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('List')),
                ButtonSegment(value: true, label: Text('Reader')),
              ],
              selected: {_readerMode},
              onSelectionChanged: (s) => setState(() => _readerMode = s.first),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: widget.catalog.presets
                .map(
                  (p) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ActionChip(
                      label: Text(p.name),
                      onPressed: () => setState(() {
                        _nation = p.nation;
                        _county = 'All';
                        _era = p.era;
                        _occupation = p.occupation;
                        _category = p.category;
                        _readerIdx = 0;
                      }),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                _dropdown(
                    'Nation',
                    _nation,
                    [
                      'All',
                      'England',
                      'Scotland',
                      'Wales',
                      'Northern Ireland',
                    ],
                    (v) => setState(() => _nation = v)),
                const SizedBox(height: 8),
                _dropdown(
                    'Historic County',
                    _county,
                    [
                      'All',
                      ...widget.catalog.counties,
                    ],
                    (v) => setState(() => _county = v)),
                const SizedBox(height: 8),
                _dropdown(
                    'Historical Era',
                    _era,
                    [
                      'All',
                      ...widget.catalog.eras,
                    ],
                    (v) => setState(() => _era = v)),
                const SizedBox(height: 8),
                _dropdown(
                    'Occupation / Vocation',
                    _occupation,
                    [
                      'All',
                      ...widget.catalog.occupations,
                    ],
                    (v) => setState(() => _occupation = v)),
                const SizedBox(height: 8),
                _dropdown(
                  'Category',
                  _category,
                  ['All', ...widget.catalog.categories.map((c) => c.id)],
                  (v) => setState(() => _category = v),
                  display: (v) => v == 'All'
                      ? 'All ${widget.catalog.categories.length} Categories'
                      : (widget.catalog.categoryById(v)?.name ?? v),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          '${list.length} entries in focus',
          style: Theme.of(context).textTheme.labelMedium,
        ),
        const SizedBox(height: 10),
        if (list.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text('No entries match this filter combination.'),
            ),
          )
        else if (_readerMode)
          _buildReader(list[_readerIdx], list.length)
        else
          ...list.map(
            (it) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.asset(
                    it.image,
                    width: 62,
                    height: 52,
                    fit: BoxFit.cover,
                  ),
                ),
                title: Text(
                  it.title,
                  style: const TextStyle(
                    fontFamily: 'Georgia',
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text('${it.nation} · ${it.county} · ${it.year}',
                    style: const TextStyle(fontSize: 12)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => widget.onOpenItem(it),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildReader(HeritageItem it, int total) => Card(
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 175,
              width: double.infinity,
              child: Image.asset(it.image, fit: BoxFit.cover),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${_readerIdx + 1} / $total · ${it.nation}',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    it.title,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontFamily: 'Georgia', fontWeight: FontWeight.w700),
                  ),
                  Text(
                    '${it.subtitle} · ${it.year}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  Text(it.summary),
                  const SizedBox(height: 12),
                  Text(
                    'Heritage Note: ${it.christianHeritageNote}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      OutlinedButton(
                        onPressed: () => setState(
                          () => _readerIdx = (_readerIdx - 1 + total) % total,
                        ),
                        child: const Text('Prev'),
                      ),
                      TextButton(
                        onPressed: () => widget.onOpenItem(it),
                        child: const Text('Links & Details'),
                      ),
                      FilledButton(
                        onPressed: () => setState(
                            () => _readerIdx = (_readerIdx + 1) % total),
                        child: const Text('Next'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      );

  Widget _dropdown(
    String label,
    String value,
    List<String> values,
    ValueChanged<String> onChanged, {
    String Function(String)? display,
  }) =>
      DropdownButtonFormField<String>(
        initialValue: value,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: label,
          isDense: true,
          border: const OutlineInputBorder(),
        ),
        items: values
            .map(
              (v) => DropdownMenuItem(
                value: v,
                child: Text(
                  display != null ? display(v) : v,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            )
            .toList(),
        onChanged: (v) {
          if (v != null) onChanged(v);
        },
      );
}
