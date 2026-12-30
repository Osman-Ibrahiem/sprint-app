import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:sprint/core/tokens/sprint_opacity.g.dart';
import 'package:sprint/core/adaptive/adaptive_traits.dart';
import 'package:sprint/core/a11y/sprint_focus_ring.dart';
import 'package:sprint/core/tokens/sprint_colors.g.dart';
import 'package:sprint/core/tokens/sprint_radius.g.dart';
import 'package:sprint/core/tokens/sprint_size.g.dart';

/// Which of the three interaction states wins. Pressed beats hovered beats
/// focused (contracts/adaptive-additions.md).
enum AdaptivePressState { resting, pressed, hovered, focused }

/// One pressable wrapper for every widget. A press darkens the fill to its
/// pressed colour (design system v2); a control with no pressed colour, a link
/// or a bare icon, fades instead. Android adds its own ripple, and desktop and
/// web also change on hover. The focus ring is shared with the
/// Foundation's keyboard behaviour.
class AdaptivePressable extends StatefulWidget {
  const AdaptivePressable({
    required this.label,
    required this.builder,
    required this.onTap,
    this.selected = false,
    this.restingColor,
    this.pressedColor,
    this.hoverColor,
    this.borderRadius = SprintRadius.smBorder,
    this.shadow,
    this.liveRegion = false,
    this.focusNode,
    this.expand = false,
    this.role = SemanticsRole.none,
    super.key,
  });

  /// Fills the width it is given (a full-width action) instead of wrapping its
  /// content.
  final bool expand;

  /// Spoken label. Disabled semantics are derived from [onTap].
  final String label;
  final VoidCallback? onTap;
  final bool selected;
  final Widget Function(BuildContext context, AdaptivePressState state) builder;
  final Color? restingColor;
  final Color? pressedColor;
  final Color? hoverColor;
  final BorderRadius borderRadius;

  /// The card shadow, painted behind the fill. A shadow drawn by the content
  /// instead would cover the fill, because a shadow paints under its whole box.
  final List<BoxShadow>? shadow;

  /// Announces a state change to a screen reader (slot chips, badges).
  final bool liveRegion;

  /// The caller's node, used by the day strip to move focus with arrow keys.
  final FocusNode? focusNode;

  /// What a screen reader calls it when it is more than a button (a tab).
  final SemanticsRole role;

  static const fadeKey = ValueKey<String>('adaptive-fade');
  static const rippleKey = ValueKey<String>('adaptive-ripple');
  static const surfaceKey = ValueKey<String>('adaptive-surface');

  @override
  State<AdaptivePressable> createState() => _AdaptivePressableState();
}

class _AdaptivePressableState extends State<AdaptivePressable> {
  bool _pressed = false;
  bool _hovered = false;
  bool _focusVisible = false;

  AdaptivePressState get _state {
    if (_pressed) return AdaptivePressState.pressed;
    if (_hovered) return AdaptivePressState.hovered;
    if (_focusVisible) return AdaptivePressState.focused;
    return AdaptivePressState.resting;
  }

  final GlobalKey<_InkLayerState> _inkKey = GlobalKey<_InkLayerState>();

  void _startSplash(Offset global) => _inkKey.currentState?.start(
    global,
    widget.pressedColor,
    widget.borderRadius,
  );

  void _endSplash({required bool confirm}) =>
      _inkKey.currentState?.end(confirm: confirm);

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final traits = AdaptiveTraits.of(context);
    final state = _state;
    final enabled = widget.onTap != null;

    Widget buildSurface(BuildContext context) {
      final feedback = traits.pressFeedback;
      final hovered =
          state == AdaptivePressState.hovered &&
          feedback == PressFeedback.hover;
      final pressed = state == AdaptivePressState.pressed;

      var background = hovered
          ? (widget.hoverColor ?? widget.restingColor)
          : widget.restingColor;
      if (pressed && feedback != PressFeedback.ripple) {
        background = widget.pressedColor ?? background;
      }

      Widget child = widget.builder(context, state);
      if (feedback == PressFeedback.ripple) {
        // Android: a real ink ripple from the touch point, clipped to the
        // element's corners and tinted from `primary-pressed` (X8). The ink
        // layer sits above the content, so an opaque fill cannot hide it.
        child = Stack(
          fit: StackFit.passthrough,
          children: [
            child,
            Positioned.fill(
              child: IgnorePointer(
                child: ClipRRect(
                  borderRadius: widget.borderRadius,
                  child: Material(
                    key: AdaptivePressable.rippleKey,
                    type: MaterialType.transparency,
                    child: _InkLayer(key: _inkKey),
                  ),
                ),
              ),
            ),
          ],
        );
      }

      Widget surface = DecoratedBox(
        key: AdaptivePressable.surfaceKey,
        decoration: BoxDecoration(
          color: background,
          borderRadius: widget.borderRadius,
          boxShadow: widget.shadow,
        ),
        child: child,
      );

      if (pressed &&
          widget.pressedColor == null &&
          feedback != PressFeedback.ripple) {
        surface = Opacity(
          key: AdaptivePressable.fadeKey,
          opacity: SprintOpacity.pressed,
          child: surface,
        );
      }

      return surface;
    }

    return Semantics(
      container: true,
      role: widget.role,
      button: true,
      enabled: enabled,
      selected: widget.selected,
      label: widget.label,
      liveRegion: widget.liveRegion,
      onTap: widget.onTap,
      child: ExcludeSemantics(
        child: FocusableActionDetector(
          enabled: enabled,
          focusNode: widget.focusNode,
          mouseCursor: enabled
              ? SystemMouseCursors.click
              : SystemMouseCursors.basic,
          onShowHoverHighlight: (v) => setState(() => _hovered = v),
          onShowFocusHighlight: (v) => setState(() => _focusVisible = v),
          actions: <Type, Action<Intent>>{
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (_) {
                widget.onTap?.call();
                return null;
              },
            ),
          },
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onTap,
            onTapDown: enabled
                ? (d) {
                    _setPressed(true);
                    if (traits.pressFeedback == PressFeedback.ripple) {
                      _startSplash(d.globalPosition);
                    }
                  }
                : null,
            onTapUp: enabled
                ? (_) {
                    _setPressed(false);
                    _endSplash(confirm: true);
                  }
                : null,
            onTapCancel: enabled
                ? () {
                    _setPressed(false);
                    _endSplash(confirm: false);
                  }
                : null,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minWidth: SprintSize.controlHeight,
                minHeight: SprintSize.controlHeight,
              ),
              // Wrap its content, so loose width does not stretch the control
              // over a whole row; tight width (a SizedBox, an Expanded) still
              // fills as before, and the 48 minimum above still centres it.
              child: widget.expand
                  ? SprintFocusRing(
                      expand: true,
                      visible: _focusVisible,
                      borderRadius: widget.borderRadius,
                      child: Builder(builder: buildSurface),
                    )
                  : Center(
                      widthFactor: 1,
                      heightFactor: 1,
                      child: SprintFocusRing(
                        visible: _focusVisible,
                        borderRadius: widget.borderRadius,
                        child: Builder(builder: buildSurface),
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The ink layer of an Android press: it lives under its [Material], so it
/// cancels a running splash before the Material goes away.
class _InkLayer extends StatefulWidget {
  const _InkLayer({super.key});

  @override
  State<_InkLayer> createState() => _InkLayerState();
}

class _InkLayerState extends State<_InkLayer> {
  InteractiveInkFeature? _splash;

  void start(Offset global, Color? pressed, BorderRadius radius) {
    final box = context.findRenderObject();
    final controller = Material.maybeOf(context);
    if (box is! RenderBox || !box.attached || controller == null) return;
    _splash?.cancel();
    final colors = Theme.of(context).extension<SprintColors>()!;
    _splash = InkRipple.splashFactory.create(
      controller: controller,
      referenceBox: box,
      position: box.globalToLocal(global),
      color: (pressed ?? colors.primaryPressed).withValues(
        alpha: SprintOpacity.ripple,
      ),
      textDirection: Directionality.of(context),
      containedInkWell: true,
      borderRadius: radius,
      onRemoved: () => _splash = null,
    );
  }

  void end({required bool confirm}) {
    if (confirm) {
      _splash?.confirm();
    } else {
      _splash?.cancel();
    }
  }

  @override
  void dispose() {
    _splash?.dispose();
    _splash = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}
