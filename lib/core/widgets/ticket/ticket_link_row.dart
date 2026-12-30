import 'package:flutter/material.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:sprint/core/adaptive/adaptive_pressable.dart';
import 'package:sprint/core/l10n/directional_icon.dart';
import 'package:sprint/core/l10n/sprint_icon.dart';
import 'package:sprint/core/tokens/context_extensions.dart';
import 'package:sprint/core/tokens/sprint_radius.g.dart';
import 'package:sprint/core/tokens/sprint_size.g.dart';
import 'package:sprint/core/tokens/sprint_spacing.g.dart';

/// A link that ends a ticket, "إيصال الدفع" for example: an icon, a word and
/// a chevron over the ticket's whole width.
class TicketLinkRow extends StatelessWidget {
  const TicketLinkRow({
    required this.icon,
    required this.label,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AdaptivePressable(
      label: label,
      onTap: onTap,
      expand: true,
      hoverColor: colors.surfaceSunken,
      pressedColor: colors.primarySoftPressed,
      borderRadius: SprintRadius.smBorder,
      builder: (context, _) => ConstrainedBox(
        constraints: const BoxConstraints(minHeight: SprintSize.controlHeight),
        child: Row(
          children: [
            SprintIcon(icon, size: SprintSize.iconMd, color: colors.ink),
            const SizedBox(width: SprintSpacing.space2),
            Expanded(child: Text(label, style: context.text.label)),
            DirectionalIcon(
              PhosphorIconsRegular.caretRight,
              size: SprintSize.iconMd,
              color: colors.inkMuted,
            ),
          ],
        ),
      ),
    );
  }
}
