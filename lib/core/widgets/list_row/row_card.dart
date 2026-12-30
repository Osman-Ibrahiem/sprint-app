import 'package:flutter/material.dart';
import 'package:sprint/core/tokens/context_extensions.dart';
import 'package:sprint/core/tokens/sprint_extras.dart';
import 'package:sprint/core/tokens/sprint_radius.g.dart';
import 'package:sprint/core/tokens/sprint_spacing.g.dart';
import 'package:sprint/core/tokens/sprint_stroke.g.dart';

/// The one white card that holds rows (ListRow README). [RowCard.settings]
/// holds `SettingsRow`s, each a capsule of its own with no line between them;
/// [RowCard.list] holds `ListRow`s that fill the card's width with a line
/// under each but the last.
class RowCard extends StatelessWidget {
  const RowCard.settings({required this.children, super.key})
    : _divided = false;

  const RowCard.list({required this.children, super.key}) : _divided = true;

  final List<Widget> children;
  final bool _divided;

  /// The corners that the row at [context] shares with its card, so its fill
  /// follows the card's edge without a clip that would cut the focus ring.
  static BorderRadius cornersOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_RowCorners>()?.corners ??
      BorderRadius.zero;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final last = children.length - 1;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: SprintRadius.lgBorder,
        boxShadow: colors.shadowCard,
      ),
      child: _divided
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < children.length; i++) ...[
                  _RowCorners(
                    corners: BorderRadius.vertical(
                      top: i == 0 ? SprintRadius.lgRadius : Radius.zero,
                      bottom: i == last ? SprintRadius.lgRadius : Radius.zero,
                    ),
                    child: children[i],
                  ),
                  if (i < last)
                    Divider(
                      height: SprintStroke.hairline,
                      thickness: SprintStroke.hairline,
                      indent: SprintSpacing.space4,
                      endIndent: SprintSpacing.space4,
                      color: colors.line,
                    ),
                ],
              ],
            )
          : Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: SprintExtras.settingsRowInset,
                vertical: SprintSpacing.space2,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: SprintSpacing.space1,
                children: children,
              ),
            ),
    );
  }
}

class _RowCorners extends InheritedWidget {
  const _RowCorners({required this.corners, required super.child});

  final BorderRadius corners;

  @override
  bool updateShouldNotify(_RowCorners old) => old.corners != corners;
}
