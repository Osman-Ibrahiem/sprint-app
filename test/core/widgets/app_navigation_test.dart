import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sprint/core/adaptive/adaptive_pressable.dart';
import 'package:sprint/core/adaptive/platform.dart';
import 'package:sprint/core/tokens/sprint_colors.g.dart';
import 'package:sprint/core/tokens/sprint_extras.dart';
import 'package:sprint/core/tokens/sprint_size.g.dart';
import 'package:sprint/core/widgets/app_navigation/app_navigation.dart';
import 'package:sprint/core/widgets/app_navigation/nav_destination.dart';
import 'package:sprint/core/widgets/app_navigation/sprint_tab_bar.dart';
import 'package:sprint/core/widgets/app_navigation/sprint_top_bar.dart';
import 'package:sprint/core/widgets/sprint_logo/sprint_logo.dart';

import '../../helpers/widget_harness.dart';

void main() {
  final colors = SprintColors.light;

  List<NavDestination> destinations({int? badgeAt, int? badgeCount}) => [
    const NavDestination(
      label: 'الرئيسية',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home,
    ),
    NavDestination(
      label: 'المنشآت',
      icon: Icons.square_outlined,
      selectedIcon: Icons.square,
      badgeCount: badgeAt == 1 ? badgeCount : null,
    ),
    NavDestination(
      label: 'حجوزاتي',
      icon: Icons.confirmation_number_outlined,
      selectedIcon: Icons.confirmation_number,
      badgeCount: badgeAt == 2 ? badgeCount : null,
    ),
    const NavDestination(
      label: 'حسابي',
      icon: Icons.person_outline,
      selectedIcon: Icons.person,
    ),
    const NavDestination(
      label: 'الإشعارات',
      icon: Icons.notifications_outlined,
      selectedIcon: Icons.notifications,
    ),
    const NavDestination(
      label: 'المساعدة',
      icon: Icons.help_outline,
      selectedIcon: Icons.help,
    ),
  ];

  Future<void> pumpNav(
    WidgetTester tester,
    List<NavDestination> items, {
    NavigationForm? form,
    int selected = 0,
    ValueChanged<int>? onSelected,
    AdaptiveStyle style = AdaptiveStyle.android,
    Locale locale = const Locale('ar'),
    double textScale = 1,
    Size size = const Size(400, 800),
  }) => pumpWidgetUnderAndSettle(
    tester,
    SizedBox(
      width: size.width,
      height: 600,
      child: AppNavigation(
        destinations: items,
        selected: selected,
        onSelected: onSelected ?? (_) {},
        form: form,
      ),
    ),
    style: style,
    locale: locale,
    textScale: textScale,
    size: size,
  );

  Color? surfaceColor(WidgetTester tester, Finder label) {
    final box = find
        .ancestor(of: label, matching: find.byType(DecoratedBox))
        .evaluate()
        .map((e) => e.widget)
        .whereType<DecoratedBox>()
        .firstWhere(
          (w) =>
              w.key == AdaptivePressable.surfaceKey &&
              w.decoration is BoxDecoration,
        );
    return (box.decoration as BoxDecoration).color;
  }

  testWidgets('tab bar: the open one is a nav-active capsule in primary-ink', (
    tester,
  ) async {
    for (final style in AdaptiveStyle.values) {
      await pumpNav(
        tester,
        destinations(),
        form: NavigationForm.tabBar,
        style: style,
      );
      expect(find.byIcon(Icons.home), findsOneWidget);
      expect(find.byIcon(Icons.home_outlined), findsNothing);
      expect(
        tester.widget<Text>(find.text('الرئيسية')).style!.color,
        colors.primaryInk,
      );
      expect(surfaceColor(tester, find.text('الرئيسية')), colors.navActive);
      expect(
        tester.widget<Text>(find.text('المنشآت')).style!.color,
        colors.ink,
      );
      expect(surfaceColor(tester, find.text('المنشآت')), Colors.transparent);
    }
  });

  testWidgets('tab bar: one capsule on every platform, 22 from the sides and '
      '30 from the foot of a phone, 430 in the middle of a tablet', (
    tester,
  ) async {
    Rect capsule() => tester.getRect(find.byKey(SprintTabBar.capsuleKey));
    for (final style in AdaptiveStyle.values) {
      await pumpNav(
        tester,
        destinations().take(4).toList(),
        form: NavigationForm.tabBar,
        style: style,
      );
      final box =
          tester
                  .widget<DecoratedBox>(find.byKey(SprintTabBar.capsuleKey))
                  .decoration
              as BoxDecoration;
      expect(box.color, colors.navSurface);
      final bar = tester.getRect(find.byType(SprintTabBar));
      expect(capsule().left - bar.left, SprintSize.tabbarInset);
      expect(bar.right - capsule().right, SprintSize.tabbarInset);
    }
    await pumpNav(
      tester,
      destinations().take(4).toList(),
      form: NavigationForm.tabBar,
      size: const Size(820, 1180),
    );
    expect(capsule().width, SprintSize.tabbarWidth);
    expect(capsule().height, SprintSize.tabbarHeight);
    expect(capsule().center.dx, 410);
  });

  testWidgets('top bar: the open one is heavier and primary-ink, no capsule', (
    tester,
  ) async {
    await pumpNav(tester, destinations(), form: NavigationForm.topBar);
    final open = tester.widget<Text>(find.text('الرئيسية')).style!;
    final other = tester.widget<Text>(find.text('المنشآت')).style!;
    expect(open.color, colors.primaryInk);
    expect(other.color, colors.ink);
    expect(open.fontWeight!.value, greaterThan(other.fontWeight!.value));
    expect(surfaceColor(tester, find.text('الرئيسية')), isNull);
  });

  testWidgets('badges: badge on-badge, hidden at 0, 99+ above 99, spoken', (
    tester,
  ) async {
    await pumpNav(
      tester,
      destinations(badgeAt: 2, badgeCount: 0),
      form: NavigationForm.topBar,
    );
    expect(find.byType(NavigationBadge), findsNothing);

    await pumpNav(
      tester,
      destinations(badgeAt: 2, badgeCount: 3),
      form: NavigationForm.topBar,
    );
    expect(find.text('3'), findsOneWidget);
    final badge = tester.widget<Text>(find.text('3'));
    expect(badge.style!.color, colors.onDanger);
    final badgeBox = tester.widget<DecoratedBox>(
      find
          .ancestor(of: find.text('3'), matching: find.byType(DecoratedBox))
          .first,
    );
    expect((badgeBox.decoration as BoxDecoration).color, colors.badge);

    final handle = tester.ensureSemantics();
    expect(find.bySemanticsLabel('حجوزاتي، 3 غير مقروء'), findsOneWidget);
    final item = tester.getSemantics(
      find.bySemanticsLabel('حجوزاتي، 3 غير مقروء'),
    );
    expect(item.flagsCollection.isLiveRegion, isTrue);
    handle.dispose();

    await pumpNav(
      tester,
      destinations(badgeAt: 2, badgeCount: 120),
      form: NavigationForm.topBar,
    );
    expect(find.text('99+'), findsOneWidget);
  });

  testWidgets('six destinations in the tab bar give four plus More', (
    tester,
  ) async {
    var selected = -1;
    await pumpNav(
      tester,
      destinations(),
      form: NavigationForm.tabBar,
      onSelected: (index) => selected = index,
    );
    expect(find.text('الرئيسية'), findsOneWidget);
    expect(find.text('حسابي'), findsOneWidget);
    expect(find.text('الإشعارات'), findsNothing);
    expect(find.text('المساعدة'), findsNothing);
    expect(find.text('المزيد'), findsOneWidget);

    await tester.tap(find.text('المزيد'));
    await tester.pumpAndSettle();
    expect(find.text('الإشعارات'), findsOneWidget);
    expect(find.text('المساعدة'), findsOneWidget);
    await tester.tap(find.text('المساعدة'));
    await tester.pumpAndSettle();
    expect(selected, 5);
  });

  testWidgets('the More sheet cancel button reads "إلغاء" and closes it (H4)', (
    tester,
  ) async {
    await pumpNav(
      tester,
      destinations(),
      form: NavigationForm.tabBar,
      style: AdaptiveStyle.apple,
    );
    await tester.tap(find.text('المزيد'));
    await tester.pumpAndSettle();
    expect(find.text('المساعدة'), findsOneWidget);
    // The title is "المزيد"; the cancel button is not.
    expect(find.text('المزيد'), findsWidgets);
    expect(find.text('إلغاء'), findsOneWidget);
    await tester.tap(find.text('إلغاء'));
    await tester.pumpAndSettle();
    expect(find.text('المساعدة'), findsNothing);
  });

  testWidgets('desktop hover shows nav-active and the focus ring', (
    tester,
  ) async {
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    addTearDown(
      () => FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic,
    );
    await pumpNav(
      tester,
      destinations(),
      form: NavigationForm.topBar,
      style: AdaptiveStyle.desktop,
      size: const Size(1100, 800),
    );

    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer(location: Offset.zero);
    addTearDown(gesture.removePointer);
    await gesture.moveTo(tester.getCenter(find.text('المنشآت')));
    await tester.pumpAndSettle();
    expect(surfaceColor(tester, find.text('المنشآت')), colors.navActive);

    Focus.of(tester.element(find.text('المنشآت'))).requestFocus();
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<String>('focus-ring-visible')),
      findsOneWidget,
    );
  });

  testWidgets('desktop number keys 1 to 5 select', (tester) async {
    final picked = <int>[];
    await pumpNav(
      tester,
      destinations(),
      form: NavigationForm.topBar,
      style: AdaptiveStyle.desktop,
      onSelected: picked.add,
    );
    Focus.of(tester.element(find.text('الرئيسية'))).requestFocus();
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.digit1);
    await tester.sendKeyEvent(LogicalKeyboardKey.digit3);
    await tester.pumpAndSettle();
    expect(picked, [0, 2]);
  });

  testWidgets('top bar: the logo at the start opens the first tab, and the '
      'bell is at the end, in both languages', (tester) async {
    final picked = <int>[];
    const bell = Key('bell');
    for (final locale in const [Locale('ar'), Locale('en')]) {
      await pumpWidgetUnderAndSettle(
        tester,
        AppNavigation(
          destinations: destinations(),
          selected: 2,
          onSelected: picked.add,
          form: NavigationForm.topBar,
          trailing: const SizedBox.square(key: bell, dimension: 48),
        ),
        locale: locale,
        size: const Size(1100, 800),
      );
      expect(find.byType(SprintLogo), findsOneWidget);
      final logo = tester.getRect(find.byKey(SprintTopBar.logoKey));
      final end = tester.getRect(find.byKey(bell));
      if (locale.languageCode == 'ar') {
        expect(logo.right, 1100 - 16);
        expect(end.left, 16);
      } else {
        expect(logo.left, 16);
        expect(end.right, 1100 - 16);
      }
      await tester.tap(find.byKey(SprintTopBar.logoKey));
    }
    expect(picked, [0, 0]);
  });

  testWidgets('large text: the tab name stops at 13 and the top bar words at '
      'navLabelMaxTextScale, icons fixed (decision T2)', (tester) async {
    for (final (form, max) in [
      (NavigationForm.tabBar, SprintExtras.tabLabelMaxTextScale),
      (NavigationForm.topBar, SprintExtras.navLabelMaxTextScale),
    ]) {
      final handle = tester.ensureSemantics();
      await pumpNav(tester, destinations(), form: form, textScale: 3);
      expect(tester.takeException(), isNull, reason: form.name);
      expect(find.bySemanticsLabel('الرئيسية'), findsOneWidget);
      final scaler = MediaQuery.textScalerOf(
        tester.element(find.text('الرئيسية')),
      );
      expect(scaler.scale(10), closeTo(10 * max, 0.001), reason: form.name);
      handle.dispose();
    }
    await pumpNav(
      tester,
      destinations(),
      form: NavigationForm.tabBar,
      textScale: 3,
    );
    expect(
      tester.getSize(find.byKey(SprintTabBar.capsuleKey)).height,
      lessThan(SprintSize.tabbarHeight * 1.5),
    );
  });

  testWidgets('every item is at least 48', (tester) async {
    for (final form in NavigationForm.values) {
      await pumpNav(tester, destinations(), form: form);
      for (final item in find.byType(AdaptivePressable).evaluate()) {
        final size = item.size!;
        expect(size.width, greaterThanOrEqualTo(48), reason: form.name);
        expect(size.height, greaterThanOrEqualTo(48), reason: form.name);
      }
    }
  });

  testWidgets('selecting the selected item reports it', (tester) async {
    final picked = <int>[];
    await pumpNav(
      tester,
      destinations(),
      form: NavigationForm.topBar,
      size: const Size(1100, 800),
      selected: 1,
      onSelected: picked.add,
    );
    await tester.tap(find.text('المنشآت'));
    await tester.pumpAndSettle();
    expect(picked, [1]);
  });
}
