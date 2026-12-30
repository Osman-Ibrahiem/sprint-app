import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sprint/core/providers/data_providers.dart';
import 'package:sprint/core/providers/session_provider.dart';
import 'package:sprint/core/seed/seed_ids.dart';
import 'package:sprint/core/splash/splash_policy.dart';
import 'package:sprint/core/storage/preferences_provider.dart';
import 'package:sprint/features/demo/presentation/splash_switch.dart';

import '../../helpers/pump_app.dart';

/// Decision H3: sign-out and the demo reset bring the splash back; the demo
/// switch turns "always" on and off.
void main() {
  Future<SharedPreferences> seen() async {
    SharedPreferences.setMockInitialValues({SplashPolicy.seenKey: true});
    return SharedPreferences.getInstance();
  }

  testWidgets('signing out clears the seen flag', (tester) async {
    final prefs = await seen();
    await pumpSprintApp(
      tester,
      overrides: [preferencesProvider.overrideWithValue(prefs)],
    );
    final c = containerOf(tester);
    await c.read(sessionProvider.notifier).actAs(SeedIds.bookerInternal);
    expect(SplashPolicy.shouldShow(prefs), isFalse);
    await c.read(sessionProvider.notifier).signOut();
    await tester.pumpAndSettle();
    expect(SplashPolicy.shouldShow(prefs), isTrue);
  });

  testWidgets('the demo reset clears the seen flag', (tester) async {
    final prefs = await seen();
    await pumpSprintApp(
      tester,
      overrides: [preferencesProvider.overrideWithValue(prefs)],
    );
    await containerOf(tester).read(resetDemoDataProvider)();
    expect(SplashPolicy.shouldShow(prefs), isTrue);
  });

  testWidgets('the demo switch saves "always show" and turns it off again', (
    tester,
  ) async {
    final prefs = await seen();
    await pumpSprintApp(
      tester,
      overrides: [preferencesProvider.overrideWithValue(prefs)],
    );
    routerOf(tester).go('/demo');
    await tester.pumpAndSettle();
    final sw = find.byKey(SplashSwitch.switchKey);
    await tester.scrollUntilVisible(
      sw,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(sw);
    await tester.pumpAndSettle();
    expect(SplashPolicy.always(prefs), isFalse);
    await tester.tap(sw);
    await tester.pumpAndSettle();
    expect(SplashPolicy.always(prefs), isTrue);
    expect(SplashPolicy.shouldShow(prefs), isTrue);
    await tester.tap(sw);
    await tester.pumpAndSettle();
    expect(SplashPolicy.always(prefs), isFalse);
  });
}
