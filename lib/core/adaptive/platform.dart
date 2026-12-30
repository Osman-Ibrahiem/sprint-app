import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// How a control should look and behave. Decided here and nowhere else:
/// screens never name a platform (FR-019, adaptive.md).
enum AdaptiveStyle {
  /// iOS, iPadOS and native macOS.
  apple,

  /// Android.
  android,

  /// The web, Windows and Linux (and desktop browsers on a Mac).
  desktop,
}

AdaptiveStyle adaptiveStyleFor(TargetPlatform platform, {required bool isWeb}) {
  return switch (platform) {
    TargetPlatform.iOS => AdaptiveStyle.apple,
    TargetPlatform.android => AdaptiveStyle.android,
    TargetPlatform.macOS => isWeb ? AdaptiveStyle.desktop : AdaptiveStyle.apple,
    TargetPlatform.windows ||
    TargetPlatform.linux ||
    TargetPlatform.fuchsia => AdaptiveStyle.desktop,
  };
}

AdaptiveStyle adaptiveStyleOf(BuildContext context) =>
    adaptiveStyleFor(Theme.of(context).platform, isWeb: kIsWeb);

/// Whether pages slide in and can be swiped or predicted back: iOS and Android
/// apps. The browser has its own back gesture, and the web and desktop change
/// pages with no transition (`adaptive.md`).
bool hasPageTransitions(BuildContext context) =>
    !kIsWeb &&
    switch (Theme.of(context).platform) {
      TargetPlatform.iOS || TargetPlatform.android => true,
      _ => false,
    };

/// Whether a wide window keeps its navigation in a fixed bar at the top: a
/// browser on any device, and desktop apps. Phone and tablet apps keep the
/// floating bar at every width.
bool usesTopBar(BuildContext context) =>
    kIsWeb ||
    switch (Theme.of(context).platform) {
      TargetPlatform.iOS || TargetPlatform.android => false,
      _ => true,
    };

/// For code that has no [BuildContext], such as `preferredSize`.
AdaptiveStyle adaptiveStyleOfHost() =>
    adaptiveStyleFor(defaultTargetPlatform, isWeb: kIsWeb);
