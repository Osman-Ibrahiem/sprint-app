import 'package:flutter/material.dart';
import 'package:sprint/core/tokens/context_extensions.dart';
import 'package:sprint/core/tokens/sprint_radius.g.dart';
import 'package:sprint/core/tokens/sprint_spacing.g.dart';

/// The white card behind grey controls that have no border: the fields of a
/// form, the hours of a day. On the page itself they would not show.
class FormCard extends StatelessWidget {
  const FormCard({
    required this.child,
    this.padding = SprintSpacing.space4,
    super.key,
  });

  final Widget child;
  final double padding;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: SprintRadius.lgBorder,
        boxShadow: colors.shadowCard,
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.all(padding),
        child: child,
      ),
    );
  }
}
