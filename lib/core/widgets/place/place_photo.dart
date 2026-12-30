import 'package:flutter/material.dart';
import 'package:sprint/core/tokens/context_extensions.dart';
import 'package:sprint/core/tokens/reduced_motion.dart';
import 'package:sprint/core/tokens/sprint_motion.g.dart';
import 'package:sprint/core/widgets/place/place_look.dart';

/// The place from above, filling its box. The photo itself is upright; it lies
/// on its side everywhere but in a tall box. The place's dark colour shows
/// until it is ready. Decoration only: the text over it says what it is.
class PlacePhoto extends StatelessWidget {
  const PlacePhoto({
    required this.place,
    this.across = true,
    this.close = true,
    super.key,
  });

  final PlaceLook place;

  /// On its side. False only for a box meant to be tall.
  final bool across;

  /// Zooms in on small cards. A big one has room for the whole place.
  final bool close;

  @override
  Widget build(BuildContext context) {
    final (:at, :zoom) = place.crop(across: across);
    return _Photo(
      place: place,
      across: across,
      at: at,
      zoom: close ? zoom : 1 + (zoom - 1) / 3,
      // The quiet side of a wide photo is on the right, under Arabic text.
      // English starts on the left.
      flipX: across && Directionality.of(context) == TextDirection.ltr,
    );
  }
}

/// The place filling a whole page or a panel behind a ticket, upright in a
/// tall box and on its side in a wide one. The title's side stays quiet in
/// both languages.
class PlaceBackdrop extends StatelessWidget {
  const PlaceBackdrop({required this.place, super.key});

  final PlaceLook place;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final across = box.maxWidth > box.maxHeight;
      final (:at, :zoom, :flip) = place.backdrop(across: across);
      return _Photo(
        place: place,
        across: across,
        // Named on the page as it is seen, so turned over with the photo.
        at: flip ? Alignment(at.x, -at.y) : at,
        zoom: zoom,
        flipX: Directionality.of(context) == TextDirection.ltr,
        flipY: flip,
      );
    },
  );
}

class _Photo extends StatelessWidget {
  const _Photo({
    required this.place,
    required this.across,
    required this.at,
    required this.zoom,
    required this.flipX,
    this.flipY = false,
  });

  final PlaceLook place;
  final bool across;
  final Alignment at;
  final double zoom;
  final bool flipX;
  final bool flipY;

  @override
  Widget build(BuildContext context) {
    final photo = Image.asset(
      place.photo,
      fit: BoxFit.cover,
      // Turned a quarter left, the photo's top is the box's left side.
      alignment: across ? Alignment(-at.y, at.x) : at,
      frameBuilder: (context, child, frame, sync) => sync
          ? child
          : AnimatedOpacity(
              opacity: frame == null ? 0 : 1,
              duration: ReducedMotion.skip(context, SprintMotion.durationBase),
              child: child,
            ),
      // The colour behind it stays.
      errorBuilder: (_, _, _) => const SizedBox.expand(),
    );
    return ExcludeSemantics(
      child: ColoredBox(
        color: place.color(context.colors),
        child: ClipRect(
          child: Transform.flip(
            flipX: flipX,
            flipY: flipY,
            child: Transform.scale(
              scale: zoom,
              alignment: at,
              child: SizedBox.expand(
                child: across ? RotatedBox(quarterTurns: 3, child: photo) : photo,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
