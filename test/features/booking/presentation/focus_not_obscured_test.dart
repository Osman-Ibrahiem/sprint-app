import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sprint/core/seed/seed_ids.dart';
import 'package:sprint/core/widgets/slot_chip/slot_chip.dart';
import 'package:sprint/features/booking/domain/schedule_selection.dart';
import 'package:sprint/features/booking/presentation/schedule/selection_bar.dart';

import 'schedule_harness.dart';

/// Decision X9 (WCAG 2.2 Focus Not Obscured): with the booking summary bar
/// showing, a keyboard-focused slot is never under it. The bar sits below the
/// list in a column, so the list never scrolls beneath it.
void main() {
  testWidgets('tabbing through the slots never focuses one under the sticky '
      'summary bar', (tester) async {
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    addTearDown(
      () => FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic,
    );
    await openSchedule(
      tester,
      SeedIds.futsalFacility,
      selection: ScheduleSelection(
        day: DateTime(2026, 11, 15),
        unitId: SeedIds.futsal2,
        startMinutes: 18 * 60,
        endMinutes: 19 * 60,
      ),
      size: const Size(400, 600),
      signInAs: SeedIds.bookerExternal,
    );
    final bar = find.byType(SelectionBar);
    expect(bar, findsOneWidget);
    var chipsFocused = 0;
    for (var i = 0; i < 25; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      final focus = FocusManager.instance.primaryFocus;
      final ctx = focus?.context;
      if (ctx == null) continue;
      final inChip = find
          .ancestor(
            of: find.byWidget(ctx.widget),
            matching: find.byType(SlotChip),
          )
          .evaluate()
          .isNotEmpty;
      final isChip =
          ctx.findAncestorWidgetOfExactType<SlotChip>() != null || inChip;
      if (!isChip) continue;
      chipsFocused++;
      final box = ctx.findRenderObject()! as RenderBox;
      final rect = box.localToGlobal(Offset.zero) & box.size;
      final barRect = tester.getRect(bar);
      expect(rect.overlaps(barRect), isFalse, reason: 'tab $i under the bar');
    }
    expect(chipsFocused, greaterThan(3));
  });
}
