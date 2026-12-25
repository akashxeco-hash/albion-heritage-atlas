import 'package:flutter/material.dart';

import '../models/heritage_item.dart';

class UkMapScreen extends StatefulWidget {
  final HeritageCatalog catalog;
  final void Function(HeritageItem item) onOpenItem;

  const UkMapScreen({
    super.key,
    required this.catalog,
    required this.onOpenItem,
  });

  @override
  State<UkMapScreen> createState() => _UkMapScreenState();
}

class _UkMapScreenState extends State<UkMapScreen> {
  String _nation = 'All';
  bool _showSites = true;
  bool _showAllPins = true;
  String? _selectedId;

  @override
  Widget build(BuildContext context) {
    final mapped = widget.catalog.items
        .where((i) => i.mapX != null && i.mapY != null)
        .where(
          (i) =>
              _nation == 'All' ||
              i.nation == _nation ||
              i.nation == 'All Britain',
        )
        .where((i) => i.category == 'architecture' ? _showSites : _showAllPins)
        .toList();
    final selected =
        mapped.where((i) => i.id == _selectedId).firstOrNull ??
        (mapped.isNotEmpty ? mapped.first : null);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Layered UK Heritage Map',
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(fontFamily: 'Georgia', fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            ...['All', 'England', 'Scotland', 'Wales', 'Northern Ireland'].map(
              (n) => ChoiceChip(
                label: Text(
                  n == 'All' ? 'All UK' : n,
                  style: const TextStyle(fontSize: 12),
                ),
                selected: _nation == n,
                onSelected: (_) => setState(() => _nation = n),
              ),
            ),
            FilterChip(
              label: const Text('Sacred Sites', style: TextStyle(fontSize: 12)),
              selected: _showSites,
              onSelected: (v) => setState(() => _showSites = v),
            ),
            FilterChip(
              label: const Text('All Pins', style: TextStyle(fontSize: 12)),
              selected: _showAllPins,
              onSelected: (v) => setState(() => _showAllPins = v),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          child: AspectRatio(
            aspectRatio: 0.78,
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Stack(
                  children: [
                    CustomPaint(
                      size: Size(constraints.maxWidth, constraints.maxHeight),
                      painter: _UkOutlinePainter(
                        Theme.of(context).colorScheme,
                        highlightNation: _nation,
                      ),
                    ),
                    ...mapped.map((it) {
                      final left =
                          ((it.mapX! - 100) / 480) * constraints.maxWidth;
                      final top =
                          ((it.mapY! - 60) / 670) * constraints.maxHeight;
                      final isSel = it.id == selected?.id;
                      return Positioned(
                        left: left - (isSel ? 10 : 7),
                        top: top - (isSel ? 10 : 7),
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedId = it.id),
                          child: Tooltip(
                            message: '${it.title} (${it.county})',
                            child: Container(
                              width: isSel ? 20 : 14,
                              height: isSel ? 20 : 14,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isSel
                                    ? Theme.of(context).colorScheme.tertiary
                                    : Theme.of(context).colorScheme.primary,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 2,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (selected != null)
          Card(
            child: ListTile(
              title: Text(
                selected.title,
                style: const TextStyle(
                  fontFamily: 'Georgia',
                  fontWeight: FontWeight.w700,
                ),
              ),
              subtitle: Text(
                '${selected.county} · ${selected.summary}',
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: FilledButton(
                onPressed: () => widget.onOpenItem(selected),
                child: const Text('Open'),
              ),
            ),
          ),
      ],
    );
  }
}

class _UkOutlinePainter extends CustomPainter {
  final ColorScheme cs;
  final String highlightNation;

  _UkOutlinePainter(this.cs, {required this.highlightNation});

  Offset _p(double x, double y, Size s) =>
      Offset(((x - 100) / 480) * s.width, ((y - 60) / 670) * s.height);

  void _drawPoly(
    Canvas c,
    Size s,
    List<List<double>> pts,
    Color fill,
    bool active,
  ) {
    final path = Path()
      ..moveTo(_p(pts[0][0], pts[0][1], s).dx, _p(pts[0][0], pts[0][1], s).dy);
    for (final pt in pts.skip(1)) {
      final o = _p(pt[0], pt[1], s);
      path.lineTo(o.dx, o.dy);
    }
    path.close();
    c.drawPath(
      path,
      Paint()
        ..color = fill.withValues(alpha: active ? 0.36 : 0.16)
        ..style = PaintingStyle.fill,
    );
    c.drawPath(
      path,
      Paint()
        ..color = cs.outline.withValues(alpha: 0.5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    _drawPoly(
      canvas,
      size,
      const [
        [225, 112],
        [268, 98],
        [314, 104],
        [344, 128],
        [374, 174],
        [388, 205],
        [368, 242],
        [338, 266],
        [382, 298],
        [342, 318],
        [252, 326],
        [216, 272],
        [202, 190],
      ],
      Colors.blueGrey,
      highlightNation == 'Scotland',
    );
    _drawPoly(
      canvas,
      size,
      const [
        [150, 352],
        [192, 342],
        [222, 368],
        [224, 404],
        [196, 430],
        [160, 420],
      ],
      Colors.teal,
      highlightNation == 'Northern Ireland',
    );
    _drawPoly(
      canvas,
      size,
      const [
        [294, 322],
        [342, 318],
        [382, 298],
        [424, 378],
        [470, 468],
        [536, 522],
        [500, 582],
        [522, 608],
        [442, 654],
        [276, 678],
        [182, 690],
        [204, 658],
        [292, 598],
        [294, 458],
        [286, 368],
      ],
      Colors.amber.shade700,
      highlightNation == 'England',
    );
    _drawPoly(
      canvas,
      size,
      const [
        [242, 456],
        [294, 458],
        [288, 504],
        [296, 554],
        [292, 598],
        [202, 580],
        [192, 554],
        [228, 488],
      ],
      Colors.red.shade700,
      highlightNation == 'Wales',
    );
  }

  @override
  bool shouldRepaint(covariant _UkOutlinePainter old) =>
      old.highlightNation != highlightNation;
}
