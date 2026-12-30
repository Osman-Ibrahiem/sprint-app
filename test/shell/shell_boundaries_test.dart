import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sprint/app/router/routes.dart';
import 'package:sprint/app/shell/root_header.dart';
import 'package:sprint/app/shell/shell_keys.dart';
import 'package:sprint/core/providers/session_provider.dart';
import 'package:sprint/core/seed/seed_ids.dart';
import 'package:sprint/core/tokens/sprint_size.g.dart';
import 'package:sprint/core/widgets/app_navigation/sprint_tab_bar.dart';
import 'package:sprint/core/widgets/app_navigation/sprint_top_bar.dart';

import '../helpers/pump_app.dart';

void main() {
  const apps = TargetPlatformVariant({
    TargetPlatform.android,
    TargetPlatform.iOS,
  });
  const desktops = TargetPlatformVariant({
    TargetPlatform.windows,
    TargetPlatform.macOS,
  });

  for (final width in [320.0, 599.0, 600.0, 1023.0, 1024.0, 1366.0]) {
    testWidgets('an app has the floating bar at $width', (tester) async {
      await pumpSprintApp(tester, size: Size(width, 800));
      expect(find.byType(SprintTabBar), findsOneWidget);
      expect(find.byType(SprintTopBar), findsNothing);
      final capsule = tester.getRect(find.byKey(SprintTabBar.capsuleKey));
      expect(capsule.width, lessThanOrEqualTo(SprintSize.tabbarWidth));
      expect(capsule.center.dx, moreOrLessEquals(width / 2, epsilon: 0.5));
      expect(capsule.bottom, lessThan(800));
    }, variant: apps);
  }

  for (final (width, top) in [
    (400.0, false),
    (1023.0, false),
    (1024.0, true),
    (1920.0, true),
  ]) {
    testWidgets('a desktop window of $width has the top bar: $top', (
      tester,
    ) async {
      await pumpSprintApp(tester, size: Size(width, 800));
      expect(
        find.byType(SprintTopBar),
        top ? findsOneWidget : findsNothing,
      );
      expect(
        find.byType(SprintTabBar),
        top ? findsNothing : findsOneWidget,
      );
    }, variant: desktops);
  }

  testWidgets('the page goes on under the floating bar, and starts under the '
      'top bar', (tester) async {
    await pumpSprintApp(tester);
    expect(tester.getRect(find.byKey(shellContentKey)).bottom, 800);
  });

  testWidgets('the page starts under the top bar', (tester) async {
    await pumpSprintApp(tester, size: const Size(1100, 800));
    final content = tester.getRect(find.byKey(shellContentKey));
    expect(content.top, tester.getRect(find.byType(SprintTopBar)).bottom);
    // Not capped below the large class.
    expect(content.width, 1100);
  }, variant: desktops);

  test('only the confirmation fills a wider window', () {
    expect(AppPaths.fillsWindow('/bookings/bk-09/confirmed'), isTrue);
    expect(AppPaths.fillsWindow('/bookings/bk-09'), isFalse);
    expect(AppPaths.fillsWindow(AppPaths.home), isFalse);
  });

  testWidgets('large content is centred and capped at content-max, and the '
      'logo lines up with it', (tester) async {
    await pumpSprintApp(tester, size: const Size(1920, 900));
    final content = tester.getRect(find.byKey(shellContentKey));
    expect(content.width, SprintSize.contentMax);
    expect(content.center.dx, 960);
    final logo = tester.getRect(find.byKey(SprintTopBar.logoKey));
    expect(logo.right, lessThanOrEqualTo(content.right));
    expect(logo.right, greaterThan(content.right - 40));
  }, variant: desktops);

  testWidgets('the last thing on Home can be scrolled above the bar', (
    tester,
  ) async {
    await pumpSprintApp(tester);
    final last = find.text(ar.catalogueHomeSeeAll);
    await tester.scrollUntilVisible(
      last,
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -2000));
    await tester.pumpAndSettle();
    expect(
      tester.getRect(last).bottom,
      lessThan(tester.getRect(find.byKey(SprintTabBar.capsuleKey)).top),
    );
  });

  testWidgets('one bell: in the header beside the floating bar, in the top '
      'bar on a wide web window', (tester) async {
    await pumpSprintApp(tester, size: const Size(1100, 800));
    await containerOf(tester)
        .read(sessionProvider.notifier)
        .actAs(SeedIds.bookerInternal);
    await tester.pumpAndSettle();
    final bell = find.byKey(ShellBell.bellKey);
    expect(bell, findsOneWidget);
    expect(
      find.descendant(of: find.byType(SprintTopBar), matching: bell),
      findsOneWidget,
    );
    await tester.tap(bell);
    await tester.pumpAndSettle();
    expect(currentPath(tester), AppPaths.notifications);
    tester.view.physicalSize = const Size(700, 800);
    routerOf(tester).go(AppPaths.home);
    await tester.pumpAndSettle();
    expect(bell, findsOneWidget);
  }, variant: desktops);

  testWidgets('on a phone a screen opened from a tab has no bar; beside its '
      'list it keeps it', (tester) async {
    await pumpSprintApp(tester);
    await containerOf(tester)
        .read(sessionProvider.notifier)
        .actAs(SeedIds.bookerInternal);
    routerOf(tester).go(AppPaths.bookingDetails('bk-09'));
    await tester.pumpAndSettle();
    expect(find.byType(SprintTabBar), findsNothing);
    tester.view.physicalSize = const Size(700, 900);
    await tester.pumpAndSettle();
    expect(find.byType(SprintTabBar), findsOneWidget);
  });

  test('which addresses have the bar', () {
    for (final tab in [
      AppPaths.home,
      AppPaths.facilities,
      AppPaths.bookings,
      AppPaths.profile,
      AppPaths.verification,
    ]) {
      expect(AppPaths.showsTabBar(tab, compact: true), isTrue, reason: tab);
      expect(AppPaths.showsTabBar(tab, compact: false), isTrue, reason: tab);
    }
    for (final (path, wide) in [
      (AppPaths.notifications, true),
      (AppPaths.profileEdit, true),
      (AppPaths.bookingDetails('b'), true),
      (AppPaths.facilityDetails('f'), false),
      (AppPaths.facilitySchedule('f'), false),
      (AppPaths.bookingConfirmed('b'), false),
      (AppPaths.bookingReceipt('b'), false),
    ]) {
      expect(AppPaths.showsTabBar(path, compact: true), isFalse, reason: path);
      expect(AppPaths.showsTabBar(path, compact: false), wide, reason: path);
    }
  });
}
