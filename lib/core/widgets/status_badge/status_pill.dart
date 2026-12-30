import 'package:flutter/material.dart';
import 'package:sprint/core/tokens/context_extensions.dart';
import 'package:sprint/core/tokens/reduced_motion.dart';
import 'package:sprint/core/tokens/sprint_extras.dart';
import 'package:sprint/core/tokens/sprint_motion.g.dart';
import 'package:sprint/core/tokens/sprint_radius.g.dart';
import 'package:sprint/core/tokens/sprint_spacing.g.dart';
import 'package:sprint/l10n/gen/app_localizations.dart';

/// The one look of a status: its word on a coloured capsule (StatusBadge
/// README). The word carries the meaning, so there is no icon beside it.
/// Never pressable; a change is announced.
class StatusPill extends StatelessWidget {
  const StatusPill({
    required this.word,
    required this.colors,
    this.wordKey,
    super.key,
  });

  final String word;

  /// (text, background).
  final (Color, Color) colors;
  final Key? wordKey;

  @override
  Widget build(BuildContext context) {
    final (foreground, background) = colors;
    return Semantics(
      liveRegion: true,
      label: AppLocalizations.of(context).statusSpoken(word),
      child: ExcludeSemantics(
        child: Container(
          constraints: const BoxConstraints(
            minHeight: SprintExtras.statusBadgeHeight,
          ),
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: SprintSpacing.space3,
          ),
          decoration: BoxDecoration(
            color: background,
            borderRadius: SprintRadius.fullBorder,
          ),
          child: AnimatedSwitcher(
            duration: ReducedMotion.fade(context, SprintMotion.durationBase),
            child: Row(
              key: ValueKey<String>(word),
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    word,
                    key: wordKey,
                    style: context.text.micro.copyWith(
                      color: foreground,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
