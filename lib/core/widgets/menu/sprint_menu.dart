import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:sprint/core/adaptive/adaptive_haptics.dart';
import 'package:sprint/core/adaptive/adaptive_pressable.dart';
import 'package:sprint/core/l10n/sprint_icon.dart';
import 'package:sprint/core/tokens/context_extensions.dart';
import 'package:sprint/core/tokens/reduced_motion.dart';
import 'package:sprint/core/tokens/sprint_extras.dart';
import 'package:sprint/core/tokens/sprint_motion.g.dart';
import 'package:sprint/core/tokens/sprint_radius.g.dart';
import 'package:sprint/core/tokens/sprint_size.g.dart';
import 'package:sprint/core/tokens/sprint_spacing.g.dart';
import 'package:sprint/l10n/gen/app_localizations.dart';

/// One row of a [SprintMenu].
@immutable
class SprintMenuOption<T> {
  const SprintMenuOption({
    required this.value,
    required this.label,
    this.note,
    this.selected = false,
    this.enabled = true,
  });

  final T value;
  final String label;

  /// A short word at the end of the row ("3 أماكن", "مكتملة").
  final String? note;
  final bool selected;

  /// False for one that cannot be chosen now; it goes under the others.
  final bool enabled;
}

/// Which edge of the trigger the menu lines up with.
enum SprintMenuEdge { start, end }

/// The menu that opens next to its trigger, on every window size (Menu
/// README): a check beside the chosen row, a note at the row's end, and a
/// scroll after six rows with part of the seventh showing. As wide as its
/// longest row between 180 and 270; a longer label wraps, never an ellipsis.
class SprintMenu<T> extends StatefulWidget {
  const SprintMenu({
    required this.label,
    required this.options,
    required this.onSelected,
    super.key,
  });

  /// What is being chosen, for a screen reader ("اللغة").
  final String label;
  final List<SprintMenuOption<T>> options;
  final ValueChanged<T> onSelected;

  static const panelKey = ValueKey<String>('sprint-menu');

  /// Rows are counted as they are shown, the ones that cannot be chosen last.
  static ValueKey<String> rowKey(int i) => ValueKey<String>('menu-row-$i');
  static ValueKey<String> checkKey(int i) => ValueKey<String>('menu-check-$i');

  @override
  State<SprintMenu<T>> createState() => _SprintMenuState<T>();
}

class _SprintMenuState<T> extends State<SprintMenu<T>> {
  late final List<SprintMenuOption<T>> _rows = [
    ...widget.options.where((o) => o.enabled),
    ...widget.options.where((o) => !o.enabled),
  ];
  late final List<FocusNode> _nodes = [
    for (var i = 0; i < _rows.length; i++) FocusNode(debugLabel: 'menu-$i'),
  ];
  final GlobalKey _selectedKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    // A long menu opens on the row that is chosen.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final row = _selectedKey.currentContext;
      if (row != null) {
        Scrollable.ensureVisible(
          row,
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        );
      }
    });
  }

  @override
  void dispose() {
    for (final node in _nodes) {
      node.dispose();
    }
    super.dispose();
  }

  KeyEventResult _onKey(FocusNode _, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final step = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowDown => 1,
      LogicalKeyboardKey.arrowUp => -1,
      _ => 0,
    };
    final open = _rows.where((o) => o.enabled).length;
    if (step == 0 || open == 0) return KeyEventResult.ignored;
    final focused = _nodes.indexWhere((node) => node.hasFocus);
    if (focused < 0) {
      // The first arrow lands on the chosen row, or on the first one.
      final chosen = _rows.indexWhere((o) => o.selected && o.enabled);
      _nodes[math.max(chosen, 0)].requestFocus();
    } else {
      _nodes[(focused + step) % open].requestFocus();
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final scaler = MediaQuery.textScalerOf(context);
    // A Material ancestor gives the labels a proper text context wherever the
    // menu is shown (showSprintMenu's page has none, and the token styles
    // would merge with Flutter's yellow-underlined fallback).
    return Material(
      type: MaterialType.transparency,
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        role: SemanticsRole.menu,
        label: widget.label,
        child: Focus(
          autofocus: true,
          includeSemantics: false,
          skipTraversal: true,
          onKeyEvent: _onKey,
          child: ConstrainedBox(
            // The bounds grow with the text, so large text is not squeezed.
            constraints: BoxConstraints(
              minWidth: SprintExtras.menuMinWidth,
              maxWidth: scaler.scale(SprintExtras.menuMaxWidth),
              maxHeight: scaler.scale(SprintExtras.menuMaxHeight),
            ),
            child: DecoratedBox(
              key: SprintMenu.panelKey,
              decoration: BoxDecoration(
                color: colors.surfaceRaised,
                borderRadius: SprintRadius.mdBorder,
                boxShadow: colors.shadowPopover,
              ),
              child: DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: BoxDecoration(
                  borderRadius: SprintRadius.mdBorder,
                  border: Border.all(
                    color: MediaQuery.highContrastOf(context)
                        ? colors.controlBorder
                        : colors.line,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: SprintRadius.mdBorder,
                  child: SingleChildScrollView(
                    padding: const EdgeInsetsDirectional.all(
                      SprintExtras.menuPadding,
                    ),
                    child: IntrinsicWidth(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (var i = 0; i < _rows.length; i++)
                            KeyedSubtree(
                              key: _rows[i].selected
                                  ? _selectedKey
                                  : ValueKey<int>(i),
                              child: _Row<T>(
                                key: SprintMenu.rowKey(i),
                                index: i,
                                option: _rows[i],
                                focusNode: _nodes[i],
                                onSelected: widget.onSelected,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Row<T> extends StatelessWidget {
  const _Row({
    required this.index,
    required this.option,
    required this.focusNode,
    required this.onSelected,
    super.key,
  });

  final int index;
  final SprintMenuOption<T> option;
  final FocusNode focusNode;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final note = option.note;
    // One node per row: its label and note, and whether it is the chosen one.
    return MergeSemantics(
      child: Semantics(
        role: SemanticsRole.menuItemRadio,
        inMutuallyExclusiveGroup: true,
        checked: option.selected,
        child: AdaptivePressable(
          label: note == null ? option.label : '${option.label}، $note',
          selected: option.selected,
          focusNode: focusNode,
          expand: true,
          borderRadius: SprintRadius.smBorder,
          hoverColor: colors.navActive,
          pressedColor: colors.navActive,
          onTap: option.enabled
              ? () {
                  AdaptiveHaptics.selection(context);
                  onSelected(option.value);
                }
              : null,
          builder: (context, state) {
            final touched =
                state == AdaptivePressState.hovered ||
                state == AdaptivePressState.pressed;
            final quiet = touched ? colors.ink : colors.inkMuted;
            return ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: SprintSize.controlHeight,
              ),
              child: Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: SprintSpacing.space2,
                  vertical: SprintSpacing.space2,
                ),
                child: Row(
                  spacing: SprintSpacing.space2,
                  children: [
                    // The place of the check stays, so the names line up.
                    SizedBox.square(
                      dimension: SprintSize.iconMd,
                      child: option.selected
                          ? SprintIcon(
                              PhosphorIconsBold.check,
                              key: SprintMenu.checkKey(index),
                              size: SprintSize.iconMd,
                              color: colors.ink,
                            )
                          : null,
                    ),
                    Expanded(
                      child: Text(
                        option.label,
                        style: context.text.label.copyWith(
                          color: option.enabled ? colors.ink : colors.inkMuted,
                        ),
                      ),
                    ),
                    if (note != null)
                      Text(
                        note,
                        style: context.text.caption.copyWith(color: quiet),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Opens a [SprintMenu] next to the widget of [anchorContext] and returns the
/// chosen value, or null when closed. It opens under the trigger, or above it
/// where there is more room, lined up with the trigger's [edge] and [inset]
/// from it. Escape, Back and a tap outside close it, and focus returns to the
/// trigger.
Future<T?> showSprintMenu<T>({
  required BuildContext anchorContext,
  required String label,
  required List<SprintMenuOption<T>> options,
  SprintMenuEdge edge = SprintMenuEdge.start,
  double inset = 0,
}) {
  // The menu is a page of the root navigator, over the bars, so the trigger
  // is measured there and not in the tab's own navigator under the top bar.
  final navigator = Navigator.of(anchorContext, rootNavigator: true);
  final box = anchorContext.findRenderObject()! as RenderBox;
  final topLeft = box.localToGlobal(
    Offset.zero,
    ancestor: navigator.context.findRenderObject(),
  );
  final rtl = Directionality.of(anchorContext) == TextDirection.rtl;
  final focus = FocusScope.of(anchorContext);

  return showGeneralDialog<T>(
    context: anchorContext,
    barrierDismissible: true,
    barrierLabel: AppLocalizations.of(anchorContext).popoverClose,
    barrierColor: Colors.transparent,
    transitionDuration: ReducedMotion.skip(
      anchorContext,
      SprintMotion.durationFast,
    ),
    transitionBuilder: (_, animation, _, child) => FadeTransition(
      opacity: animation.drive(CurveTween(curve: SprintMotion.easeStandard)),
      child: child,
    ),
    pageBuilder: (ctx, _, _) => CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            Navigator.of(ctx).pop(),
      },
      child: CustomSingleChildLayout(
        delegate: _AnchorLayout(
          anchor: topLeft & box.size,
          alignRight: rtl == (edge == SprintMenuEdge.start),
          inset: inset,
          safe: MediaQuery.viewPaddingOf(ctx),
        ),
        child: SprintMenu<T>(
          label: label,
          options: options,
          onSelected: (v) => Navigator.of(ctx).pop(v),
        ),
      ),
    ),
  ).whenComplete(focus.requestFocus);
}

/// Places the menu under its trigger, or above it where the window has more
/// room there, `space-2` inside the window on every side.
class _AnchorLayout extends SingleChildLayoutDelegate {
  const _AnchorLayout({
    required this.anchor,
    required this.alignRight,
    required this.inset,
    required this.safe,
  });

  final Rect anchor;
  final bool alignRight;
  final double inset;
  final EdgeInsets safe;

  static const _margin = SprintSpacing.space2;
  static const _gap = SprintSpacing.space1;

  double _below(Size size) =>
      size.height - safe.bottom - _margin - anchor.bottom - _gap;
  double get _above => anchor.top - _gap - safe.top - _margin;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final size = constraints.biggest;
    return BoxConstraints(
      maxWidth: math.max(0, size.width - _margin * 2),
      maxHeight: math.max(
        SprintSize.controlHeight,
        math.max(_below(size), _above),
      ),
    );
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final wanted = alignRight
        ? anchor.right - inset - childSize.width
        : anchor.left + inset;
    final maxLeft = size.width - childSize.width - _margin;
    final left = maxLeft < _margin
        ? _margin
        : wanted.clamp(_margin, maxLeft);
    final under = childSize.height <= _below(size) || _below(size) >= _above;
    return Offset(
      left,
      under
          ? anchor.bottom + _gap
          : anchor.top - _gap - childSize.height,
    );
  }

  @override
  bool shouldRelayout(_AnchorLayout old) =>
      old.anchor != anchor ||
      old.alignRight != alignRight ||
      old.inset != inset ||
      old.safe != safe;
}
