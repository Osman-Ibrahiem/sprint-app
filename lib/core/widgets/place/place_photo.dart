import 'package:flutter/material.dart';
import 'package:sprint/core/tokens/context_extensions.dart';
import 'package:sprint/core/tokens/reduced_motion.dart';
import 'package:sprint/core/tokens/sprint_motion.g.dart';
import 'package:sprint/core/widgets/place/place_look.dart';

/// The place from above, filling its box. The photo is upright and turns on
/// its side in a box wider than it is tall. The place's dark colour shows
/// until it is ready. Decoration only: the text over it says what it is.
class PlacePhoto extends StatelessWidget {
  const PlacePhoto({required this.place, this.close = true, super.key});

  final PlaceLook place;

  /// Zooms in on small cards. A big one has room for the whole place.
  final bool close;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: ColoredBox(
      color: place.color(context.colors),
      child: LayoutBuilder(
        builder: (context, box) {
          final across = box.maxWidth > box.maxHeight;
          final (:at, :zoom) = place.crop(across: across);
          final photo = Image.asset(
            place.photo,
            fit: BoxFit.cover,
            // Turned a quarter left, the photo's top is the box's left side.
            alignment: across ? Alignment(-at.y, at.x) : at,
            frameBuilder: (context, child, frame, sync) => sync
                ? child
                : AnimatedOpacity(
                    opacity: frame == null ? 0 : 1,
                    duration: ReducedMotion.skip(
                      context,
                      SprintMotion.durationBase,
                    ),
                    child: child,
                  ),
            // The colour behind it stays.
            errorBuilder: (_, _, _) => const SizedBox.expand(),
          );
          return ClipRect(
            child: Transform.flip(
              // The quiet side of a wide photo is on the right, under Arabic
              // text. English starts on the left.
              flipX: across && Directionality.of(context) == TextDirection.ltr,
              child: Transform.scale(
                scale: close ? zoom : 1 + (zoom - 1) / 3,
                alignment: at,
                child: across ? RotatedBox(quarterTurns: 3, child: photo) : photo,
              ),
            ),
          );
        },
      ),
    ),
  );
}
