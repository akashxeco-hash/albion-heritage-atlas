import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/heritage_theme.dart';

class PaintingItem {
  final String key;
  final String path;
  final String title;
  final String artist;
  final String date;
  final String museum;

  const PaintingItem({
    required this.key,
    required this.path,
    required this.title,
    required this.artist,
    required this.date,
    required this.museum,
  });

  factory PaintingItem.fromJson(Map<String, dynamic> j) => PaintingItem(
        key: j['key'] as String? ?? '',
        path:
            j['path'] as String? ?? 'assets/images/hero_heritage_painting.jpg',
        title: j['title'] as String? ?? 'British Masterwork',
        artist: j['artist'] as String? ?? 'British School',
        date: j['date'] as String? ?? '',
        museum: j['museum'] as String? ?? 'Open Access Collection',
      );
}

/// Interactive fullscreen museum painting inspector with pinch-to-zoom
/// and toggleable gallery placard.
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

  @override
  Widget build(BuildContext context) {
    final p = widget.painting;
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          setState(() => _showPlacard = !_showPlacard);
        },
        child: Stack(
          fit: StackFit.expand,
          children: [
            InteractiveViewer(
              minScale: 0.9,
              maxScale: 5.0,
              child: Center(
                child: Hero(
                  tag: widget.heroTag,
                  child: Image.asset(p.path, fit: BoxFit.contain),
                ),
              ),
            ),
            // Top bar
            AnimatedOpacity(
              duration: const Duration(milliseconds: 220),
              opacity: _showPlacard ? 1 : 0,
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
            // Bottom Museum Placard
            AnimatedPositioned(
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
              left: 16,
              right: 16,
              bottom: _showPlacard ? 24 : -220,
              child: SafeArea(
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: const Color(0xEB101218),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: HeritageTheme.goldBright.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.virtueLabel != null) ...[
                        Text(
                          widget.virtueLabel!.toUpperCase(),
                          style: const TextStyle(
                            color: HeritageTheme.goldBright,
                            fontSize: 10,
                            letterSpacing: 1.6,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                      ],
                      Text(
                        p.title,
                        style: const TextStyle(
                          fontFamily: 'Georgia',
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${p.artist}${p.date.isNotEmpty ? " · ${p.date}" : ""}',
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 13),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        p.museum,
                        style: const TextStyle(
                            color: Colors.white54, fontSize: 11),
                      ),
                      if (widget.virtueNote != null) ...[
                        const SizedBox(height: 10),
                        Container(
                          height: 1,
                          color: Colors.white12,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          widget.virtueNote!,
                          style: const TextStyle(
                            color: Colors.white,
                            fontStyle: FontStyle.italic,
                            fontSize: 12,
                            height: 1.4,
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
