import 'package:flutter/material.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:sprint/core/adaptive/adaptive_pressable.dart';
import 'package:sprint/core/l10n/directional_icon.dart';
import 'package:sprint/core/l10n/sprint_icon.dart';
import 'package:sprint/core/tokens/context_extensions.dart';
import 'package:sprint/core/tokens/sprint_extras.dart';
import 'package:sprint/core/tokens/sprint_radius.g.dart';
import 'package:sprint/core/tokens/sprint_size.g.dart';
import 'package:sprint/core/tokens/sprint_spacing.g.dart';

/// One row of a `RowCard.settings` (ListRow README, FR-MYB-03): an icon in a
/// grey tile, a strong name, the current value if there is one, and an arrow:
/// to the side for a page, down for a menu. The fill of a pressed or selected
/// row is a capsule inside the card.
class SettingsRow extends StatelessWidget {
  const SettingsRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.value,
    this.opensMenu = false,
    this.mirrorIcon = false,
    this.danger = false,
    this.selected = false,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  /// The current value ("العربية"). Large text moves it under the name.
  final String? value;

  /// The arrow points down: a `SprintMenu` opens beside the row.
  final bool opensMenu;

  /// For an icon that shows a direction, like the one of signing out.
  final bool mirrorIcon;

  /// Red, for what cannot be undone (deleting the account). Signing out is not.
  final bool danger;

  /// Its page is open beside it, on wide windows.
  final bool selected;

  static const tileKey = ValueKey<String>('settings-row-tile');

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    final value = this.value;
    final ink = danger ? colors.danger : colors.ink;
    final arrow = danger ? colors.danger : colors.inkMuted;
    final stacked =
        MediaQuery.textScalerOf(context).scale(1) >
        SprintExtras.rowStackTextScale;
    final name = Text(label, style: text.bodyStrong.copyWith(color: ink));
    final valueText = value == null
        ? null
        : Text(
            value,
            textAlign: stacked ? TextAlign.start : TextAlign.end,
            style: text.caption.copyWith(color: colors.inkMuted),
          );

    return AdaptivePressable(
      label: value == null ? label : '$label، $value',
      selected: selected,
      onTap: onTap,
      expand: true,
      restingColor: selected ? colors.rowSelected : null,
      hoverColor: selected ? colors.rowSelected : colors.navActive,
      pressedColor: colors.navActive,
      borderRadius: SprintRadius.mdBorder,
      builder: (context, _) => ConstrainedBox(
        // With the gap between two rows, 60 from one to the next.
        constraints: const BoxConstraints(
          minHeight: SprintSize.rowHeight - SprintSpacing.space1,
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            SprintSpacing.space2,
            SprintSpacing.space2,
            SprintExtras.settingsRowEnd,
            SprintSpacing.space2,
          ),
          child: Row(
            children: [
              Container(
                key: tileKey,
                width: SprintSize.iconTile,
                height: SprintSize.iconTile,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: danger ? colors.dangerSoft : colors.surfaceSunken,
                  borderRadius: SprintRadius.xsBorder,
                ),
                child: mirrorIcon
                    ? DirectionalIcon(
                        icon,
                        size: SprintSize.iconMd,
                        color: ink,
                      )
                    : SprintIcon(icon, size: SprintSize.iconMd, color: ink),
              ),
              const SizedBox(width: SprintSpacing.space3),
              if (stacked || valueText == null)
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [name, ?valueText],
                  ),
                )
              else ...[
                Expanded(child: name),
                const SizedBox(width: SprintSpacing.space2),
                // Its own share, so the arrow stays on the row's end edge.
                Expanded(child: valueText),
              ],
              const SizedBox(width: SprintSpacing.space2),
              if (opensMenu)
                SprintIcon(
                  PhosphorIconsBold.caretDown,
                  size: SprintSize.iconSm,
                  color: arrow,
                )
              else
                DirectionalIcon(
                  PhosphorIconsBold.caretRight,
                  size: SprintSize.iconSm,
                  color: arrow,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
