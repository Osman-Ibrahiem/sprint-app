import 'package:flutter/material.dart';
import 'package:sprint/core/tokens/context_extensions.dart';
import 'package:sprint/core/tokens/sprint_radius.g.dart';
import 'package:sprint/core/tokens/sprint_spacing.g.dart';

/// The white card a form sits in. Fields are grey and have no border (TextField
/// README), so they need it behind them to show.
class FormCard extends StatelessWidget {
  const FormCard({required this.child, super.key});

  final Widget child;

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
        padding: const EdgeInsetsDirectional.all(SprintSpacing.space4),
        child: child,
      ),
    );
  }
}
