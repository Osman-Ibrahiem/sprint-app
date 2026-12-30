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

  /// The same behind a whole page (PhotoHeader README): the quiet part is where
  /// the title stands. [flip] turns a wide photo over, top to bottom, so the
  /// swimmer is over the ticket and not under it.
  ({Alignment at, double zoom, bool flip}) backdrop({required bool across}) =>
      switch (this) {
        PlaceLook.pool =>
          across
              ? (at: const Alignment(-1, -0.55), zoom: 1.45, flip: true)
              // The swimmer whole, and clear of the title on a phone.
              : (at: const Alignment(0.6, -1), zoom: 1.2, flip: false),
        PlaceLook.tennis =>
          across
              ? (at: const Alignment(-0.2, -0.3), zoom: 1.2, flip: false)
              : (at: const Alignment(-0.5, -0.55), zoom: 1.45, flip: false),
        PlaceLook.gym =>
          across
              ? (at: const Alignment(-0.3, -1), zoom: 1.5, flip: false)
              : (at: const Alignment(0.25, -0.75), zoom: 1.7, flip: false),
        PlaceLook.hall =>
          across
              ? (at: const Alignment(-0.5, 0.4), zoom: 1.5, flip: false)
              : (at: const Alignment(0.4, -0.6), zoom: 1.5, flip: false),
        PlaceLook.pitch =>
          across
              ? (at: const Alignment(0, 0.1), zoom: 1.12, flip: false)
              : (at: const Alignment(0, -0.2), zoom: 1.12, flip: false),
      };

  /// The colour of a title on the photo: dark on the light water only.
  Color onPhoto(SprintColors colors) =>
      this == PlaceLook.pool ? colors.onPhotoDark : colors.onPhotoLight;

  /// The shade behind that title, the least that keeps 4.5:1 on every window
  /// (`photo_page_test.dart` measures it).
  Color titleShade(SprintColors colors) => switch (this) {
    PlaceLook.pool => colors.photoMist.withValues(alpha: 0.4),
    PlaceLook.tennis => color(colors).withValues(alpha: 0.3),
    PlaceLook.gym => color(colors).withValues(alpha: 0.3),
    PlaceLook.hall => color(colors).withValues(alpha: 0.55),
    PlaceLook.pitch => color(colors).withValues(alpha: 0.55),
  };

  /// White text keeps 4.5:1 on every pixel of it.
  String get material => 'assets/materials/$name.jpg';
}
