import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sprint/app/router/routes.dart';
import 'package:sprint/core/providers/session_provider.dart';
import 'package:sprint/core/seed/seed_ids.dart';
import 'package:sprint/core/time/clock_provider.dart';
import 'package:sprint/core/widgets/toast/sprint_toast.dart';
import 'package:sprint/features/booking/domain/schedule_selection.dart';
import 'package:sprint/features/booking/presentation/summary/booking_summary_screen.dart';

import '../../../helpers/pump_app.dart';
import 'schedule_harness.dart';

/// Decision X4: a toast is fully visible above the sticky booking summary bar
/// on compact, not hidden behind it.
void main() {
  testWidgets('the toast sits above the summary bar at compact width', (
    tester,
  ) async {
    await pumpSprintApp(
      tester,
      size: const Size(390, 800),
      overrides: [appClockProvider.overrideWithValue(clockAt(satMorning))],
    );
    await containerOf(tester)
        .read(sessionProvider.notifier)
        .actAs(SeedIds.bookerExternal);
    await tester.pumpAndSettle();
    routerOf(tester).go(
      AppPaths.bookingSummary(
        SeedIds.futsalFacility,
        ScheduleSelection(
          day: DateTime(2026, 11, 15),
          unitId: SeedIds.futsal2,
          startMinutes: 18 * 60,
          endMinutes: 19 * 60,
        ),
        shown: 300,
      ),
    );
    await tester.pumpAndSettle();
    final action = find.byKey(BookingSummaryScreen.actionKey);
    expect(action, findsOneWidget);
    showSprintToast(
      tester.element(action),
      message: 'اتنسخ الكود',
      tone: SprintToastTone.success,
    );
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    final toast = tester.getRect(find.byKey(SprintToast.toastKey));
    final bar = tester.getRect(action);
    // The whole toast is above the action's bar, and on screen.
    expect(toast.bottom, lessThanOrEqualTo(bar.top));
    expect(toast.top, greaterThanOrEqualTo(0));
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });
}
