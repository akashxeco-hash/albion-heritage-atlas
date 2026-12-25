import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme/heritage_theme.dart';

class PaintingItem {
  final String key;
  final String path;
  final String title;
  final String artist;
  final String date;
  final String museum;
  final String wing;
  final String essay;
  final String url;
  final bool isPlate;
  final String source;

  const PaintingItem({
    required this.key,
    required this.path,
    required this.title,
    required this.artist,
    required this.date,
    required this.museum,
    this.wing = 'V&A Permanent Collection',
    this.essay = '',
    this.url = '',
    this.isPlate = false,
    this.source = 'Open Access Museum Collection',
  });

  factory PaintingItem.fromJson(Map<String, dynamic> j) => PaintingItem(
        key: j['key'] as String? ?? '',
        path: j['path'] as String? ?? '',
        title: j['title'] as String? ?? 'British Masterwork',
        artist: j['artist'] as String? ?? 'British School',
        date: j['date'] as String? ?? '',
        museum: j['museum'] as String? ?? 'Open Access Collection',
        wing: j['wing'] as String? ??
            ((j['key'] as String? ?? '').startsWith('m')
                ? '16 Virtue Studies'
                : 'V&A Permanent Collection'),
        essay: j['essay'] as String? ?? '',
        url: j['url'] as String? ?? '',
        isPlate: j['isPlate'] as bool? ?? false,
        source: j['source'] as String? ?? 'Victoria & Albert Museum, London',
      );
}

/// Interactive fullscreen museum painting inspector with 5x pinch-to-zoom,
/// toggleable curatorial placard, essay, and official museum link.
class PaintingViewerScreen extends StatefulWidget {
  final PaintingItem painting;
  final String heroTag;
  final String? virtueLabel;
  final String? virtueNote;

  const PaintingViewerScreen({
    super.key,
    required this.painting,
    required this.heroTag,
    this.virtueLabel,
    this.virtueNote,
  });

  @override
  State<PaintingViewerScreen> createState() => _PaintingViewerScreenState();
}

class _PaintingViewerScreenState extends State<PaintingViewerScreen> {
  bool _showPlacard = true;

  Future<void> _openUrl(String url) async {
    final uri = Uri.tryParse(url);
    if (uri != null) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.painting;
    final hasImage = !p.isPlate && p.path.isNotEmpty;

    return Scaffold(
      backgroundColor: hasImage ? Colors.black : HeritageTheme.midnightBg,
      body: GestureDetector(
        onTap: () {
          if (!hasImage) return;
          HapticFeedback.selectionClick();
          setState(() => _showPlacard = !_showPlacard);
        },
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (hasImage)
              InteractiveViewer(
                minScale: 0.9,
                maxScale: 5.0,
                child: Center(
                  child: Hero(
                    tag: widget.heroTag,
                    child: Image.asset(p.path, fit: BoxFit.contain),
                  ),
                ),
              )
            else
              Center(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 26),
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: HeritageTheme.midnightSurface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: HeritageTheme.goldBright.withValues(alpha: 0.55),
                      width: 1.2,
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.museum_outlined,
                          color: HeritageTheme.goldBright, size: 38),
                      const SizedBox(height: 14),
                      Text(
                        'CATALOGUE PLATE · ${p.wing.toUpperCase()}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: HeritageTheme.goldBright,
                          fontSize: 10,
                          letterSpacing: 1.6,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        p.title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: 'Georgia',
                          fontSize: 23,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${p.artist}${p.date.isNotEmpty ? " · ${p.date}" : ""}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 13.5),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        p.museum,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: Colors.white54, fontSize: 11.5),
                      ),
                      if (p.essay.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        const Divider(color: Colors.white12),
                        const SizedBox(height: 12),
                        Text(
                          p.essay,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            height: 1.5,
                          ),
                        ),
                      ],
                      if (p.url.isNotEmpty) ...[
                        const SizedBox(height: 20),
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: HeritageTheme.goldBright,
                            foregroundColor: HeritageTheme.midnightBg,
                          ),
                          onPressed: () => _openUrl(p.url),
                          icon: const Icon(Icons.open_in_new, size: 16),
                          label: const Text('View at Official Museum'),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            // Top bar
            AnimatedOpacity(
              duration: const Duration(milliseconds: 220),
              opacity: (!hasImage || _showPlacard) ? 1 : 0,
              child: SafeArea(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton.filled(
                          style: IconButton.styleFrom(
                            backgroundColor:
                                Colors.black.withValues(alpha: 0.55),
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.close),
                        ),
                        if (hasImage)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.55),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              'PINCH TO ZOOM · TAP FOR FRAME',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 10,
                                letterSpacing: 1.1,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // Bottom Museum Placard (when viewing image)
            if (hasImage)
              AnimatedPositioned(
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOutCubic,
                left: 16,
                right: 16,
                bottom: _showPlacard ? 20 : -340,
                child: SafeArea(
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: const Color(0xEB101218),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: HeritageTheme.goldBright.withValues(alpha: 0.38),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          (widget.virtueLabel ?? p.wing).toUpperCase(),
                          style: const TextStyle(
                            color: HeritageTheme.goldBright,
                            fontSize: 10,
                            letterSpacing: 1.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          p.title,
                          style: const TextStyle(
                            fontFamily: 'Georgia',
                            fontSize: 18.5,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            height: 1.18,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${p.artist}${p.date.isNotEmpty ? " · ${p.date}" : ""}',
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 12.8),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          p.museum,
                          style: const TextStyle(
                              color: Colors.white54, fontSize: 11),
                        ),
                        if (p.essay.isNotEmpty ||
                            widget.virtueNote != null) ...[
                          const SizedBox(height: 9),
                          Container(height: 1, color: Colors.white12),
                          const SizedBox(height: 9),
                          Text(
                            widget.virtueNote ?? p.essay,
                            maxLines: 4,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontStyle: FontStyle.italic,
                              fontSize: 12,
                              height: 1.4,
                            ),
                          ),
                        ],
                        if (p.url.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton.icon(
                              style: TextButton.styleFrom(
                                foregroundColor: HeritageTheme.goldBright,
                                padding: EdgeInsets.zero,
                                minimumSize: const Size(0, 32),
                              ),
                              onPressed: () => _openUrl(p.url),
                              icon: const Icon(Icons.open_in_new, size: 15),
                              label: const Text(
                                'Official Museum Record',
                                style: TextStyle(fontSize: 12),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
