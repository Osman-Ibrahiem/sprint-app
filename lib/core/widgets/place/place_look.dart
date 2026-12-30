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

  /// White text keeps 4.5:1 on every pixel of it.
  String get material => 'assets/materials/$name.jpg';
}
