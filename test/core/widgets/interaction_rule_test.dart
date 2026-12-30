import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sprint/core/adaptive/adaptive_pressable.dart';
import 'package:sprint/core/adaptive/platform.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:sprint/core/widgets/design_system.dart';

import '../../helpers/widget_harness.dart';

/// Decision X1: every interactive family changes on hover (surface-sunken on
/// a plain ground, a tinted step on a tinted fill) and shows the focus ring on
/// keyboard focus.
void main() {
  /// Families that paint their own fill (the row's container) are read there.
  Color? ownFill(WidgetTester tester, Finder within) {
    final c = tester.widget<Container>(
      find.descendant(of: within, matching: find.byType(Container)).first,
    );
    return (c.decoration as BoxDecoration?)?.color;
  }

  /// A facility card is its photo: hover lays a light veil over it.
  Color? veil(WidgetTester tester, Finder within) => tester
      .widget<ColoredBox>(
        find.descendant(
          of: within,
          matching: find.byKey(FacilityCard.veilKey),
        ),
      )
      .color;

  Color? fill(WidgetTester tester, Finder within) =>
      (tester
                  .widget<DecoratedBox>(
                    find
                        .descendant(
                          of: within,
                          matching: find.byKey(AdaptivePressable.surfaceKey),
                        )
                        .first,
                  )
                  .decoration
              as BoxDecoration)
          .color;

  const navItems = [
    NavDestination(
      label: 'الرئيسية',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home,
    ),
    NavDestination(
      label: 'حجوزاتي',
      icon: Icons.confirmation_number_outlined,
      selectedIcon: Icons.confirmation_number,
    ),
  ];

  final families = <String, Widget Function()>{
    'filter chip, unselected': () =>
        SprintFilterChip(label: 'سباحة', selected: false, onTap: () {}),
    'filter chip, selected': () =>
        SprintFilterChip(label: 'سباحة', selected: true, onTap: () {}),
    'day item': () => SizedBox(
      width: 400,
      child: DayStrip(
        days: [
          for (var i = 0; i < 3; i++)
            DayStripDay(
              date: DateTime(2026, 11, 14 + i),
              hasAvailability: true,
            ),
        ],
        today: DateTime(2026, 11, 14),
        selected: DateTime(2026, 11, 14),
        onSelected: (_) {},
      ),
    ),
    'settings row': () => Column(
      children: [
        SettingsRow(icon: PhosphorIconsRegular.globe, label: 'اللغة', value: 'العربية', onTap: () {}),
        SettingsRow(icon: PhosphorIconsRegular.globe, label: 'المظهر', value: 'فاتح', onTap: () {}),
      ],
    ),
    'list row': () => RowCard.list(
      children: [
        ListRow(title: 'منى سالم', subtitle: 'طالبة', onTap: () {}),
        ListRow(title: 'عمر خالد', subtitle: 'طالب', onTap: () {}),
      ],
    ),
    'booking row': () => BookingRow(
      status: SprintStatus.confirmed,
      facilityName: 'حمام السباحة',
      notes: 'حارة 2',
      dateLabel: 'الخميس 12 نوفمبر',
      isToday: false,
      code: 'SP-1042',
      action: 'عرض التذكرة',
      semanticLabel: 'حجز حمام السباحة',
      onTap: () {},
    ),
    'notification card': () => NotificationCard(
      icon: PhosphorIconsRegular.checkCircle,
      tone: NotificationTone.success,
      title: 'تم تأكيد حجزك',
      body: 'حمام السباحة',
      time: '4:00 م',
      unread: false,
      onTap: () {},
    ),
    'facility card': () => FacilityCard(
      kind: FacilityKind.paid,
      name: 'حمام السباحة',
      owningUnit: 'كلية التربية الرياضية',
      place: PlaceLook.pool,
      price: const FacilityPrice(amount: '120 ج.م'),
      onTap: () {},
    ),
    'segmented control': () => SegmentedControl(
      labels: const ['الجاية', 'اللي فاتت'],
      selected: 0,
      onChanged: (_) {},
    ),
    'tab bar item': () => SizedBox(
      width: 400,
      child: AppNavigation(
        destinations: navItems,
        selected: 0,
        onSelected: (_) {},
        form: NavigationForm.tabBar,
      ),
    ),
    'top bar item': () => SizedBox(
      width: 400,
      child: AppNavigation(
        destinations: navItems,
        selected: 0,
        onSelected: (_) {},
        form: NavigationForm.topBar,
      ),
    ),
    'menu row': () => SprintMenu<String>(
      label: 'اللغة',
      options: const [
        SprintMenuOption(value: 'a', label: 'العربية', selected: true),
        SprintMenuOption(value: 'b', label: 'English'),
      ],
      onSelected: (_) {},
    ),
  };

  for (final MapEntry(key: name, value: build) in families.entries) {
    testWidgets('$name: hover differs from resting and focus draws the ring', (
      tester,
    ) async {
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
      await pumpWidgetUnderAndSettle(
        tester,
        build(),
        style: AdaptiveStyle.desktop,
      );
      // The last pressable of the family (an unselected one where it matters).
      final target = find.byType(AdaptivePressable).last;
      // The words of the top bar scroll in a narrow box.
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      final read = switch (name) {
        'booking row' => ownFill,
        'facility card' => veil,
        _ => fill,
      };
      final resting = read(tester, target);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(target));
      await tester.pumpAndSettle();
      expect(read(tester, target), isNot(resting));
      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle();
      // Keyboard focus: Tab reaches the family and the ring shows.
      for (var i = 0; i < 4; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        if (find
            .byKey(const ValueKey('focus-ring-visible'))
            .evaluate()
            .isNotEmpty) {
          break;
        }
      }
      expect(find.byKey(const ValueKey('focus-ring-visible')), findsWidgets);
    });
  }
}
