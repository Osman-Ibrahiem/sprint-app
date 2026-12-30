import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:sprint/core/adaptive/adaptive_pressable.dart';
import 'package:sprint/core/widgets/design_system.dart';

import '../../helpers/no_truncation.dart';
import '../../helpers/widget_harness.dart';
import 'widget_samples.dart';

/// Decision H2: every design-system component at text scale 1.0, 2.0 and 3.0,
/// Arabic and English, Light and Dark, on a phone and a tablet width: nothing
/// overflows, nothing is cut with an ellipsis, every target is 48 or more.
void main() {
  setUpAll(loadSprintFonts);

  final samples = <String, Widget>{
    ...plainWidgets(),
    'SprintBanner': const SprintBanner(
      tone: SprintBannerTone.danger,
      text: 'الحجز اتلغى من الإدارة والفلوس هترجع على نفس وسيلة الدفع',
    ),
    'SprintFilterChip': SprintFilterChip(
      label: 'كلية التربية الرياضية',
      selected: true,
      icon: PhosphorIconsRegular.swimmingPool,
      onTap: () {},
    ),
    'ListRow': RowCard.list(
      children: [
        ListRow(
          title: 'مريم عادل عبد الرحمن',
          subtitle: 'عضو تدريس · كلية التربية الرياضية',
          note: 'مستني من 3 ساعات',
          onTap: () {},
        ),
      ],
    ),
    'SettingsRow': SettingsRow(
      icon: PhosphorIconsRegular.bell,
      label: 'إشعارات الحجوزات والتذكيرات',
      value: 'العربية',
      onTap: () {},
    ),
    'BookingCard': BookingCard.coming(
      place: PlaceLook.pool,
      name: 'حمام السباحة الأولمبي',
      time: '6:00 – 8:00 م',
      note: 'حارة 2 · مع كابتن أحمد سالم',
      day: const BookingCardDay(
        name: 'النهارده',
        number: '12',
        month: 'نوفمبر',
        soon: true,
      ),
      semanticLabel: 'حجز',
      onTap: () {},
    ),
    'BookingCard, over': BookingCard.over(
      place: PlaceLook.hall,
      name: 'الصالة المغطاة',
      date: 'الخميس 12 نوفمبر',
      time: '6:00 – 8:00 م',
      end: const BookingCardEnd(
        word: 'انتهت المهلة',
        attended: false,
        note: 'ما اتدفعش',
      ),
      semanticLabel: 'حجز',
      onTap: () {},
    ),
    'NotificationCard': NotificationCard(
      icon: PhosphorIconsRegular.checkCircle,
      tone: NotificationTone.success,
      title: 'تم تأكيد حجزك في حمام السباحة',
      body: 'الخميس 12 نوفمبر الساعة 6:00 م',
      time: '4:00 م',
      unread: true,
      onTap: () {},
    ),
    'SegmentedControl': SegmentedControl(
      labels: const ['الجاية', 'اللي فاتت'],
      selected: 0,
      onChanged: (_) {},
    ),
    'SprintCodeField': const SprintCodeField(label: 'كود التأكيد'),
    'SprintRadio': SprintRadio(selected: true, label: 'خيار', onChanged: () {}),
    'SprintCheckbox': SprintCheckbox(
      selected: true,
      label: 'خيار',
      onChanged: (_) {},
    ),
    'StatTile empty': const StatTile.empty(label: 'نسبة الإشغال'),
    'Avatar': const Avatar(name: 'سارة محمود'),
  };
  for (final MapEntry(key: name, value: widget) in samples.entries) {
    for (final lang in ['ar', 'en']) {
      for (final dark in [false, true]) {
        for (final scale in [1.0, 2.0, 3.0]) {
          for (final width in [320.0, 700.0]) {
            testWidgets('$name $lang ${dark ? 'dark' : 'light'} x$scale '
                '$width', (tester) async {
              await pumpWidgetUnderAndSettle(
                tester,
                SizedBox(
                  width: width,
                  height: name == 'AppNavigation' ? 120 : null,
                  child: widget,
                ),
                locale: Locale(lang),
                dark: dark,
                textScale: scale,
                size: Size(width, 1800),
              );
              expect(tester.takeException(), isNull);
              expectNoTruncation(tester, reason: name);
              for (final p in find.byType(AdaptivePressable).evaluate()) {
                final size = p.size!;
                expect(size.width, greaterThanOrEqualTo(47.9), reason: name);
                expect(size.height, greaterThanOrEqualTo(47.9), reason: name);
              }
            });
          }
        }
      }
    }
  }
}
