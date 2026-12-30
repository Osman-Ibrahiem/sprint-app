import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sprint/app/router/routes.dart';
import 'package:sprint/core/adaptive/adaptive_app_bar.dart';
import 'package:sprint/core/adaptive/adaptive_sheet.dart';
import 'package:sprint/core/providers/session_provider.dart';
import 'package:sprint/core/seed/seed_booking_007.dart';
import 'package:sprint/core/seed/seed_ids.dart';
import 'package:sprint/core/theme/sprint_theme.dart';
import 'package:sprint/core/theme/system_bars.dart';
import 'package:sprint/core/time/cairo_time.dart';
import 'package:sprint/core/tokens/sprint_colors.g.dart';
import 'package:sprint/core/widgets/facility_card/facility_card.dart';
import 'package:sprint/core/widgets/menu/sprint_menu.dart';
import 'package:sprint/core/widgets/sprint_text_field/sprint_text_field.dart';
import 'package:sprint/features/auth/presentation/account_gate.dart';
import 'package:sprint/features/booking/presentation/bookings/my_bookings_screen.dart';
import 'package:sprint/features/booking/presentation/details/booking_details_screen.dart';
import 'package:sprint/features/catalogue/presentation/facilities/facilities_screen.dart';
import 'package:sprint/l10n/gen/app_localizations.dart';

import '../helpers/pump_app.dart';

/// Problems found by walking the app on the iPhone and iPad simulators
/// (2026-12-23): US-01, US-13, US-14, FR-CAT-05.
void main() {
  const ios = TargetPlatformVariant({TargetPlatform.iOS});
  const phones = TargetPlatformVariant({
    TargetPlatform.iOS,
    TargetPlatform.android,
  });
  const desktops = TargetPlatformVariant({
    TargetPlatform.windows,
    TargetPlatform.linux,
    TargetPlatform.macOS,
  });

  /// The top of an iPhone with a notch.
  void notch(WidgetTester t, {double top = 59}) {
    t.view.padding = FakeViewPadding(top: top);
    t.view.viewPadding = FakeViewPadding(top: top);
  }

  Route<Object?> routeOf(WidgetTester t, Finder f) =>
      ModalRoute.of(t.element(f))!;

  group('pages', () {
    testWidgets('a pushed screen slides in on a phone', (t) async {
      await pumpSprintApp(t, reduceMotion: false);
      routerOf(t).go(AppPaths.facilities);
      await t.pump();
      await t.pump(const Duration(seconds: 1));
      routerOf(t).go('${AppPaths.facilities}/${SeedIds.poolFacility}');
      await t.pump();
      await t.pump(const Duration(milliseconds: 60));
      final route = routeOf(
        t,
        find.byKey(FacilitiesScreen.detailsSlotKey),
      ) as TransitionRoute<Object?>;
      expect(route.animation!.value, inExclusiveRange(0, 1));
      await t.pump(const Duration(seconds: 1));
      expect(route.animation!.value, 1);
    }, variant: phones);

    testWidgets('swiping from the start edge goes back (RTL: the right)', (
      t,
    ) async {
      await pumpSprintApp(t);
      await containerOf(t)
          .read(sessionProvider.notifier)
          .actAs(SeedIds.bookerInternal);
      routerOf(t).go(AppPaths.bookingDetails('bk-09'));
      await t.pumpAndSettle();
      expect(find.byType(BookingDetailsScreen), findsOneWidget);
      await t.dragFrom(const Offset(398, 400), const Offset(-300, 0));
      await t.pumpAndSettle();
      expect(find.byType(BookingDetailsScreen), findsNothing);
      expect(find.byType(MyBookingsScreen), findsOneWidget);
      expect(currentPath(t), AppPaths.bookings);
    }, variant: ios);

    testWidgets('beside its list a facility appears in place', (t) async {
      await pumpSprintApp(t, size: const Size(1100, 800));
      routerOf(t).go(AppPaths.facilities);
      await t.pumpAndSettle();
      routerOf(t).go('${AppPaths.facilities}/${SeedIds.poolFacility}');
      await t.pump();
      await t.pump();
      final route = routeOf(
        t,
        find.byKey(FacilitiesScreen.detailsSlotKey),
      ) as TransitionRoute<Object?>;
      expect(route.transitionDuration, Duration.zero);
      expect(route.animation!.value, 1);
      await t.pumpAndSettle();
    }, variant: phones);

    testWidgets('no transition on the desktop', (t) async {
      await pumpSprintApp(t);
      routerOf(t).go('${AppPaths.facilities}/${SeedIds.poolFacility}');
      await t.pumpAndSettle();
      final route = routeOf(
        t,
        find.byKey(FacilitiesScreen.detailsSlotKey),
      ) as TransitionRoute<Object?>;
      expect(route.transitionDuration, Duration.zero);
      expect(route.reverseTransitionDuration, Duration.zero);
    }, variant: desktops);

    testWidgets('unfolding keeps the page and its state', (t) async {
      await pumpSprintApp(t);
      routerOf(t).go('${AppPaths.facilities}/${SeedIds.poolFacility}');
      await t.pumpAndSettle();
      final before = routeOf(t, find.byKey(FacilitiesScreen.detailsSlotKey));
      t.view.physicalSize = const Size(900, 800);
      await t.pumpAndSettle();
      expect(
        routeOf(t, find.byKey(FacilitiesScreen.detailsSlotKey)),
        same(before),
      );
    }, variant: phones);
  });

  group('the clock and battery', () {
    testWidgets('the facilities title starts below them', (t) async {
      await pumpSprintApp(t);
      notch(t);
      routerOf(t).go(AppPaths.facilities);
      await t.pumpAndSettle();
      final title = t.getTopLeft(find.text(ar.catalogueFacilitiesTitle));
      expect(title.dy, greaterThanOrEqualTo(59));
    }, variant: ios);

    testWidgets('stay readable in Light and Dark, with an app bar and after '
        'it', (t) async {
      for (final brightness in Brightness.values) {
        t.platformDispatcher.platformBrightnessTestValue = brightness;
        addTearDown(t.platformDispatcher.clearPlatformBrightnessTestValue);
        await pumpSprintApp(t);
        notch(t);
        for (final path in [
          AppPaths.home,
          '${AppPaths.facilities}/${SeedIds.poolFacility}',
          AppPaths.home,
        ]) {
          routerOf(t).go(path);
          await t.pumpAndSettle();
          // iOS is told the background; it picks the opposite icons.
          expect(
            SystemChrome.latestStyle?.statusBarBrightness,
            brightness,
            reason: '$path in $brightness',
          );
        }
      }
    }, variant: ios);

    testWidgets('the browser bars take the page background, over an app bar '
        'too', (t) async {
      for (final brightness in Brightness.values) {
        t.platformDispatcher.platformBrightnessTestValue = brightness;
        addTearDown(t.platformDispatcher.clearPlatformBrightnessTestValue);
        await pumpWidgetInBrowser(t);
        expect(
          SystemChrome.latestStyle?.statusBarColor,
          (brightness == Brightness.dark
                  ? SprintColors.dark
                  : SprintColors.light)
              .bg,
        );
      }
    });
  });

  testWidgets('search from Home is ready to type every time, not only the '
      'first', (t) async {
    await pumpSprintApp(t);
    routerOf(t).go(AppPaths.facilities);
    await t.pumpAndSettle();
    bool focused() => t
        .widgetList<EditableText>(find.byType(EditableText))
        .any((e) => e.focusNode.hasFocus);
    expect(focused(), isFalse);

    for (var i = 0; i < 2; i++) {
      routerOf(t).go(AppPaths.home);
      await t.pumpAndSettle();
      await t.tap(find.byType(TextField).first);
      await t.pumpAndSettle();
      expect(currentPath(t), AppPaths.facilities);
      expect(focused(), isTrue, reason: 'visit $i');
      FocusManager.instance.primaryFocus?.unfocus();
      await t.pumpAndSettle();
    }

    // Opening the tab itself does not raise the keyboard.
    routerOf(t).go(AppPaths.home);
    await t.pumpAndSettle();
    await t.tap(find.text(ar.navFacilities));
    await t.pumpAndSettle();
    expect(find.byType(FacilityCard), findsWidgets);
    expect(focused(), isFalse);
  });

  // Found on the Android emulator and in Chrome (2026-12-24).
  Finder searchField() => find.byType(EditableText).first;
  bool searchFocused(WidgetTester t) => t
      .widgetList<EditableText>(find.byType(EditableText))
      .any((e) => e.focusNode.hasFocus);

  testWidgets('typing in the search adds no step to the browser history', (
    t,
  ) async {
    await pumpSprintApp(t);
    routerOf(t).go(AppPaths.facilities);
    await t.pumpAndSettle();
    final reports = <Map<Object?, Object?>>[];
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.navigation,
      (call) async {
        if (call.method == 'routeInformationUpdated') {
          reports.add(call.arguments as Map<Object?, Object?>);
        }
        return null;
      },
    );
    addTearDown(
      () => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.navigation,
        null,
      ),
    );
    for (final text in ['p', 'po', 'poo', 'pool', '']) {
      await t.enterText(searchField(), text);
      await t.pumpAndSettle();
      expect(
        routerOf(t)
            .routerDelegate
            .currentConfiguration
            .uri
            .queryParameters['q'],
        text.isEmpty ? isNull : text,
      );
    }
    expect(reports, hasLength(5));
    expect(reports.map((r) => r['replace']), everyElement(isTrue));
  });

  testWidgets('coming back from a facility never opens the keyboard by '
      'itself', (t) async {
    await pumpSprintApp(t);
    routerOf(t).go(AppPaths.facilities);
    await t.pumpAndSettle();
    await t.tap(searchField());
    await t.pumpAndSettle();
    expect(searchFocused(t), isTrue);
    expect(t.testTextInput.isVisible, isTrue);

    routerOf(t).go('${AppPaths.facilities}/${SeedIds.poolFacility}');
    await t.pumpAndSettle();
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(currentPath(t), AppPaths.facilities);
    expect(searchFocused(t), isFalse);
    expect(t.testTextInput.isVisible, isFalse);

    // The field still works afterwards.
    await t.tap(searchField());
    await t.pumpAndSettle();
    expect(searchFocused(t), isTrue);
  }, variant: phones);

  testWidgets('beside an open facility the search still takes text', (t) async {
    await pumpSprintApp(t, size: const Size(1100, 800));
    routerOf(t).go('${AppPaths.facilities}/${SeedIds.poolFacility}');
    await t.pumpAndSettle();
    await t.tap(searchField());
    await t.pumpAndSettle();
    expect(searchFocused(t), isTrue);
    await t.enterText(searchField(), 'pool');
    await t.pumpAndSettle();
    expect(searchFocused(t), isTrue);
  });

  testWidgets('no tab works while the account gate is open', (t) async {
    await pumpSprintApp(t);
    routerOf(t).go(AppPaths.profile);
    await t.pumpAndSettle();
    final context = t.element(find.text(ar.navAccount).first);
    showSprintSheet<void>(
      context: context,
      builder: (ctx) => AccountGatePrompt(
        reason: ar.gateReasonProfile,
        onChoose: (_) {},
        onDismiss: () => Navigator.of(ctx).pop(),
      ),
    );
    await t.pumpAndSettle();
    expect(find.byType(AccountGatePrompt), findsOneWidget);
    expect(find.text(ar.navFacilities).hitTestable(), findsNothing);

    // The system Back closes the gate, not the page under it.
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.byType(AccountGatePrompt), findsNothing);
    expect(currentPath(t), AppPaths.profile);
  }, variant: phones);

  testWidgets('no tab works while the language menu is open', (t) async {
    await pumpSprintApp(t);
    routerOf(t).go(AppPaths.profile);
    await t.pumpAndSettle();
    await t.tap(find.text(ar.languageTitle).first);
    await t.pumpAndSettle();
    expect(find.byKey(SprintMenu.panelKey), findsOneWidget);
    expect(find.text(ar.navFacilities).hitTestable(), findsNothing);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.byKey(SprintMenu.panelKey), findsNothing);
    expect(currentPath(t), AppPaths.profile);
  }, variant: phones);

  testWidgets('the account gate has no gap for the clock above the lock', (
    t,
  ) async {
    await pumpSprintApp(t);
    notch(t);
    await t.pumpAndSettle();
    final context = t.element(find.byType(Scaffold).first);
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => MediaQuery(
        data: const MediaQueryData(padding: EdgeInsets.only(top: 59)),
        child: AccountGatePrompt(
          reason: ar.gateReasonProfile,
          onChoose: (_) {},
          onDismiss: () {},
        ),
      ),
    );
    await t.pumpAndSettle();
    final sheet = t.getTopLeft(find.byType(AccountGatePrompt)).dy;
    final icon = t
        .getTopLeft(
          find.descendant(
            of: find.byType(AccountGatePrompt),
            matching: find.byIcon(Icons.lock_outline),
          ),
        )
        .dy;
    expect(icon - sheet, lessThan(59));
  }, variant: ios);

  testWidgets('a field says its label once, and the password field is as tall '
      'as the others', (t) async {
    final handle = t.ensureSemantics();
    await pumpSprintApp(t);
    routerOf(t).go(AppPaths.signIn);
    await t.pumpAndSettle();
    final fields = find.byType(SprintTextField);
    expect(t.getSemantics(fields.at(1)).label, ar.signInPasswordLabel);
    expect(
      t.getSize(find.byKey(SprintTextField.fieldKey).at(1)).height,
      t.getSize(find.byKey(SprintTextField.fieldKey).at(0)).height,
    );
    handle.dispose();
  });

  test(
    'the booking that starts soon starts on the hour, within 90 minutes',
    () {
      CairoTime.ensureInitialized();
      final day = CairoTime.atWallClock(2026, 12, 23, 8);
      for (var minute = 0; minute < 24 * 60; minute++) {
        final now = day.add(Duration(minutes: minute, seconds: 7));
        final soon = seedBooking007(now).bookings
            .firstWhere((b) => b.id == seedInsideCutoffBookingId);
        final wall = CairoTime.toCairo(soon.start);
        expect([wall.minute, wall.second], [0, 0]);
        final wait = soon.start.difference(now);
        expect(wait, greaterThanOrEqualTo(const Duration(minutes: 30)));
        expect(wait, lessThanOrEqualTo(const Duration(minutes: 90)));
        expect(soon.end.difference(soon.start), const Duration(hours: 1));
      }
    },
  );
}

/// [SystemBars] as it runs on the web, around a screen with an app bar.
Future<void> pumpWidgetInBrowser(WidgetTester t) async {
  setWindow(t);
  await t.pumpWidget(
    MaterialApp(
      key: UniqueKey(),
      theme: SprintTheme.light,
      darkTheme: SprintTheme.dark,
      locale: const Locale('ar'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      builder: (context, child) => SystemBars(browser: true, child: child!),
      home: const Scaffold(appBar: AdaptiveAppBar(title: 'عنوان')),
    ),
  );
  await t.pumpAndSettle();
}
