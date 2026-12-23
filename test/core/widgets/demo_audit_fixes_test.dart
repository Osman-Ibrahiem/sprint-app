import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:sprint/core/adaptive/adaptive_pressable.dart';
import 'package:sprint/core/tokens/sprint_colors.g.dart';
import 'package:sprint/core/widgets/booking_row/booking_row.dart';
import 'package:sprint/core/widgets/day_strip/day_strip.dart';
import 'package:sprint/core/widgets/day_strip/day_strip_day.dart';
import 'package:sprint/core/widgets/facility_card/facility_card.dart';
import 'package:sprint/core/widgets/settings_row/settings_row.dart';
import 'package:sprint/core/widgets/sprint_text_field/sprint_text_field.dart';
import 'package:sprint/core/widgets/status_badge/sprint_status.dart';

import '../../helpers/no_truncation.dart';
import '../../helpers/widget_harness.dart';

/// Regressions found by walking the demo link end to end (2026-12-23).
void main() {
  setUpAll(loadSprintFonts);

  int lines(WidgetTester tester, Finder text) {
    final box = tester.renderObject<RenderBox>(text);
    final style = tester.widget<Text>(text).style!;
    return (box.size.height / (style.fontSize! * style.height!)).round();
  }

  testWidgets('search: the first tap focuses and typing works at once, though '
      '"إلغاء" appears on focus', (tester) async {
    final controller = TextEditingController();
    final focus = FocusNode();
    addTearDown(controller.dispose);
    addTearDown(focus.dispose);
    await pumpWidgetUnder(
      tester,
      ListenableBuilder(
        listenable: focus,
        builder: (context, _) => SprintTextField(
          label: 'البحث',
          type: SprintTextFieldType.search,
          controller: controller,
          focusNode: focus,
          cancelLabel: focus.hasFocus ? 'إلغاء' : null,
          onCancel: () {},
        ),
      ),
    );
    final before = tester.state(find.byType(EditableText));
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(find.byKey(SprintTextField.cancelKey), findsOneWidget);
    expect(tester.state(find.byType(EditableText)), same(before));
    // Typed through the open connection, without focusing again.
    tester.testTextInput.updateEditingValue(
      const TextEditingValue(text: 'سباحة'),
    );
    await tester.pump();
    expect(controller.text, 'سباحة');
  });

  testWidgets('facility card: the shadow sits behind the surface fill', (
    tester,
  ) async {
    await pumpWidgetUnder(
      tester,
      FacilityCard(
        kind: FacilityKind.paid,
        name: 'حمام السباحة',
        owningUnit: 'كلية التربية الرياضية',
        unitCount: 6,
        tags: const [],
        availability: AvailabilityLevel.plenty,
        price: const FacilityPrice(amount: '120 ج.م'),
        onTap: () {},
      ),
    );
    final shadowed = tester
        .widgetList<DecoratedBox>(
          find.descendant(
            of: find.byType(FacilityCard),
            matching: find.byType(DecoratedBox),
          ),
        )
        .map((d) => d.decoration)
        .whereType<BoxDecoration>()
        .where((d) => d.boxShadow?.isNotEmpty ?? false)
        .toList();
    expect(shadowed, hasLength(1));
    // A shadow without its own fill paints over whatever is under it.
    expect(shadowed.single.color, SprintColors.light.surface);
    expect(find.byKey(AdaptivePressable.surfaceKey), findsOneWidget);
  });

  testWidgets('booking row: the date stays on one line when it fits beside '
      'the badge', (tester) async {
    const date = 'السبت 26 ديسمبر · 6:00 – 7:00 م';
    for (final width in [343.0, 360.0, 420.0]) {
      await pumpWidgetUnder(
        tester,
        SizedBox(
          width: width,
          child: BookingRow(
            status: SprintStatus.confirmed,
            facilityName: 'حمام السباحة الأوليمبي',
            notes: 'حارة 1',
            dateLabel: date,
            isToday: false,
            code: 'SP-1009',
            action: 'عرض التذكرة',
            semanticLabel: 'حجز',
            onTap: () {},
          ),
        ),
        size: const Size(500, 800),
      );
      expect(lines(tester, find.text(date)), 1, reason: 'width $width');
    }
  });

  testWidgets('settings rows: every arrow is on the same end edge', (
    tester,
  ) async {
    for (final locale in const [Locale('ar'), Locale('en')]) {
      await pumpWidgetUnder(
        tester,
        SizedBox(
          width: 343,
          child: Column(
            children: [
              SettingsRow(label: 'البيانات الشخصية', onTap: () {}),
              SettingsRow(label: 'اللغة', value: 'العربية', onTap: () {}),
              SettingsRow(label: 'المظهر', value: 'حسب الجهاز', onTap: () {}),
            ],
          ),
        ),
        locale: locale,
      );
      final arrows = find.byIcon(PhosphorIconsRegular.caretRight);
      expect(arrows, findsNWidgets(3));
      expect(
        {for (var i = 0; i < 3; i++) tester.getCenter(arrows.at(i)).dx},
        hasLength(1),
        reason: '$locale',
      );
    }
  });

  testWidgets('day strip: no name breaks in the narrow panel beside the '
      'facility list', (tester) async {
    final today = DateTime(2026, 12, 23);
    for (final lang in ['ar', 'en']) {
      for (var width = 240.0; width <= 400; width += 4) {
        await pumpWidgetUnder(
          tester,
          SizedBox(
            width: width,
            child: DayStrip(
              days: [
                for (var i = 0; i < 7; i++)
                  DayStripDay(
                    date: DateTime(2026, 12, 23 + i),
                    hasAvailability: true,
                  ),
              ],
              today: today,
              onSelected: (_) {},
            ),
          ),
          size: const Size(500, 800),
          locale: Locale(lang),
        );
        for (var i = 0; i < 7; i++) {
          final name = find.byKey(
            DayStrip.nameKey(DateTime(2026, 12, 23 + i)),
          );
          expect(lines(tester, name), 1, reason: '$lang $width day $i');
        }
      }
    }
  });
}
