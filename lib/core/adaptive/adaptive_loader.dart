import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:sprint/core/adaptive/platform.dart';
import 'package:sprint/core/tokens/context_extensions.dart';
import 'package:sprint/core/tokens/reduced_motion.dart';
import 'package:sprint/core/tokens/sprint_extras.dart';
import 'package:sprint/core/tokens/sprint_size.g.dart';

/// Activity indicator on Apple in `ink-muted`, like the iOS default; circular
/// progress in `primary` elsewhere (decision 20 of refactor 000). For buttons and
/// short operations only; content loads with skeletons (FR-018). It stops
/// spinning under reduced motion.
class AdaptiveLoader extends StatelessWidget {
  const AdaptiveLoader({
    required this.semanticLabel,
    this.size = SprintSize.iconLg,
    this.color,
    this.strokeWidth,
    super.key,
  });

  final String semanticLabel;
  final double size;

  /// The colour of the content it stands in for, on a filled button for
  /// example. By default the loader takes the platform's usual colour.
  final Color? color;

  /// The ring's thickness, thinner on a small loader. The platform's own when
  /// null; Apple's indicator has no ring.
  final double? strokeWidth;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final apple = adaptiveStyleOf(context) == AdaptiveStyle.apple;
    final still = ReducedMotion.of(context);
    return Semantics(
      label: semanticLabel,
      liveRegion: true,
      child: ExcludeSemantics(
        child: SizedBox(
          width: size,
          height: size,
          child: apple
              ? (still
                    ? CupertinoActivityIndicator.partiallyRevealed(
                        radius: size / 2,
                        color: color ?? colors.inkMuted,
                        progress: SprintExtras.reducedMotionLoaderProgress,
                      )
                    : CupertinoActivityIndicator(
                        radius: size / 2,
                        color: color ?? colors.inkMuted,
                      ))
              : CircularProgressIndicator(
                  color: color ?? colors.primary,
                  strokeWidth: strokeWidth,
                  value: still
                      ? SprintExtras.reducedMotionLoaderProgress
                      : null,
                ),
        ),
      ),
    );
  }
}
