import 'package:flutter/material.dart';
import 'package:sprint/core/tokens/context_extensions.dart';
import 'package:sprint/core/tokens/reduced_motion.dart';
import 'package:sprint/core/tokens/sprint_extras.dart';
import 'package:sprint/core/widgets/place/place_look.dart';

/// The place's own material as a background. It drifts very slowly once, then
/// rests, so an open screen does not keep the phone drawing. Still under
/// reduced motion. Its colour shows until the picture is ready.
class PlaceMaterial extends StatelessWidget {
  const PlaceMaterial({required this.place, this.shade = 0, super.key});

  final PlaceLook place;

  /// How much of the place's dark colour covers it, for hover and press.
  final double shade;

  @override
  Widget build(BuildContext context) {
    final color = place.color(context.colors);
    final still = ReducedMotion.of(context);
    Widget at(double t) => Image(
      image: ExactAssetImage(
        place.material,
        scale: SprintExtras.materialPixelScale,
      ),
      fit: BoxFit.none,
      repeat: ImageRepeat.repeat,
      alignment: Alignment.lerp(Alignment.center, Alignment.bottomCenter, t)!,
      excludeFromSemantics: true,
    );
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: ColoredBox(
          color: color,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (still)
                at(0)
              else
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 1, end: 0),
                  duration: SprintExtras.materialDrift,
                  curve: Curves.easeInOut,
                  builder: (context, left, _) => at(1 - left),
                ),
              ColoredBox(color: color.withValues(alpha: shade)),
            ],
          ),
        ),
      ),
    );
  }
}
