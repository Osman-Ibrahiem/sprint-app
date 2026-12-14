import 'package:flutter/material.dart';

/// The heights of the sticky bars at the bottom of the window (the tab bar,
/// the booking summary and selection bars), so a toast sits above them
/// (decision X4). A bar wraps itself in [StickyBottomBar]; the toast reads
/// [total].
abstract final class StickyBars {
  static final Map<Object, double> _heights = <Object, double>{};

  /// The summed height of the bars showing now.
  static final ValueNotifier<double> total = ValueNotifier<double>(0);

  static void _set(Object owner, double height) {
    if (_heights[owner] == height) return;
    _heights[owner] = height;
    _publish();
  }

  static void _remove(Object owner) {
    if (_heights.remove(owner) != null) _publish();
  }

  static void _publish() {
    final sum = _heights.values.fold<double>(0, (a, b) => a + b);
    // Registered during layout callbacks; notify after the frame.
    WidgetsBinding.instance.addPostFrameCallback((_) => total.value = sum);
  }
}

/// Registers the height of [child] (a bar that sticks to the bottom edge,
/// including its safe-area padding) for the whole time it is on screen.
class StickyBottomBar extends StatefulWidget {
  const StickyBottomBar({required this.child, super.key});

  final Widget child;

  @override
  State<StickyBottomBar> createState() => _StickyBottomBarState();
}

class _StickyBottomBarState extends State<StickyBottomBar> {
  final Object _owner = Object();

  void _measure() {
    if (!mounted) return;
    final box = context.findRenderObject();
    if (box is RenderBox && box.hasSize) {
      StickyBars._set(_owner, box.size.height);
    }
  }

  @override
  void dispose() {
    StickyBars._remove(_owner);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
    return widget.child;
  }
}
