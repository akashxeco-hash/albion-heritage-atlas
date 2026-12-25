import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../models/heritage_item.dart';
import '../theme/heritage_theme.dart';

class UkMapScreen extends StatefulWidget {
  final HeritageCatalog catalog;
  final void Function(HeritageItem item) onOpenItem;
  final String? focusItemId;

  const UkMapScreen({
    super.key,
    required this.catalog,
    required this.onOpenItem,
    this.focusItemId,
  });

  @override
  State<UkMapScreen> createState() => _UkMapScreenState();
}

enum _MapStyle { standard, dark, terrain, offlineGeo }

class _UkMapScreenState extends State<UkMapScreen> {
  final MapController _mapCtrl = MapController();
  _MapStyle _style = _MapStyle.standard;
  String _nation = 'All';
  String _layer = 'All';
  HeritageItem? _selected;
  List<Polygon> _ukPolygons = [];

  @override
  void initState() {
    super.initState();
    _loadGeoJson();
    if (widget.focusItemId != null) {
      final it = widget.catalog.itemById(widget.focusItemId!);
      if (it != null && it.lat != null && it.lon != null) {
        _selected = it;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _mapCtrl.move(LatLng(it.lat!, it.lon!), 10.0);
        });
      }
    } else {
      _selected = widget.catalog.itemById('arc-westminster-abbey');
    }
  }

  Future<void> _loadGeoJson() async {
    try {
      final raw =
          await rootBundle.loadString('assets/data/uk_subunits.geojson');
      final fc = jsonDecode(raw) as Map<String, dynamic>;
      final polys = <Polygon>[];
      for (final f in (fc['features'] as List)) {
        final name = (f['properties'] as Map)['name'] as String;
        final geom = f['geometry'] as Map<String, dynamic>;
        final type = geom['type'] as String;
        final coords = geom['coordinates'] as List;

        final color = _polygonColor(name);
        final border = name == 'Ireland'
            ? const Color(0xFF475569)
            : Colors.white.withValues(alpha: 0.72);

        List<List<dynamic>> ringsList = [];
        if (type == 'Polygon') {
          ringsList.add(coords);
        } else if (type == 'MultiPolygon') {
          for (final poly in coords) {
            ringsList.add(poly as List);
          }
        }
        for (final polyRings in ringsList) {
          final outer = (polyRings[0] as List)
              .map((pt) =>
                  LatLng((pt[1] as num).toDouble(), (pt[0] as num).toDouble()))
              .toList();
          polys.add(Polygon(
            points: outer,
            color: color,
            borderColor: border,
            borderStrokeWidth: 1.0,
          ));
        }
      }
      if (mounted) setState(() => _ukPolygons = polys);
    } catch (_) {}
  }

  Color _polygonColor(String name) {
    final active = _nation == 'All' || _nation == name;
    switch (name) {
      case 'England':
        return HeritageTheme.gold.withValues(alpha: active ? 0.30 : 0.08);
      case 'Scotland':
        return const Color(0xFF2E6DB4).withValues(alpha: active ? 0.34 : 0.08);
      case 'Wales':
        return HeritageTheme.crimson.withValues(alpha: active ? 0.34 : 0.08);
      case 'Northern Ireland':
        return HeritageTheme.emerald.withValues(alpha: active ? 0.34 : 0.08);
      default:
        return const Color(0xFF64748B).withValues(alpha: 0.14);
    }
  }

  List<HeritageItem> get _pins => widget.catalog.items
          .where((i) => i.lat != null && i.lon != null)
          .where((i) =>
              _nation == 'All' ||
              i.nation == _nation ||
              i.nation == 'All Britain')
          .where((i) {
        if (_layer == 'All') return true;
        if (_layer == 'Sites') return i.category == 'architecture';
        if (_layer == 'Hymns') {
          return i.category == 'hymns' || i.category == 'music';
        }
        if (_layer == 'Literature') {
          return i.category == 'literature' || i.category == 'screen';
        }
        if (_layer == 'Royal') {
          return i.category == 'royal' || i.category == 'festivals';
        }
        if (_layer == 'Food & Sports') {
          return i.category == 'food' ||
              i.category == 'sports' ||
              i.category == 'civic';
        }
        return true;
      }).toList();

  void _flyToNation(String nation) {
    setState(() => _nation = nation);
    switch (nation) {
      case 'Scotland':
        _mapCtrl.move(const LatLng(56.49, -4.20), 6.2);
        break;
      case 'England':
        _mapCtrl.move(const LatLng(52.55, -1.55), 6.2);
        break;
      case 'Wales':
        _mapCtrl.move(const LatLng(52.30, -3.75), 7.0);
        break;
      case 'Northern Ireland':
        _mapCtrl.move(const LatLng(54.60, -6.70), 7.7);
        break;
      default:
        _mapCtrl.move(const LatLng(54.40, -2.80), 5.3);
    }
  }

  String _tileUrl() {
    switch (_style) {
      case _MapStyle.dark:
        return 'https://basemaps.cartocdn.com/dark_all/{z}/{x}/{y}.png';
      case _MapStyle.terrain:
        return 'https://tile.opentopomap.org/{z}/{x}/{y}.png';
      case _MapStyle.standard:
      case _MapStyle.offlineGeo:
        return 'https://basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}.png';
    }
  }

  @override
  Widget build(BuildContext context) {
    final pins = _pins;
    final sel = _selected;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Stack(
      children: [
        // Real interactive zoom/pan UK map (OSM/CartoDB tiles + Natural Earth 10m offline coastlines)
        FlutterMap(
          mapController: _mapCtrl,
          options: MapOptions(
            initialCenter: const LatLng(54.40, -2.80),
            initialZoom: 5.3,
            minZoom: 4.5,
            maxZoom: 17.0,
            backgroundColor: _style == _MapStyle.offlineGeo
                ? (isDark ? const Color(0xFF0A1628) : const Color(0xFFD6E6F2))
                : const Color(0xFF1A2230),
          ),
          children: [
            if (_style != _MapStyle.offlineGeo)
              TileLayer(
                urlTemplate: _tileUrl(),
                userAgentPackageName: 'uk.albionheritage.albion_heritage_atlas',
                maxZoom: 18,
              ),
            if (_ukPolygons.isNotEmpty)
              PolygonLayer(
                polygons: _style == _MapStyle.offlineGeo
                    ? _ukPolygons
                    : _ukPolygons
                        .map((p) => Polygon(
                              points: p.points,
                              color: Colors.transparent,
                              borderColor: _style == _MapStyle.dark
                                  ? Colors.white.withValues(alpha: 0.35)
                                  : Colors.black.withValues(alpha: 0.25),
                              borderStrokeWidth: 1.2,
                            ))
                        .toList(),
              ),
            MarkerLayer(
              markers: pins.map((it) {
                final active = sel?.id == it.id;
                final col = it.category == 'architecture'
                    ? HeritageTheme.crimsonBright
                    : HeritageTheme.nationColor(it.nation);
                return Marker(
                  point: LatLng(it.lat!, it.lon!),
                  width: active ? 40 : 28,
                  height: active ? 40 : 28,
                  child: GestureDetector(
                    onTap: () {
                      setState(() => _selected = it);
                      _mapCtrl.move(
                          LatLng(it.lat!, it.lon!),
                          _mapCtrl.camera.zoom < 7.5
                              ? 7.5
                              : _mapCtrl.camera.zoom);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: col,
                        border: Border.all(
                          color: Colors.white,
                          width: active ? 3 : 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.45),
                            blurRadius: active ? 10 : 4,
                          ),
                        ],
                      ),
                      child: Icon(
                        HeritageTheme.categoryIcon(it.category),
                        size: active ? 18 : 13,
                        color: Colors.white,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),

        // Top Floating Controls: Nation pills + Layer chips
        Positioned(
          top: 10,
          left: 10,
          right: 10,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    'All',
                    'England',
                    'Scotland',
                    'Wales',
                    'Northern Ireland'
                  ].map((n) {
                    final active = _nation == n;
                    return Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: Material(
                        elevation: 3,
                        borderRadius: BorderRadius.circular(20),
                        color: active
                            ? HeritageTheme.crimson
                            : const Color(0xE8131722),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () => _flyToNation(n),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 7),
                            child: Text(
                              n == 'All' ? 'All UK (${pins.length})' : n,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 6),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    'All',
                    'Sites',
                    'Hymns',
                    'Literature',
                    'Royal',
                    'Food & Sports'
                  ].map((l) {
                    final active = _layer == l;
                    return Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: Material(
                        elevation: 2,
                        borderRadius: BorderRadius.circular(16),
                        color: active ? Colors.white : const Color(0xD91A1F2B),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () => setState(() => _layer = l),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 5),
                            child: Text(
                              l,
                              style: TextStyle(
                                color: active ? Colors.black : Colors.white70,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),

        // Right-side Map Style & Zoom Buttons
        Positioned(
          right: 10,
          bottom: sel != null ? 175 : 24,
          child: Column(
            children: [
              _floatingMapBtn(
                Icons.layers_rounded,
                'Map style',
                () => _showStylePicker(context),
              ),
              const SizedBox(height: 8),
              _floatingMapBtn(Icons.add, 'Zoom in', () {
                _mapCtrl.move(_mapCtrl.camera.center,
                    (_mapCtrl.camera.zoom + 1).clamp(4.5, 17.0));
              }),
              const SizedBox(height: 6),
              _floatingMapBtn(Icons.remove, 'Zoom out', () {
                _mapCtrl.move(_mapCtrl.camera.center,
                    (_mapCtrl.camera.zoom - 1).clamp(4.5, 17.0));
              }),
              const SizedBox(height: 6),
              _floatingMapBtn(Icons.my_location_rounded, 'Reset UK', () {
                _flyToNation('All');
              }),
            ],
          ),
        ),

        // Bottom Rich Photo Inspector Card
        if (sel != null)
          Positioned(
            left: 10,
            right: 10,
            bottom: 10,
            child: Material(
              elevation: 10,
              borderRadius: BorderRadius.circular(18),
              color: const Color(0xF5141821),
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => widget.onOpenItem(sel),
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.asset(
                          sel.image,
                          width: 92,
                          height: 112,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${sel.nation} · ${sel.county}',
                              style: const TextStyle(
                                color: HeritageTheme.gold,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              sel.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontFamily: 'Georgia',
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                height: 1.15,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              sel.summary,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 11,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '${sel.lat?.toStringAsFixed(3)}°N, ${sel.lon?.toStringAsFixed(3)}°E',
                                  style: const TextStyle(
                                    color: Colors.white54,
                                    fontSize: 10,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: HeritageTheme.crimson,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Text(
                                    'Open →',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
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
            ),
          ),
      ],
    );
  }

  Widget _floatingMapBtn(IconData icon, String tip, VoidCallback onTap) {
    return Material(
      elevation: 4,
      shape: const CircleBorder(),
      color: const Color(0xE8131722),
      child: IconButton(
        tooltip: tip,
        onPressed: onTap,
        icon: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }

  void _showStylePicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Map Layer Style',
                style: TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: 18,
                    fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              ...const [
                [
                  _MapStyle.standard,
                  'Voyager Atlas',
                  'Clean crisp road & coastline map (CartoDB)'
                ],
                [
                  _MapStyle.dark,
                  'Dark Heritage',
                  'Obsidian night atlas matching cinema theme'
                ],
                [
                  _MapStyle.terrain,
                  'Terrain Relief',
                  'Hills, lakes & elevations (OpenTopoMap)'
                ],
                [
                  _MapStyle.offlineGeo,
                  'Offline Coastline',
                  'Real Natural Earth 10m GeoJSON (zero data)'
                ],
              ].map((row) {
                final st = row[0] as _MapStyle;
                return ListTile(
                  leading: Icon(_style == st
                      ? Icons.radio_button_checked
                      : Icons.radio_button_off),
                  title: Text(row[1] as String),
                  subtitle: Text(row[2] as String,
                      style: const TextStyle(fontSize: 12)),
                  onTap: () {
                    setState(() => _style = st);
                    Navigator.pop(context);
                  },
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
