import 'package:flutter/painting.dart';
import 'package:sprint/core/tokens/sprint_colors.g.dart';

/// What a kind of place looks like: its dark colour and its material, a small
/// crop of its photo (water, clay, steel, wood, grass). The colour is the
/// photo's own, dark enough for white text (design system v2, README § اللون).
enum PlaceLook {
  pool,
  tennis,
  gym,
  hall,
  pitch;

  Color color(SprintColors colors) => switch (this) {
    PlaceLook.pool => colors.placePool,
    PlaceLook.tennis => colors.placeTennis,
    PlaceLook.gym => colors.placeGym,
    PlaceLook.hall => colors.placeHall,
    PlaceLook.pitch => colors.placePitch,
  };

  /// Its photo from above, upright. Stand-ins until the university's own come
  /// (`docs/design-system-v2/photos/README.md`).
  String get photo => 'assets/places/$name.jpg';

  /// Where to look in the photo and how close, upright or turned on its side
  /// for a box wider than it is tall. The quiet part stays under the text.
  ({Alignment at, double zoom}) crop({required bool across}) => switch (this) {
    PlaceLook.pool =>
      across
          ? (at: const Alignment(-1, 0.5), zoom: 1.45)
          : (at: const Alignment(-0.4, -1), zoom: 1.4),
    PlaceLook.tennis =>
      across
          ? (at: const Alignment(-0.3, 0), zoom: 1.35)
          : (at: Alignment.center, zoom: 1.35),
    PlaceLook.gym =>
      across
          ? (at: const Alignment(-0.12, -0.24), zoom: 2)
          : (at: const Alignment(0.24, -0.12), zoom: 2),
    PlaceLook.hall => (at: Alignment.center, zoom: 1.5),
    PlaceLook.pitch => (at: Alignment.center, zoom: 1.85),
  };

  /// White text keeps 4.5:1 on every pixel of it.
  String get material => 'assets/materials/$name.jpg';
}
