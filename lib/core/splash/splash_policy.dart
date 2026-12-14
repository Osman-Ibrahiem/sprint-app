import 'package:shared_preferences/shared_preferences.dart';

/// When the branded splash shows (decision H3 of refactor 000, replacing U6):
/// on the first launch of an install and after sign-out, not on every cold
/// start. A demo switch (a build flag and a setting in `/demo`) shows it on
/// every launch, so the recorded defense video keeps it.
abstract final class SplashPolicy {
  static const seenKey = 'splash.seen';
  static const alwaysKey = 'splash.always';

  /// `--dart-define=SPRINT_ALWAYS_SPLASH=true` forces the splash everywhere.
  static const bool buildAlways = bool.fromEnvironment('SPRINT_ALWAYS_SPLASH');

  /// The demo switch: the build flag or the saved setting.
  static bool always(SharedPreferences? prefs) =>
      buildAlways || (prefs?.getBool(alwaysKey) ?? false);

  /// Whether this launch shows the splash. Without storage it always does.
  static bool shouldShow(SharedPreferences? prefs) =>
      always(prefs) || prefs?.getBool(seenKey) != true;

  /// Called once the splash has been decided for this launch.
  static Future<void> markSeen(SharedPreferences? prefs) async {
    try {
      await prefs?.setBool(seenKey, true);
    } on Object {
      // Storage is optional (FR-010).
    }
  }

  /// Sign-out and the demo reset bring the splash back on the next launch.
  static Future<void> clearSeen(SharedPreferences? prefs) async {
    try {
      await prefs?.remove(seenKey);
    } on Object {
      // Storage is optional (FR-010).
    }
  }

  static Future<void> setAlways(SharedPreferences? prefs, bool value) async {
    try {
      await prefs?.setBool(alwaysKey, value);
    } on Object {
      // Storage is optional (FR-010).
    }
  }
}
