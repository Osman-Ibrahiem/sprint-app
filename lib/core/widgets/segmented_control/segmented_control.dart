import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:sprint/core/adaptive/adaptive_haptics.dart';
import 'package:sprint/core/adaptive/adaptive_pressable.dart';
import 'package:sprint/core/tokens/context_extensions.dart';
import 'package:sprint/core/tokens/reduced_motion.dart';
import 'package:sprint/core/tokens/sprint_extras.dart';
import 'package:sprint/core/tokens/sprint_motion.g.dart';
import 'package:sprint/core/tokens/sprint_radius.g.dart';
import 'package:sprint/core/tokens/sprint_size.g.dart';
import 'package:sprint/core/tokens/sprint_spacing.g.dart';

/// Two to four short choices on one track, the open one raised and sliding to
/// where it was asked (Segmented README, FR-MYB-02). More choices, or longer
/// words, take a menu. Every segment is as wide as the others, its hit area is
/// the whole height of the track, and the arrow keys move the selection.
///
/// It switches what is under it, so a screen reader meets a list of tabs.
class SegmentedControl extends StatefulWidget {
  const SegmentedControl({
    required this.labels,
    required this.selected,
    required this.onChanged,
    this.semanticLabel,
    super.key,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onChanged;

  /// Names the whole group for a screen reader ("حجوزاتي").
  final String? semanticLabel;

  static ValueKey<String> segmentKey(int i) => ValueKey<String>('segment-$i');
  static const thumbKey = ValueKey<String>('segment-thumb');

  @override
  State<SegmentedControl> createState() => _SegmentedControlState();
}

class _SegmentedControlState extends State<SegmentedControl> {
  final List<FocusNode> _nodes = [];

  @override
  void initState() {
    super.initState();
    _syncNodes();
  }

  @override
  void didUpdateWidget(SegmentedControl oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncNodes();
  }

  void _syncNodes() {
    assert(
      widget.labels.length >= 2 && widget.labels.length <= 4,
      'two to four choices',
    );
    while (_nodes.length < widget.labels.length) {
      _nodes.add(FocusNode(debugLabel: 'segment-${_nodes.length}'));
    }
    while (_nodes.length > widget.labels.length) {
      _nodes.removeLast().dispose();
    }
  }

  @override
  void dispose() {
    for (final node in _nodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _select(int i) {
    if (i != widget.selected) AdaptiveHaptics.selection(context);
    widget.onChanged(i);
  }

  KeyEventResult _onKey(FocusNode _, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final step = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowLeft => rtl ? 1 : -1,
      LogicalKeyboardKey.arrowRight => rtl ? -1 : 1,
      _ => 0,
    };
    final focused = _nodes.indexWhere((node) => node.hasFocus);
    final next = focused + step;
    if (step == 0 || focused < 0 || next < 0 || next >= _nodes.length) {
      return KeyEventResult.ignored;
    }
    _nodes[next].requestFocus();
    _select(next);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final count = widget.labels.length;

    // `radius-lg` is more than half of one line's height, so the track is a
    // capsule; at a very large text it wraps to two lines and stays a
    // rounded box, with no letter in the corner.
    final thumb = Padding(
      padding: const EdgeInsetsDirectional.all(
        SprintExtras.segmentTrackPadding,
      ),
      child: DecoratedBox(
        key: SegmentedControl.thumbKey,
        decoration: BoxDecoration(
          color: colors.segmentOn,
          borderRadius: SprintRadius.lgBorder,
          boxShadow: colors.shadowSegment,
          border: MediaQuery.highContrastOf(context)
              ? Border.all(color: colors.controlBorder)
              : null,
        ),
        child: const SizedBox.expand(),
      ),
    );

    return Semantics(
      container: true,
      explicitChildNodes: true,
      role: SemanticsRole.tabBar,
      label: widget.semanticLabel,
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        includeSemantics: false,
        onKeyEvent: _onKey,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surfaceTrack,
            borderRadius: SprintRadius.lgBorder,
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: AnimatedAlign(
                  duration: ReducedMotion.skip(
                    context,
                    SprintMotion.durationBase,
                  ),
                  curve: SprintMotion.easeStandard,
                  alignment: AlignmentDirectional(
                    widget.selected * 2 / (count - 1) - 1,
                    0,
                  ),
                  child: FractionallySizedBox(
                    widthFactor: 1 / count,
                    heightFactor: 1,
                    child: thumb,
                  ),
                ),
              ),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < count; i++)
                      Expanded(
                        child: _Segment(
                          key: SegmentedControl.segmentKey(i),
                          label: widget.labels[i],
                          selected: i == widget.selected,
                          focusNode: _nodes[i],
                          onTap: () => _select(i),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.selected,
    required this.focusNode,
    required this.onTap,
    super.key,
  });

  final String label;
  final bool selected;
  final FocusNode focusNode;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AdaptivePressable(
      role: SemanticsRole.tab,
      label: label,
      selected: selected,
      focusNode: focusNode,
      onTap: onTap,
      expand: true,
      // A closed segment tints on hover and press (X1); the open one is
      // already where it goes.
      hoverColor: selected ? null : colors.navActive,
      pressedColor: colors.navActive,
      borderRadius: SprintRadius.lgBorder,
      builder: (context, state) {
        final touched =
            state == AdaptivePressState.hovered ||
            state == AdaptivePressState.pressed;
        return ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight:
                SprintSize.controlHeightSm +
                SprintExtras.segmentTrackPadding * 2,
          ),
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: SprintSpacing.space3,
              vertical: SprintSpacing.space1,
            ),
            child: Center(
              // A label too long for its share takes a second line and the
              // track grows with it, never an ellipsis (decision T1).
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: context.text.label.copyWith(
                  color: selected || touched ? colors.ink : colors.inkMuted,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
