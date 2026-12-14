import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:sprint/core/adaptive/adaptive_traits.dart';
import 'package:sprint/core/tokens/sprint_extras.dart';

/// Haptics where the platform has them, and nothing elsewhere. Never throws
/// when there is no haptic engine (contracts/adaptive-additions.md). The
/// system setting decides: when haptics are off, the engine plays nothing. A
/// haptic never replaces the visible state (decision H7 of refactor 000).
///
/// The moments: [selection] (a slot, a day, a tab), [success] (a confirmed
/// payment, an accepted QR scan) and [failure] (a failed payment, a rejected
/// QR scan, an expired hold).
abstract final class AdaptiveHaptics {
  static Future<void> selection(BuildContext context) async {
    if (!AdaptiveTraits.of(context).hapticsOnSelect) return;
    try {
      await HapticFeedback.selectionClick();
    } on Object {
      // A desktop, web or emulator target may have no haptic channel.
    }
  }

  /// One firm tap: the iOS success impact, the Android confirm.
  static Future<void> success(BuildContext context) async {
    if (!AdaptiveTraits.of(context).hapticsOnSelect) return;
    try {
      await HapticFeedback.mediumImpact();
    } on Object {
      // No haptic channel.
    }
  }

  /// Two heavy taps in a row, so it feels different from success.
  static Future<void> failure(BuildContext context) async {
    if (!AdaptiveTraits.of(context).hapticsOnSelect) return;
    try {
      await HapticFeedback.heavyImpact();
      await Future<void>.delayed(failureGap);
      await HapticFeedback.heavyImpact();
    } on Object {
      // No haptic channel.
    }
  }

  /// The pause between the two taps of [failure].
  static const Duration failureGap = SprintExtras.hapticFailureGap;
}

/// Plays the success or failure haptic once, when it first appears: wrap the
/// result of a payment, a QR scan or an expired hold.
class HapticOnce extends StatefulWidget {
  const HapticOnce({required this.success, required this.child, super.key});

  /// True for the success haptic, false for the failure one.
  final bool success;
  final Widget child;

  @override
  State<HapticOnce> createState() => _HapticOnceState();
}

class _HapticOnceState extends State<HapticOnce> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      widget.success
          ? AdaptiveHaptics.success(context)
          : AdaptiveHaptics.failure(context);
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
