import 'package:flutter/material.dart';
import 'package:sprint/core/tokens/context_extensions.dart';
import 'package:sprint/core/tokens/sprint_colors.g.dart';
import 'package:sprint/core/widgets/status_badge/sprint_status.dart';
import 'package:sprint/core/widgets/status_badge/status_pill.dart';
import 'package:sprint/features/verification/domain/verification_state.dart';
import 'package:sprint/features/verification/presentation/verification_texts.dart';
import 'package:sprint/l10n/gen/app_localizations.dart';

/// The verification status as a word in the badge's look (FR-029): never
/// colour alone. The five states reuse the design system's colour pairs.
class VerificationStatusBadge extends StatelessWidget {
  const VerificationStatusBadge({required this.state, super.key});

  final VerificationState state;

  static (Color, Color) _colors(VerificationState s, SprintColors c) =>
      switch (s) {
        VerificationState.none => (c.inkMuted, c.surfaceSunken),
        VerificationState.underReview => SprintStatus.underReview.colors(c),
        VerificationState.approved => SprintStatus.verified.colors(c),
        VerificationState.rejected => SprintStatus.rejected.colors(c),
        VerificationState.expired => SprintStatus.expired.colors(c),
      };

  @override
  Widget build(BuildContext context) => StatusPill(
    word: verificationStateWord(AppLocalizations.of(context), state),
    colors: _colors(state, context.colors),
  );
}
