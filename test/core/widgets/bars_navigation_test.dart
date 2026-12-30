import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sprint/core/adaptive/adaptive_app_bar.dart';
import 'package:sprint/core/adaptive/platform.dart';
import 'package:sprint/core/theme/bold_text.dart';
import 'package:sprint/core/theme/sprint_theme.dart';
import 'package:sprint/core/tokens/context_extensions.dart';
import 'package:sprint/core/tokens/sprint_colors.g.dart';
import 'package:sprint/core/widgets/app_navigation/app_navigation.dart';
import 'package:sprint/core/widgets/app_navigation/nav_destination.dart';
import 'package:sprint/core/widgets/app_navigation/sprint_sidebar.dart';
import 'package:sprint/core/widgets/app_navigation/sprint_tab_bar.dart';
import 'package:sprint/core/window/window_size.dart';

import '../../helpers/widget_harness.dart';

/// Group 5: Increase Contrast and Bold Text (H1), the iOS app bar (H9), the
/// badge on the icon corner (H10) and the tab bar at medium on Apple (H5).
void main() {
  List<NavDestination> items({int? badge}) => [
    const NavDestination(
      label: 'الرئيسية',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home,
    ),
    NavDestination(
      label: 'الإشعارات',
      icon: Icons.notifications_outlined,
      selectedIcon: Icons.notifications,
      badgeCount: badge,
    ),
    const NavDestination(
      label: 'حسابي',
      icon: Icons.person_outline,
      selectedIcon: Icons.person,
    ),
  ];

  test('H5: Apple uses the tab bar at medium; the others keep the rail', () {
    for (final style in AdaptiveStyle.values) {
      for (final (width, expected) in [
        (599.0, NavigationForm.tabBar),
        (
          600.0,
          style == AdaptiveStyle.apple
              ? NavigationForm.tabBar
              : NavigationForm.rail,
        ),
        (
          839.0,
          style == AdaptiveStyle.apple
              ? NavigationForm.tabBar
              : NavigationForm.rail,
        ),
        (840.0, NavigationForm.sidebar),
      ]) {
        expect(
          AppNavigation.formFor(
            WindowSize.fromWidth(width),
            mediumTabBar: style == AdaptiveStyle.apple,
          ),
          expected,
          reason: '$style $width',
        );
      }
    }
  });

  testWidgets('H10: the badge sits on the icon corner and the item width does '
      'not change; RTL puts it on the left; 300% text', (tester) async {
    for (final form in [
      NavigationForm.tabBar,
      NavigationForm.rail,
      NavigationForm.sidebar,
    ]) {
      for (final locale in const [Locale('ar'), Locale('en')]) {
        for (final scale in [1.0, 3.0]) {
          Future<void> pump(int? badge) => pumpWidgetUnderAndSettle(
            tester,
            SizedBox(
              height: 700,
              width: 700,
              child: AppNavigation(
                destinations: items(badge: badge),
                selected: 0,
                onSelected: (_) {},
                form: form,
              ),
            ),
            locale: locale,
            textScale: scale,
            size: const Size(800, 800),
          );
          await pump(null);
          final plain = tester.getSize(find.byType(AppNavigation));
          final itemPlain = tester.getSize(find.byType(NavIconWithBadge).at(1));
          await pump(7);
          expect(tester.getSize(find.byType(AppNavigation)), plain);
          expect(
            tester.getSize(find.byType(NavIconWithBadge).at(1)),
            itemPlain,
            reason: '${form.name} ${locale.languageCode} x$scale',
          );
          final badge = tester.getRect(find.byKey(NavIconWithBadge.badgeKey));
          final icon = tester.getRect(
            find
                .descendant(
                  of: find.byType(NavIconWithBadge).at(1),
                  matching: find.byType(Icon),
                )
                .first,
          );
          expect(
            badge.top,
            lessThan(icon.top + 8),
            reason: '${form.name} ${locale.languageCode} x$scale $badge $icon',
          );
          if (locale.languageCode == 'ar') {
            expect(badge.left, lessThan(icon.left));
          } else {
            expect(badge.right, greaterThan(icon.right));
          }
          expect(find.text('7'), findsOneWidget);
        }
      }
    }
  });

  testWidgets('H1: Increase Contrast picks the high-contrast colour sets and '
      'opaque bars', (tester) async {
    for (final dark in [false, true]) {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          FakeAccessibilityFeatures(
            highContrast: true,
            disableAnimations: true,
          );
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      late BuildContext ctx;
      await tester.pumpWidget(
        MaterialApp(
          theme: SprintTheme.light,
          darkTheme: SprintTheme.dark,
          highContrastTheme: SprintTheme.lightHighContrast,
          highContrastDarkTheme: SprintTheme.darkHighContrast,
          themeMode: dark ? ThemeMode.dark : ThemeMode.light,
          home: Builder(
            builder: (c) {
              ctx = c;
              return const SizedBox();
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      final colors = ctx.colors;
      final expected = dark
          ? SprintColors.darkHighContrast
          : SprintColors.lightHighContrast;
      expect(colors.ink, expected.ink);
      expect(colors.controlBorder, expected.controlBorder);
      expect(
        colors.ink,
        isNot((dark ? SprintColors.dark : SprintColors.light).ink),
      );
    }
  });

  testWidgets('H1: Bold Text moves every weight one step, 700 stays', (
    tester,
  ) async {
    late BuildContext ctx;
    await tester.pumpWidget(
      MaterialApp(
        theme: SprintTheme.light,
        builder: (context, child) => SprintBoldText.scope(context, child!),
        home: Builder(
          builder: (c) {
            ctx = c;
            return const SizedBox();
          },
        ),
      ),
    );
    final normal = SprintBoldText.of(ctx);
    expect(normal, isFalse);
    expect(SprintBoldText.step(FontWeight.w400), FontWeight.w500);
    expect(SprintBoldText.step(FontWeight.w500), FontWeight.w600);
    expect(SprintBoldText.step(FontWeight.w600), FontWeight.w700);
    expect(SprintBoldText.step(FontWeight.w700), FontWeight.w800);
    expect(SprintBoldText.step(FontWeight.w800), FontWeight.w800);

    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(boldText: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(
      MaterialApp(
        theme: SprintTheme.light,
        builder: (context, child) => SprintBoldText.scope(context, child!),
        home: Builder(
          builder: (c) {
            ctx = c;
            return const SizedBox();
          },
        ),
      ),
    );
    expect(SprintBoldText.of(ctx), isTrue);
    expect(ctx.text.body.fontWeight, FontWeight.w500);
    expect(ctx.text.label.fontWeight, FontWeight.w800);
    expect(ctx.text.display.fontWeight, FontWeight.w800);
    // Flutter's own bold is off below, so a Text does not jump to bold.
    expect(MediaQuery.boldTextOf(ctx), isFalse);
  });

  testWidgets('H9: the iOS bar is translucent with a hairline only after '
      'scrolling, and opaque under Increase Contrast', (tester) async {
    for (final highContrast in [false, true]) {
      await pumpWidgetUnderAndSettle(
        tester,
        SizedBox(
          height: 600,
          child: Column(
            children: [
              const AdaptiveAppBar(title: 'عنوان'),
              Expanded(
                child: ListView(
                  children: [
                    for (var i = 0; i < 40; i++)
                      SizedBox(height: 60, child: Text('$i')),
                  ],
                ),
              ),
            ],
          ),
        ),
        style: AdaptiveStyle.apple,
      );
      // Set after the pump: the harness resets the accessibility features.
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          FakeAccessibilityFeatures(
            highContrast: highContrast,
            disableAnimations: true,
          );
      await tester.pumpAndSettle();
      final blur = find.descendant(
        of: find.byType(AdaptiveAppBar),
        matching: find.byType(BackdropFilter),
      );
      final active = tester
          .widgetList<BackdropFilter>(blur)
          .where((b) => b.enabled);
      expect(active.length, highContrast ? 0 : 1);
      BoxBorder? border() =>
          (tester
                      .widget<DecoratedBox>(
                        find
                            .descendant(
                              of: find.byType(AdaptiveAppBar),
                              matching: find.byType(DecoratedBox),
                            )
                            .first,
                      )
                      .decoration
                  as BoxDecoration)
              .border;
      if (highContrast) {
        expect(border(), isNotNull);
        continue;
      }
      expect(border(), isNull, reason: 'no hairline at rest');
      await tester.drag(find.byType(ListView), const Offset(0, -200));
      await tester.pumpAndSettle();
      expect(border(), isNotNull, reason: 'hairline once scrolled');
    }
    tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
  });

  testWidgets('H5: the sidebar collapses to icons and a toggle expands it', (
    tester,
  ) async {
    var collapsed = false;
    await pumpWidgetUnderAndSettle(
      tester,
      StatefulBuilder(
        builder: (context, set) => SizedBox(
          height: 700,
          child: Row(
            children: [
              AppNavigation(
                destinations: items(),
                selected: 0,
                onSelected: (_) {},
                form: NavigationForm.sidebar,
                sidebarCollapsed: collapsed,
                onToggleSidebar: () => set(() => collapsed = !collapsed),
              ),
            ],
          ),
        ),
      ),
      size: const Size(1000, 800),
    );
    final wide = tester.getSize(find.byType(SprintSidebar)).width;
    await tester.tap(find.byKey(SprintSidebar.toggleKey));
    await tester.pumpAndSettle();
    expect(find.byType(SprintSidebar).evaluate().length, 1);
    expect(tester.getSize(find.byType(SprintSidebar)).width, lessThan(wide));
    expect(find.byKey(SprintSidebar.toggleKey), findsOneWidget);
    await tester.tap(find.byKey(SprintSidebar.toggleKey));
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(SprintSidebar)).width, wide);
  });
}
