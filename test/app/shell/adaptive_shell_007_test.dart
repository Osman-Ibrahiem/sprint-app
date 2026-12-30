import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sprint/app/router/routes.dart';
import 'package:sprint/core/providers/session_provider.dart';
import 'package:sprint/core/seed/seed_ids.dart';
import 'package:sprint/core/widgets/app_navigation/app_navigation.dart';

import '../../helpers/pump_app.dart';

/// Notifications is never a tab: the bell opens it, and the tab the person came
/// from stays highlighted (design system v2, AppNavigation README).
void main() {
  Future<void> signedIn(WidgetTester tester, Size size) async {
    await pumpSprintApp(tester, size: size);
    await containerOf(tester)
        .read(sessionProvider.notifier)
        .actAs(SeedIds.bookerInternal);
    await tester.pumpAndSettle();
  }

  testWidgets('compact booker: four tabs, no notifications item', (t) async {
    await signedIn(t, const Size(400, 800));
    expect(find.text(ar.navNotifications), findsNothing);
    for (final l in [ar.navHome, ar.navFacilities, ar.navBookings, ar.navAccount]) {
      expect(find.text(l), findsWidgets, reason: l);
    }
  });

  testWidgets('medium booker: the same four tabs', (t) async {
    await signedIn(t, const Size(700, 900));
    final nav = t.widget<AppNavigation>(find.byType(AppNavigation));
    expect(nav.destinations.map((d) => d.label), [
      ar.navHome,
      ar.navFacilities,
      ar.navBookings,
      ar.navAccount,
    ]);
  });

  testWidgets('a guest never gets the notifications item', (t) async {
    await pumpSprintApp(t, size: const Size(700, 900));
    expect(find.text(ar.navNotifications), findsNothing);
  });

  testWidgets('the open tab survives a resize, and stays highlighted while '
      'the notifications are open', (t) async {
    await signedIn(t, const Size(700, 900));
    routerOf(t).go(AppPaths.bookings);
    await t.pumpAndSettle();
    routerOf(t).go(AppPaths.notifications);
    await t.pumpAndSettle();
    var nav = t.widget<AppNavigation>(find.byType(AppNavigation));
    expect(nav.destinations[nav.selected].label, ar.navBookings);
    // On a phone the notifications are a screen of their own.
    t.view.physicalSize = const Size(400, 800);
    await t.pumpAndSettle();
    expect(find.byType(AppNavigation), findsNothing);
    t.view.physicalSize = const Size(700, 900);
    await t.pumpAndSettle();
    nav = t.widget<AppNavigation>(find.byType(AppNavigation));
    expect(nav.destinations[nav.selected].label, ar.navBookings);
  });

  testWidgets('guest on /notifications, /bookings/:id and /profile/edit goes '
      'to sign in with from', (t) async {
    await pumpSprintApp(t);
    for (final path in [
      AppPaths.notifications,
      AppPaths.bookingDetails('bk-09'),
      AppPaths.profileEdit,
    ]) {
      routerOf(t).go(path);
      await t.pumpAndSettle();
      final uri = routerOf(t).routerDelegate.currentConfiguration.uri;
      expect(uri.path, AppPaths.signIn, reason: path);
      expect(uri.queryParameters['from'], path);
    }
  });

  testWidgets("another user's booking id shows no access, never its data",
      (t) async {
    await signedIn(t, const Size(400, 800));
    routerOf(t).go(AppPaths.bookingDetails('bk-10')); // external booker's
    await t.pumpAndSettle();
    expect(find.text('bk-10'), findsNothing);
    expect(find.byType(Scaffold), findsWidgets);
  });

  testWidgets('a direct load of /notifications highlights the home '
      'tab', (t) async {
    await signedIn(t, const Size(700, 900));
    routerOf(t).go(AppPaths.notifications);
    await t.pumpAndSettle();
    final nav = t.widget<AppNavigation>(find.byType(AppNavigation));
    expect(nav.destinations[nav.selected].label, ar.navHome);
  });
}
