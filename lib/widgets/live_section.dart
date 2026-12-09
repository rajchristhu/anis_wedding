import 'package:material_ui/material_ui.dart';
import 'package:visibility_detector/visibility_detector.dart';

/// Wraps one page section so it repaints on its own layer and its
/// animations pause while it is scrolled off screen.
///
/// Without this, any animation anywhere on the page (a shimmer, a heartbeat)
/// would repaint the whole page every frame, and scrolling would re-record
/// it too.
class LiveSection extends StatefulWidget {
  /// Creates a section wrapper.
  const LiveSection({required this.child, super.key});

  /// The section content.
  final Widget child;

  @override
  State<LiveSection> createState() => _LiveSectionState();
}

class _LiveSectionState extends State<LiveSection> {
  final Key _key = UniqueKey();
  bool _onScreen = true;

  @override
  Widget build(BuildContext context) {
    return VisibilityDetector(
      key: _key,
      onVisibilityChanged: (info) {
        final onScreen = info.visibleFraction > 0;
        if (onScreen != _onScreen && mounted) {
          setState(() => _onScreen = onScreen);
        }
      },
      child: TickerMode(
        enabled: _onScreen,
        child: RepaintBoundary(child: widget.child),
      ),
    );
  }
}
