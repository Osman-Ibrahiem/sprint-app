import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sprint/core/adaptive/adaptive_pressable.dart';
import 'package:sprint/core/tokens/sprint_colors.g.dart';
import 'package:sprint/core/tokens/sprint_extras.dart';
import 'package:sprint/core/tokens/sprint_size.g.dart';
import 'package:sprint/core/tokens/sprint_spacing.g.dart';
import 'package:sprint/core/widgets/day_strip/day_strip.dart';
import 'package:sprint/core/widgets/day_strip/day_strip_day.dart';

import '../../helpers/no_truncation.dart';
import '../../helpers/widget_harness.dart';

void main() {
  setUpAll(loadSprintFonts);

  final today = DateTime(2026, 11, 14);
  List<DayStripDay> week({bool firstHasRoom = true, bool lastClosed = false}) =>
      [
        for (var i = 0; i < 7; i++)
          DayStripDay(
            date: DateTime(2026, 11, 14 + i),
            hasAvailability: i == 0 ? firstHasRoom : i != 2,
            isClosed: lastClosed && i == 6,
          ),
      ];

  Future<void> pump(
    WidgetTester tester,
    List<DayStripDay> days, {
    DateTime? selected,
    Size size = const Size(800, 900),
    Locale locale = const Locale('ar'),
    double textScale = 1,
    int lockedDays = 0,
  }) => pumpWidgetUnderAndSettle(
    tester,
    DayStrip(
      days: days,
      today: today,
      selected: selected,
      lockedDays: lockedDays,
      onSelected: (_) {},
    ),
    size: size,
    locale: locale,
    textScale: textScale,
  );

  test(
    'defaultSelection: the first day with room, else the first open day',
    () {
      expect(DayStrip.defaultSelection(week())!.date, DateTime(2026, 11, 14));

      final noRoom = [
        for (final d in week())
          DayStripDay(date: d.date, hasAvailability: false),
      ];
      expect(DayStrip.defaultSelection(noRoom)!.date, DateTime(2026, 11, 14));

      final closedFirst = [
        DayStripDay(date: today, hasAvailability: false, isClosed: true),
        DayStripDay(date: DateTime(2026, 11, 15), hasAvailability: true),
      ];
      expect(
        DayStrip.defaultSelection(closedFirst)!.date,
        DateTime(2026, 11, 15),
      );
    },
  );

  testWidgets('shows exactly the supplied days, today first and named '
      '"النهارده"', (tester) async {
    await pump(tester, week().take(3).toList());
    expect(find.text('النهارده'), findsOneWidget);
    // Wide enough: the full dialect names (decision 18 day names).
    expect(find.text('الأحد'), findsOneWidget);
    expect(find.text('الاتنين'), findsOneWidget);
    expect(find.text('التلات'), findsNothing);
    // Today is on the start side: right in Arabic.
    expect(
      tester.getCenter(find.text('النهارده')).dx,
      greaterThan(tester.getCenter(find.text('الاتنين')).dx),
    );
  });

  testWidgets('English puts today on the left', (tester) async {
    await pump(tester, week().take(3).toList(), locale: const Locale('en'));
    expect(find.text('Today'), findsOneWidget);
    expect(
      tester.getCenter(find.text('Today')).dx,
      lessThan(tester.getCenter(find.text('Monday')).dx),
    );
  });

  group('v2 day item (decision 18)', () {
    final sat = DateTime(2026, 11, 14); // today
    final sun = DateTime(2026, 11, 15);

    BoxDecoration circle(WidgetTester tester, DateTime d) =>
        tester
                .widget<DecoratedBox>(
                  find.descendant(
                    of: find.byKey(DayStrip.circleKey(d)),
                    matching: find.byType(DecoratedBox),
                  ),
                )
                .decoration
            as BoxDecoration;

    Color? tail(WidgetTester tester, DateTime d) =>
        (tester
                    .widget<DecoratedBox>(
                      find
                          .ancestor(
                            of: find.byKey(DayStrip.itemKey(d)),
                            matching: find.byKey(AdaptivePressable.surfaceKey),
                          )
                          .first,
                    )
                    .decoration
                as BoxDecoration)
            .color;

    for (final dark in [false, true]) {
      final colors = dark ? SprintColors.dark : SprintColors.light;
      final theme = dark ? 'dark' : 'light';

      testWidgets('selected: selected tail, on-selected circle, selected number, '
          'on-selected name ($theme)', (tester) async {
        await pumpWidgetUnderAndSettle(
          tester,
          DayStrip(
            days: week(),
            today: today,
            selected: sun,
            onSelected: (_) {},
          ),
          size: const Size(800, 900),
          dark: dark,
        );
        expect(tail(tester, sun), colors.selected);
        expect(circle(tester, sun).color, colors.onSelected);
        expect(
          tester.widget<Text>(find.text('15')).style!.color,
          colors.selected,
        );
        expect(
          tester.widget<Text>(find.byKey(DayStrip.nameKey(sun))).style!.color,
          colors.onSelected,
        );
        // An unselected day has no tail.
        expect(tail(tester, DateTime(2026, 11, 16)), isNull);
      });

      testWidgets('today looks like any other day until it is chosen: a '
          'day-ring edge and a muted name ($theme)', (tester) async {
        await pumpWidgetUnderAndSettle(
          tester,
          DayStrip(
            days: week(),
            today: today,
            selected: sun,
            onSelected: (_) {},
          ),
          size: const Size(800, 900),
          dark: dark,
        );
        for (final d in [sat, DateTime(2026, 11, 16)]) {
          final ring = circle(tester, d).border! as Border;
          expect(ring.top.color, colors.dayRing);
          expect(ring.top.width, SprintExtras.dayRingWidth);
          expect(circle(tester, d).color, isNull);
          expect(
            tester.widget<Text>(find.byKey(DayStrip.nameKey(d))).style!.color,
            colors.inkMuted,
          );
        }
      });

      testWidgets('closed: dashed circle, ink-muted text (X5) ($theme)', (
        tester,
      ) async {
        final closed = DateTime(2026, 11, 20);
        await pumpWidgetUnderAndSettle(
          tester,
          DayStrip(
            days: week(lastClosed: true),
            today: today,
            onSelected: (_) {},
          ),
          size: const Size(800, 900),
          dark: dark,
        );
        expect(
          find.descendant(
            of: find.byKey(DayStrip.circleKey(closed)),
            matching: find.byWidgetPredicate(
              (w) => w is CustomPaint && w.foregroundPainter != null,
            ),
          ),
          findsOneWidget,
        );
        expect(circle(tester, closed).border, isNull);
        expect(
          tester.widget<Text>(find.text('20')).style!.color,
          colors.inkMuted,
        );
        expect(
          tester
              .widget<Text>(find.byKey(DayStrip.nameKey(closed)))
              .style!
              .color,
          colors.inkMuted,
        );
      });
    }

    testWidgets('the capsule is day-width by day-height at 100% text in a 48 '
        'slot at least, the circle day-circle', (tester) async {
      await pump(tester, week(), size: const Size(390, 800));
      for (final d in week()) {
        final item = tester.getSize(find.byKey(DayStrip.itemKey(d.date)));
        expect(item.height, SprintSize.dayHeight);
        expect(item.width, greaterThanOrEqualTo(SprintSize.dayWidth));
        final slot = tester.getSize(find.byKey(DayStrip.slotKey(d.date)));
        expect(slot.width, greaterThanOrEqualTo(SprintExtras.dayItemMinWidth));
        expect(
          tester.getSize(find.byKey(DayStrip.circleKey(d.date))),
          const Size.square(SprintSize.dayCircle),
        );
      }
      expect(SprintExtras.dayItemMinWidth, SprintSize.controlHeight);
      // Large text: it grows instead of clipping.
      await pump(tester, week(), size: const Size(390, 800), textScale: 2);
      expect(
        tester.getSize(find.byKey(DayStrip.itemKey(sat))).height,
        greaterThan(SprintSize.dayHeight),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('every day is a 48 target at least', (tester) async {
      await pump(tester, week());
      for (final d in week()) {
        final item = tester.getSize(
          find
              .ancestor(
                of: find.byKey(DayStrip.itemKey(d.date)),
                matching: find.byType(AdaptivePressable),
              )
              .first,
        );
        expect(item.width, greaterThanOrEqualTo(48));
        expect(item.height, greaterThanOrEqualTo(48));
      }
    });

    testWidgets('at 200% the number scales fully and the circle grows; the '
        'name stops at 1.3 and keeps space-1 each side in the capsule', (
      tester,
    ) async {
      // "الأربعاء" is the longest name: pick that Wednesday.
      final wed = DateTime(2026, 11, 18);
      await pump(
        tester,
        week(),
        selected: wed,
        size: const Size(390, 800),
        textScale: 2,
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byKey(DayStrip.circleKey(wed))).width,
        greaterThan(SprintSize.dayCircle),
      );
      final nameScale = MediaQuery.textScalerOf(
        tester.element(find.byKey(DayStrip.nameKey(wed))),
      ).scale(10);
      expect(nameScale, closeTo(10 * SprintExtras.navLabelMaxTextScale, 0.001));
      final numberScale = MediaQuery.textScalerOf(
        tester.element(find.text('18')),
      ).scale(10);
      expect(numberScale, closeTo(20, 0.001));

      final tailRect = tester.getRect(
        find
            .ancestor(
              of: find.byKey(DayStrip.itemKey(wed)),
              matching: find.byKey(AdaptivePressable.surfaceKey),
            )
            .first,
      );
      final nameRect = tester.getRect(find.byKey(DayStrip.nameKey(wed)));
      expect(
        nameRect.left - tailRect.left,
        greaterThanOrEqualTo(SprintSpacing.space1),
      );
      expect(
        tailRect.right - nameRect.right,
        greaterThanOrEqualTo(SprintSpacing.space1),
      );
    });
  });

  testWidgets('200%: circle 52 (line + space-1 each side), capsule 60 '
      'around it, item about 89 high', (tester) async {
    final sun = DateTime(2026, 11, 15);
    await pump(
      tester,
      week(),
      selected: sun,
      size: const Size(390, 800),
      textScale: 2,
    );
    expect(
      tester.getSize(find.byKey(DayStrip.circleKey(sun))),
      const Size.square(52),
    );
    expect(DayStrip.minItemWidth(const TextScaler.linear(2)), closeTo(60, 1e-6));
    final item = tester.getSize(find.byKey(DayStrip.itemKey(sun)));
    expect(item.width, closeTo(60, 0.01));
    expect(item.height, closeTo(4 + 52 + 4 + 16 * 1.3 + 8, 0.5));
  });

  testWidgets('358, seven days: every day shows its full name (ar)', (
    tester,
  ) async {
    await pump(tester, week(), size: const Size(358, 800));
    for (final name in [
      'النهارده',
      'الأحد',
      'الاتنين',
      'التلات',
      'الأربعاء',
      'الخميس',
      'الجمعة',
    ]) {
      expect(find.text(name), findsOneWidget, reason: name);
    }
  });

  for (final (lang, room, noRoom, available) in [
    ('ar', 'فيه أماكن', 'مفيش أماكن', 'متاح'),
    ('en', 'Places available', 'No places available', ', Available'),
  ]) {
    testWidgets('a day with no places is never spoken as available ($lang)', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      // Seven days: the first (today) and the third have no places.
      await pump(tester, week(firstHasRoom: false), locale: Locale(lang));
      expect(find.bySemanticsLabel(RegExp('$noRoom\$')), findsNWidgets(2));
      expect(find.bySemanticsLabel(RegExp('[،,] $room\$')), findsNWidgets(5));
      expect(find.bySemanticsLabel(RegExp('$available\$')), findsNothing);
      handle.dispose();
    });
  }

  testWidgets('a closed day is not pressable and is spoken "مقفول"', (
    tester,
  ) async {
    var picks = 0;
    await pumpWidgetUnderAndSettle(
      tester,
      DayStrip(
        days: week(lastClosed: true),
        today: today,
        onSelected: (_) => picks++,
      ),
      size: const Size(800, 900),
    );
    expect(find.text('مقفول'), findsNothing);
    await tester.tap(find.text('الجمعة'));
    await tester.pumpAndSettle();
    expect(picks, 0);

    final handle = tester.ensureSemantics();
    expect(find.bySemanticsLabel(RegExp('مقفول')), findsOneWidget);
    handle.dispose();
  });

  testWidgets('a window too long for the width scrolls horizontally and '
      'reveals a selected day out of view', (tester) async {
    final fortnight = [
      for (var i = 0; i < 14; i++)
        DayStripDay(date: DateTime(2026, 11, 14 + i), hasAvailability: true),
    ];
    final last = DateTime(2026, 11, 27);
    await pump(tester, fortnight, selected: last, size: const Size(400, 800));
    final scroll = tester.widget<SingleChildScrollView>(
      find.descendant(
        of: find.byType(DayStrip),
        matching: find.byType(SingleChildScrollView),
      ),
    );
    expect(scroll.scrollDirection, Axis.horizontal);
    final strip = tester.getRect(find.byType(DayStrip));
    final selected = tester.getRect(find.byKey(DayStrip.slotKey(last)));
    expect(strip.intersect(selected).width, closeTo(selected.width, 0.01));
  });

  group('compact week: side by side when all fit, else whole days plus half of '
      'the next (decisions 18 scroll cue, 18 compact week)', () {
    List<DayStripDay> days(int n) => [
      for (var i = 0; i < n; i++)
        DayStripDay(date: DateTime(2026, 11, 14 + i), hasAvailability: true),
    ];

    test('the rule, gap 0 and minimum 48: 7 days at 358 spread to about '
        '51; 14 days show six and a half of about 55', () {
      expect(SprintExtras.dayStripGap, 0);
      expect(
        DayStrip.itemWidthFor(availableWidth: 358, count: 7, minWidth: 48),
        closeTo(358 / 7, 1e-9),
      );
      expect(
        DayStrip.itemWidthFor(availableWidth: 358, count: 14, minWidth: 48),
        closeTo(358 / 6.5, 1e-9),
      );
    });

    for (final n in [7, 14]) {
      for (final width in [320.0, 358.0, 412.0, 600.0, 840.0, 1200.0]) {
        for (final scale in [1.0, 2.0]) {
          for (final locale in const [Locale('ar'), Locale('en')]) {
            final rtl = locale.languageCode == 'ar';
            testWidgets('$n days, $width x$scale ${locale.languageCode}', (
              tester,
            ) async {
              await pump(
                tester,
                days(n),
                size: Size(width, 800),
                textScale: scale,
                locale: locale,
              );
              expect(tester.takeException(), isNull);
              expectNoTruncation(tester);
              final strip = tester.getRect(find.byType(DayStrip));
              final slots = [
                for (final d in days(n))
                  tester.getRect(find.byKey(DayStrip.slotKey(d.date))),
              ];
              double visible(Rect r) {
                final cut = r.intersect(strip);
                return cut.width <= 0 ? 0 : cut.width / r.width;
              }

              // Every day is a tap target of 48 at least.
              for (final r in slots) {
                expect(
                  r.width,
                  greaterThanOrEqualTo(SprintExtras.dayItemMinWidth),
                );
              }
              // Today is whole and at the start (right in Arabic).
              expect(visible(slots.first), closeTo(1, 1e-6));
              if (rtl) {
                expect(slots.first.right, closeTo(strip.right, 0.01));
              } else {
                expect(slots.first.left, closeTo(strip.left, 0.01));
              }

              final minWidth = DayStrip.minItemWidth(TextScaler.linear(scale));
              final allFit = n * minWidth <= width;
              if (allFit) {
                // Side by side from the start: no scroll, nothing cut, and
                // never wider than dayItemMaxWidth.
                for (final r in slots) {
                  expect(visible(r), closeTo(1, 1e-6));
                  expect(
                    r.width,
                    closeTo(
                      math.min(
                        width / n,
                        math.max(minWidth, SprintExtras.dayItemMaxWidth),
                      ),
                      0.01,
                    ),
                  );
                }
              } else {
                final shown = [for (final r in slots) visible(r)];
                final partial = shown.indexWhere((v) => v < 1 - 1e-6);
                expect(partial, greaterThan(0));
                expect(shown[partial], inInclusiveRange(0.4, 0.6));
                for (var i = 0; i < partial; i++) {
                  expect(shown[i], closeTo(1, 1e-6));
                }
                for (var i = partial + 1; i < shown.length; i++) {
                  expect(shown[i], closeTo(0, 1e-6));
                }
              }
            });
          }
        }
      }
    }

    testWidgets('358, 7 days: all seven shown at about 51, no scroll', (
      tester,
    ) async {
      await pump(tester, days(7), size: const Size(358, 800));
      for (final d in days(7)) {
        expect(
          tester.getSize(find.byKey(DayStrip.slotKey(d.date))).width,
          closeTo(358 / 7, 0.01),
        );
      }
      // Nothing to scroll.
      expect(
        find.descendant(
          of: find.byType(DayStrip),
          matching: find.byType(Scrollable),
        ),
        findsNothing,
      );
    });

    testWidgets('a fold keeps the selection and today at the start', (
      tester,
    ) async {
      final sun = DateTime(2026, 11, 15);
      await pump(tester, days(14), selected: sun, size: const Size(840, 800));
      final colors = SprintColors.light;
      Color? tailOf(DateTime d) =>
          (tester
                      .widget<DecoratedBox>(
                        find
                            .ancestor(
                              of: find.byKey(DayStrip.itemKey(d)),
                              matching: find.byKey(
                                AdaptivePressable.surfaceKey,
                              ),
                            )
                            .first,
                      )
                      .decoration
                  as BoxDecoration)
              .color;
      expect(tailOf(sun), colors.selected);
      tester.view.physicalSize = const Size(358, 800);
      await tester.pumpAndSettle();
      expect(tailOf(sun), colors.selected);
      final strip = tester.getRect(find.byType(DayStrip));
      final today = tester.getRect(
        find.byKey(DayStrip.slotKey(DateTime(2026, 11, 14))),
      );
      expect(today.right, closeTo(strip.right, 0.01));
      expect(today.width, closeTo(358 / 6.5, 0.01));
    });
  });

  group('the week that is not open yet', () {
    testWidgets('a wide window shows both weeks side by side', (tester) async {
      await pump(tester, week(), size: const Size(1000, 800), lockedDays: 7);
      expect(find.byType(Scrollable).evaluate().length, 1); // the harness's
      expect(find.text('الحجز لحد 7 أيام من النهارده'), findsOneWidget);
      final panel = tester.getRect(find.byKey(DayStrip.lockedKey));
      final last = tester.getRect(
        find.byKey(DayStrip.slotKey(DateTime(2026, 11, 20))),
      );
      expect(last.left - panel.right, closeTo(SprintExtras.dayLockedGap, 0.01));
      expect(panel.height, SprintSize.dayHeight);
      // 21 to 27 November, with their names.
      for (var d = 21; d <= 27; d++) {
        expect(find.text('$d'), findsOneWidget, reason: '$d');
      }
    });

    testWidgets('a phone shows the open week whole and a sliver of the next '
        'one, which scrolls', (tester) async {
      await pump(tester, week(), size: const Size(358, 800), lockedDays: 7);
      final strip = tester.getRect(find.byType(DayStrip));
      for (final d in week()) {
        final slot = tester.getRect(find.byKey(DayStrip.slotKey(d.date)));
        expect(strip.intersect(slot).width, closeTo(slot.width, 0.01));
        expect(slot.width, greaterThanOrEqualTo(48));
      }
      final panel = tester.getRect(find.byKey(DayStrip.lockedKey));
      expect(strip.intersect(panel).width, greaterThan(0));
      expect(strip.intersect(panel).width, lessThan(48));
      await tester.drag(find.byType(DayStrip), const Offset(400, 0));
      await tester.pumpAndSettle();
      expect(
        tester.getRect(find.byKey(DayStrip.lockedKey)).left,
        closeTo(strip.left, 0.01),
      );
    });

    testWidgets('its days are not buttons, and are spoken as not open', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pump(tester, week(), size: const Size(1000, 800), lockedDays: 7);
      expect(find.byType(AdaptivePressable), findsNWidgets(7));
      expect(
        find.bySemanticsLabel(RegExp(r'^يوم \S+ 2\d، لسه ما فتحش$')),
        findsNWidgets(7),
      );
      handle.dispose();
    });

    for (final scale in componentScales) {
      for (final lang in ['ar', 'en']) {
        testWidgets('nothing is cut short, $lang x$scale', (tester) async {
          await pump(
            tester,
            week(),
            size: const Size(390, 800),
            lockedDays: 7,
            textScale: scale,
            locale: Locale(lang),
          );
          expect(tester.takeException(), isNull);
          expectNoTruncation(tester);
        });
      }
    }
  });

  testWidgets('arrow keys move focus between days', (tester) async {
    await pump(tester, week());
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    final first = FocusManager.instance.primaryFocus?.debugLabel;
    expect(first, 'day-0');
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pumpAndSettle();
    // In Arabic the left arrow moves to the next day in reading order.
    expect(FocusManager.instance.primaryFocus?.debugLabel, 'day-1');
  });

  testWidgets('a one-day window and a thirty-day window both build', (
    tester,
  ) async {
    await pump(tester, [week().first]);
    expect(find.text('النهارده'), findsOneWidget);

    final month = [
      for (var i = 0; i < 30; i++)
        DayStripDay(date: DateTime(2026, 11, 14 + i), hasAvailability: true),
    ];
    await pump(tester, month, size: const Size(800, 900));
    expect(tester.takeException(), isNull);
  });

  testWidgets('non-consecutive days assert in debug builds', (tester) async {
    final broken = [
      week().first,
      DayStripDay(date: DateTime(2026, 11, 16), hasAvailability: true),
    ];
    await pump(tester, broken);
    expect(tester.takeException(), isA<AssertionError>());
  });

  testWidgets('200% text does not overflow', (tester) async {
    await pump(tester, week(), size: const Size(400, 800), textScale: 2);
    expect(tester.takeException(), isNull);
  });
}
