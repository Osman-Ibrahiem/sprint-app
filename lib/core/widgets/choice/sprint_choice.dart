import 'package:flutter/material.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:sprint/core/adaptive/adaptive_pressable.dart';
import 'package:sprint/core/l10n/sprint_icon.dart';
import 'package:sprint/core/tokens/context_extensions.dart';
import 'package:sprint/core/tokens/sprint_extras.dart';
import 'package:sprint/core/tokens/sprint_radius.g.dart';
import 'package:sprint/core/tokens/sprint_size.g.dart';
import 'package:sprint/core/tokens/sprint_stroke.g.dart';

/// The 22 mark of a radio (Figma `Radio`, decision X16): selected is a
/// `primary` ring 6 wide whose centre shows the ground through, unselected a
/// `control-border` ring 2 wide, disabled a `line` ring, error a `danger`
/// ring. The shape alone tells selected from not, so colour is never the only
/// cue. Drawn without a target: rows (the popover, the Type menu) are the
/// target themselves; use [SprintRadio] for a standalone control.
class SprintRadioMark extends StatelessWidget {
  const SprintRadioMark({
    required this.selected,
    this.enabled = true,
    this.error = false,
    super.key,
  });

  final bool selected;
  final bool enabled;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = !enabled
        ? colors.line
        : error
        ? colors.danger
        : selected
        ? colors.selected
        : colors.controlBorder;
    return Container(
      width: SprintExtras.choiceMarkSize,
      height: SprintExtras.choiceMarkSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: color,
          width: selected
              ? SprintExtras.popoverRadioSelectedRing
              : SprintExtras.popoverRadioRing,
        ),
      ),
    );
  }
}

/// The 22 mark of a checkbox: `radius-mark` square; selected is a `selected`
/// fill with a check (a shape cue), unselected a `control-border` edge,
/// disabled `line`, error `danger`.
class SprintCheckboxMark extends StatelessWidget {
  const SprintCheckboxMark({
    required this.selected,
    this.enabled = true,
    this.error = false,
    super.key,
  });

  final bool selected;
  final bool enabled;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final edge = !enabled
        ? colors.line
        : error
        ? colors.danger
        : selected
        ? colors.selected
        : colors.controlBorder;
    final fill = selected ? (enabled ? colors.selected : colors.line) : null;
    return Container(
      width: SprintExtras.choiceMarkSize,
      height: SprintExtras.choiceMarkSize,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: SprintRadius.markBorder,
        border: Border.all(
          color: edge,
          width: selected
              ? SprintStroke.hairline
              : SprintExtras.popoverRadioRing,
        ),
      ),
      child: selected
          ? SprintIcon(
              PhosphorIconsBold.check,
              size: SprintSize.iconSm,
              color: colors.onSelected,
            )
          : null,
    );
  }
}

/// A standalone radio: the 22 mark inside a 48 target, with the focus ring and
/// the interaction rule (X1). One node for screen readers: a radio button in a
/// mutually exclusive group with its label and checked state.
class SprintRadio extends StatelessWidget {
  const SprintRadio({
    required this.selected,
    required this.label,
    required this.onChanged,
    this.error = false,
    super.key,
  });

  final bool selected;

  /// What a screen reader says.
  final String label;

  /// Called when chosen; null disables it.
  final VoidCallback? onChanged;
  final bool error;

  static const markKey = ValueKey<String>('sprint-radio-mark');

  @override
  Widget build(BuildContext context) => _Choice(
    label: label,
    selected: selected,
    group: true,
    onTap: onChanged,
    mark: SprintRadioMark(
      key: markKey,
      selected: selected,
      enabled: onChanged != null,
      error: error,
    ),
  );
}

/// A standalone checkbox: the 22 mark inside a 48 target.
class SprintCheckbox extends StatelessWidget {
  const SprintCheckbox({
    required this.selected,
    required this.label,
    required this.onChanged,
    this.error = false,
    super.key,
  });

  final bool selected;
  final String label;

  /// Called with the new value; null disables it.
  final ValueChanged<bool>? onChanged;
  final bool error;

  static const markKey = ValueKey<String>('sprint-checkbox-mark');

  @override
  Widget build(BuildContext context) => _Choice(
    label: label,
    selected: selected,
    group: false,
    onTap: onChanged == null ? null : () => onChanged!(!selected),
    mark: SprintCheckboxMark(
      key: markKey,
      selected: selected,
      enabled: onChanged != null,
      error: error,
    ),
  );
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.label,
    required this.selected,
    required this.group,
    required this.onTap,
    required this.mark,
  });

  final String label;
  final bool selected;
  final bool group;
  final VoidCallback? onTap;
  final Widget mark;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      container: true,
      label: label,
      enabled: onTap != null,
      inMutuallyExclusiveGroup: group,
      checked: selected,
      onTap: onTap,
      child: ExcludeSemantics(
        child: AdaptivePressable(
          label: label,
          selected: selected,
          onTap: onTap,
          hoverColor: colors.surfaceSunken,
          pressedColor: colors.surfaceSunken,
          borderRadius: SprintRadius.fullBorder,
          builder: (context, _) => SizedBox.square(
            dimension: SprintSize.controlHeight,
            child: Center(child: mark),
          ),
        ),
      ),
    );
  }
}
