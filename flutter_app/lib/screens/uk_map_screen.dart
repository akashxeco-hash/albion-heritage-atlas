import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../models/heritage_item.dart';
import '../theme/heritage_theme.dart';

/// Connected CARTO Basemaps API key passed via --dart-define=CARTO_API_KEY=...
const String _cartoApiKey = String.fromEnvironment('CARTO_API_KEY');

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

enum _MapStyle { positronWhite, voyager, darkMatter, terrain, offlineGeo }

class _UkMapScreenState extends State<UkMapScreen> {
  final MapController _mapCtrl = MapController();
  _MapStyle _style = _MapStyle.positronWhite;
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
            ? const Color(0xFF94A3B8)
            : const Color(0xFF334155);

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
        return HeritageTheme.gold.withValues(alpha: active ? 0.28 : 0.08);
      case 'Scotland':
        return const Color(0xFF245EA8).withValues(alpha: active ? 0.30 : 0.08);
      case 'Wales':
        return HeritageTheme.crimson.withValues(alpha: active ? 0.30 : 0.08);
      case 'Northern Ireland':
        return HeritageTheme.emerald.withValues(alpha: active ? 0.30 : 0.08);
      default:
        return const Color(0xFFCBD5E1).withValues(alpha: 0.45);
    }
  }

  String _cartoUrl(String path) {
    final q = _cartoApiKey.isNotEmpty ? '?key=$_cartoApiKey' : '';
    return 'https://basemaps.cartocdn.com/$path/{z}/{x}/{y}.png$q';
  }

  String _tileUrl() {
    switch (_style) {
      case _MapStyle.positronWhite:
        return _cartoUrl('light_all');
      case _MapStyle.voyager:
        return _cartoUrl('rastertiles/voyager');
      case _MapStyle.darkMatter:
        return _cartoUrl('dark_all');
      case _MapStyle.terrain:
        return 'https://tile.opentopomap.org/{z}/{x}/{y}.png';
      case _MapStyle.offlineGeo:
        return _cartoUrl('light_all');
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
    HapticFeedback.selectionClick();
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

  @override
  Widget build(BuildContext context) {
    final pins = _pins;
    final sel = _selected;
    final isDarkMap = _style == _MapStyle.darkMatter;

    return Stack(
      children: [
        FlutterMap(
          mapController: _mapCtrl,
          options: MapOptions(
            initialCenter: const LatLng(54.40, -2.80),
            initialZoom: 5.3,
            minZoom: 4.5,
            maxZoom: 18.0,
            backgroundColor:
                isDarkMap ? const Color(0xFF0A0D13) : const Color(0xFFE6EEF4),
          ),
          children: [
            if (_style != _MapStyle.offlineGeo)
              TileLayer(
                urlTemplate: _tileUrl(),
                userAgentPackageName: 'uk.albionheritage.albion_heritage_atlas',
                maxZoom: 19,
              ),
            if (_ukPolygons.isNotEmpty)
              PolygonLayer(
                polygons: _style == _MapStyle.offlineGeo
                    ? _ukPolygons
                    : _ukPolygons
                        .map((p) => Polygon(
                              points: p.points,
                              color: Colors.transparent,
                              borderColor: isDarkMap
                                  ? Colors.white.withValues(alpha: 0.28)
                                  : Colors.black.withValues(alpha: 0.20),
                              borderStrokeWidth: 1.0,
                            ))
                        .toList(),
              ),
            MarkerLayer(
              markers: pins.map((it) {
                final active = sel?.id == it.id;
                final col = it.category == 'architecture'
                    ? HeritageTheme.burgundy
                    : HeritageTheme.nationColor(it.nation);
                return Marker(
                  point: LatLng(it.lat!, it.lon!),
                  width: active ? 42 : 28,
                  height: active ? 42 : 28,
                  child: GestureDetector(
                    onTap: () {
                      HapticFeedback.lightImpact();
                      setState(() => _selected = it);
                      _mapCtrl.move(
                        LatLng(it.lat!, it.lon!),
                        _mapCtrl.camera.zoom < 7.5 ? 7.5 : _mapCtrl.camera.zoom,
                      );
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: col,
                        border: Border.all(
                          color: Colors.white,
                          width: active ? 3 : 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.35),
                            blurRadius: active ? 10 : 4,
                          ),
                        ],
                      ),
                      child: Icon(
                        HeritageTheme.categoryIcon(it.category),
                        size: active ? 19 : 13,
                        color: Colors.white,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            // Visible required CARTO & OpenStreetMap Attribution
            if (_style != _MapStyle.offlineGeo)
              Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsets.only(top: 86, right: 8),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: isDarkMap
                          ? Colors.black.withValues(alpha: 0.55)
                          : Colors.white.withValues(alpha: 0.80),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      _style == _MapStyle.terrain
                          ? '© OpenTopoMap · © OSM'
                          : '© CARTO · © OpenStreetMap',
                      style: TextStyle(
                        fontSize: 9,
                        color: isDarkMap ? Colors.white70 : Colors.black54,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),

        // Floating Nation & Layer Pills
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
                        elevation: 2,
                        borderRadius: BorderRadius.circular(20),
                        color: active
                            ? HeritageTheme.midnightInk
                            : Colors.white.withValues(alpha: 0.94),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () => _flyToNation(n),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 7),
                            child: Text(
                              n == 'All' ? 'All UK (${pins.length})' : n,
                              style: TextStyle(
                                color: active
                                    ? Colors.white
                                    : HeritageTheme.midnightInk,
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
                        elevation: 1,
                        borderRadius: BorderRadius.circular(16),
                        color: active
                            ? HeritageTheme.gold
                            : Colors.white.withValues(alpha: 0.90),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() => _layer = l);
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 5),
                            child: Text(
                              l,
                              style: TextStyle(
                                color: active
                                    ? Colors.white
                                    : HeritageTheme.midnightInk,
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

        // Map style & zoom buttons
        Positioned(
          right: 10,
          bottom: sel != null ? 168 : 24,
          child: Column(
            children: [
              _floatingMapBtn(
                  Icons.layers_rounded, 'Map style', () => _showStylePicker()),
              const SizedBox(height: 8),
              _floatingMapBtn(Icons.add, 'Zoom in', () {
                _mapCtrl.move(_mapCtrl.camera.center,
                    (_mapCtrl.camera.zoom + 1).clamp(4.5, 18.0));
              }),
              const SizedBox(height: 6),
              _floatingMapBtn(Icons.remove, 'Zoom out', () {
                _mapCtrl.move(_mapCtrl.camera.center,
                    (_mapCtrl.camera.zoom - 1).clamp(4.5, 18.0));
              }),
              const SizedBox(height: 6),
              _floatingMapBtn(Icons.my_location_rounded, 'Reset UK',
                  () => _flyToNation('All')),
            ],
          ),
        ),

        // Bottom Rich Photo Sheet
        if (sel != null)
          Positioned(
            left: 10,
            right: 10,
            bottom: 10,
            child: Material(
              elevation: 10,
              borderRadius: BorderRadius.circular(20),
              color: Colors.white,
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => widget.onOpenItem(sel),
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Image.asset(
                          sel.image,
                          width: 92,
                          height: 108,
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
                              '${sel.nation.toUpperCase()} · ${sel.county.toUpperCase()}',
                              style: const TextStyle(
                                color: HeritageTheme.gold,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.0,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              sel.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontFamily: 'Georgia',
                                color: HeritageTheme.midnightInk,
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
                                color: HeritageTheme.slateMuted,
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
                                    color: Colors.black45,
                                    fontSize: 10,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 11, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: HeritageTheme.midnightInk,
                                    borderRadius: BorderRadius.circular(14),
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
      color: Colors.white.withValues(alpha: 0.95),
      child: IconButton(
        tooltip: tip,
        onPressed: onTap,
        icon: Icon(icon, color: HeritageTheme.midnightInk, size: 20),
      ),
    );
  }

  void _showStylePicker() {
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
                'CARTO Atlas Layer Style',
                style: TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: 18,
                    fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              ...const [
                [
                  _MapStyle.positronWhite,
                  'Positron White',
                  'Clean gallery white atlas (CARTO API)'
                ],
                [
                  _MapStyle.voyager,
                  'Voyager Classic',
                  'Detailed roads, towns & labels (CARTO API)'
                ],
                [
                  _MapStyle.darkMatter,
                  'Midnight Atlas',
                  'Deep obsidian night map (CARTO API)'
                ],
                [
                  _MapStyle.terrain,
                  'Terrain Relief',
                  'Hills, lakes & elevations (OpenTopoMap)'
                ],
                [
                  _MapStyle.offlineGeo,
                  'Offline Coastline',
                  'Real Natural Earth 10m UK GeoJSON (zero data)'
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
