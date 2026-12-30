import 'package:flutter/material.dart';

/// Bold Text (decision H1): under the system setting every text style goes up
/// one weight step (400 to 500, 500 to 600, 600 to 700, 700 to 800, 800 stays) instead of
/// Flutter's jump to bold. The app reads the setting once, here, and clears it
/// below so `Text` does not bold again.
class SprintBoldText extends InheritedWidget {
  const SprintBoldText({required this.enabled, required super.child, super.key});

  final bool enabled;

  /// Wraps [child]: reads `MediaQuery.boldTextOf`, hands it to descendants and
  /// turns Flutter's own bold off.
  static Widget scope(BuildContext context, Widget child) {
    final media = MediaQuery.of(context);
    return SprintBoldText(
      enabled: media.boldText,
      child: MediaQuery(data: media.copyWith(boldText: false), child: child),
    );
  }

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SprintBoldText>()?.enabled ??
      false;

  /// One weight step up.
  static FontWeight step(FontWeight w) => switch (w) {
    FontWeight.w400 => FontWeight.w500,
    FontWeight.w500 => FontWeight.w600,
    FontWeight.w600 => FontWeight.w700,
    FontWeight.w700 => FontWeight.w800,
    _ => w,
  };

  @override
  bool updateShouldNotify(SprintBoldText old) => old.enabled != enabled;
}
