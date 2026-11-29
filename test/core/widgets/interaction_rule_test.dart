import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sprint/core/adaptive/adaptive_pressable.dart';
import 'package:sprint/core/adaptive/platform.dart';
import 'package:sprint/core/widgets/day_strip/day_strip.dart';
import 'package:sprint/core/widgets/day_strip/day_strip_day.dart';
import 'package:sprint/core/widgets/filter_chip/sprint_filter_chip.dart';
import 'package:sprint/core/widgets/popover/popover.dart';

import '../../helpers/widget_harness.dart';

/// Decision X1: every interactive family changes on hover (surface-sunken on
/// a plain ground, a tinted step on a tinted fill) and shows the focus ring on
/// keyboard focus.
void main() {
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
    'popover row': () => SprintPopover<String>(
      options: const [
        PopoverOption(value: 'a', label: 'العربية', selected: true),
        PopoverOption(value: 'b', label: 'English'),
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
      final resting = fill(tester, target);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(target));
      await tester.pumpAndSettle();
      expect(fill(tester, target), isNot(resting));
      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle();
      // Keyboard focus: Tab reaches the family and the ring shows.
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('focus-ring-visible')), findsWidgets);
    });
  }
}
