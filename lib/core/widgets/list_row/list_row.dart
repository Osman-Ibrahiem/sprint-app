import 'package:flutter/material.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:sprint/core/adaptive/adaptive_pressable.dart';
import 'package:sprint/core/l10n/directional_icon.dart';
import 'package:sprint/core/tokens/context_extensions.dart';
import 'package:sprint/core/tokens/sprint_extras.dart';
import 'package:sprint/core/tokens/sprint_size.g.dart';
import 'package:sprint/core/tokens/sprint_spacing.g.dart';
import 'package:sprint/core/widgets/list_row/row_card.dart';

/// One person or thing in a `RowCard.list` (ListRow README): the name, a quiet
/// line under it, a short word at the end (a time, a state) and an arrow. On
/// wide windows the row whose details are open beside it is [selected].
class ListRow extends StatelessWidget {
  const ListRow({
    required this.title,
    required this.onTap,
    this.subtitle,
    this.note,
    this.selected = false,
    this.semanticLabel,
    super.key,
  });

  final String title;
  final String? subtitle;

  /// The word at the end. Large text moves it under the subtitle.
  final String? note;
  final bool selected;
  final VoidCallback onTap;

  /// What a screen reader says; the texts in order by default.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    final subtitle = this.subtitle;
    final note = this.note;
    final stacked =
        MediaQuery.textScalerOf(context).scale(1) >
        SprintExtras.rowStackTextScale;
    final noteText = note == null
        ? null
        : Text(note, style: text.caption.copyWith(color: colors.inkMuted));

    return AdaptivePressable(
      label: semanticLabel ?? [title, ?subtitle, ?note].join('، '),
      selected: selected,
      expand: true,
      onTap: onTap,
      restingColor: selected ? colors.rowSelected : null,
      hoverColor: selected ? colors.rowSelected : colors.surfaceSunken,
      pressedColor: colors.rowSelected,
      borderRadius: RowCard.cornersOf(context),
      builder: (context, _) => ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: SprintExtras.listRowHeight,
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: SprintSpacing.space4,
            vertical: SprintSpacing.space3,
          ),
          child: Row(
            spacing: SprintSpacing.space3,
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: text.bodyStrong.copyWith(color: colors.ink),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle,
                        style: text.caption.copyWith(color: colors.inkMuted),
                      ),
                    if (stacked) ?noteText,
                  ],
                ),
              ),
              if (!stacked) ?noteText,
              DirectionalIcon(
                PhosphorIconsBold.caretRight,
                size: SprintSize.iconSm,
                color: colors.inkMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
