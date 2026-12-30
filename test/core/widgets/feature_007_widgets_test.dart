import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:sprint/core/tokens/sprint_size.g.dart';
import 'package:sprint/core/widgets/avatar/avatar.dart';
import 'package:sprint/core/widgets/banner/banner.dart';
import 'package:sprint/core/widgets/popover/popover.dart';
import 'package:sprint/core/widgets/booking_row/booking_row.dart';
import 'package:sprint/core/widgets/booking_ticket/booking_ticket.dart';
import 'package:sprint/core/widgets/status_badge/status_badge.dart';
import 'package:sprint/core/widgets/notification_bell/notification_bell.dart';
import 'package:sprint/core/widgets/notification_card/notification_card.dart';
import 'package:sprint/core/widgets/segmented_control/segmented_control.dart';
import 'package:sprint/core/widgets/settings_row/settings_row.dart';
import 'package:sprint/core/widgets/sprint_text_field/sprint_text_field.dart';
import 'package:sprint/core/widgets/status_badge/sprint_status.dart';
import 'package:sprint/core/motion/skeleton.dart';

import '../../helpers/widget_harness.dart';

/// T031–T034: the new shared widgets (feature 007 design pack).
void main() {
  group('NotificationBell', () {
    testWidgets('badge hidden at 0 and while loading, capped at 99+', (
      tester,
    ) async {
      Future<void> pump(int? n) =>
          pumpWidgetUnder(tester, NotificationBell(unread: n, onTap: () {}));
      await pump(0);
      expect(find.byKey(NotificationBell.badgeKey), findsNothing);
      await pump(null);
      expect(find.byKey(NotificationBell.badgeKey), findsNothing);
      await pump(7);
      expect(find.text('7'), findsOneWidget);
      await pump(120);
      expect(find.text('99+'), findsOneWidget);
    });

    testWidgets('48 target, Arabic label with the count, taps', (tester) async {
      var taps = 0;
      await pumpWidgetUnder(
        tester,
        NotificationBell(unread: 2, onTap: () => taps++),
      );
      expect(
        tester.getSize(find.byType(NotificationBell)).shortestSide,
        greaterThanOrEqualTo(48),
      );
      expect(find.bySemanticsLabel(RegExp('الإشعارات')), findsWidgets);
      await tester.tap(find.byType(NotificationBell));
      expect(taps, 1);
    });
  });

  group('NotificationCard', () {
    Widget card({bool unread = true, Widget? actions}) => NotificationCard(
      icon: PhosphorIconsRegular.checkCircle,
      tone: NotificationTone.success,
      title: 'تم تأكيد حجزك',
      body: 'حمام السباحة',
      time: '4:00 م',
      unread: unread,
      actions: actions,
      onTap: () {},
    );

    testWidgets('unread shows the dot, read does not', (tester) async {
      await pumpWidgetUnder(tester, card());
      expect(find.byKey(NotificationCard.dotKey), findsOneWidget);
      await pumpWidgetUnder(tester, card(unread: false));
      expect(find.byKey(NotificationCard.dotKey), findsNothing);
    });

    testWidgets('200% text, English and the action slot do not overflow', (
      tester,
    ) async {
      await pumpWidgetUnder(
        tester,
        card(actions: const Text('إلغاء الحجز')),
        textScale: 2,
        locale: const Locale('en'),
        size: const Size(390, 800),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('إلغاء الحجز'), findsOneWidget);
    });
  });

  group('BookingRow', () {
    Widget row({bool selected = false, bool today = false}) => BookingRow(
      status: SprintStatus.confirmed,
      facilityName: 'حمام السباحة الأولمبي',
      notes: 'حارة 2 · مجاني',
      dateLabel: today
          ? 'النهارده · 5:00 – 6:00 م'
          : 'الخميس 12 نوفمبر · 6:00 – 8:00 م',
      isToday: today,
      code: 'SP-1042',
      action: 'عرض التذكرة',
      onTap: () {},
      semanticLabel: 'مؤكد',
      selected: selected,
    );

    testWidgets('selected adds a border without changing the height', (
      tester,
    ) async {
      await pumpWidgetUnder(tester, row());
      final h = tester.getSize(find.byType(BookingRow)).height;
      await pumpWidgetUnder(tester, row(selected: true));
      expect(tester.getSize(find.byType(BookingRow)).height, h);
      expect(find.byKey(BookingRow.selectedKey), findsOneWidget);
    });

    testWidgets('a narrow width wraps the date chip instead of overflowing', (
      tester,
    ) async {
      await pumpWidgetUnder(
        tester,
        SizedBox(width: 252, child: row()),
        textScale: 2,
      );
      expect(tester.takeException(), isNull);
      expect(find.text('SP-1042'), findsOneWidget);
    });

    testWidgets('the status carries a word, not just a colour', (tester) async {
      await pumpWidgetUnder(tester, row(today: true));
      expect(find.text('مؤكد'), findsOneWidget);
    });
  });

  group('SegmentedControl', () {
    Future<void> pumpSegments(
      WidgetTester tester,
      List<String> labels, {
      int selected = 0,
      ValueChanged<int>? onChanged,
      bool dark = false,
      Locale locale = const Locale('ar'),
    }) async {
      var value = selected;
      await pumpWidgetUnderAndSettle(
        tester,
        StatefulBuilder(
          builder: (context, set) => SegmentedControl(
            semanticLabel: 'حجوزاتي',
            labels: labels,
            selected: value,
            onChanged: (v) {
              onChanged?.call(v);
              set(() => value = v);
            },
          ),
        ),
        dark: dark,
        locale: locale,
        reduceMotion: false,
      );
    }

    Rect thumb(WidgetTester t) =>
        t.getRect(find.byKey(SegmentedControl.thumbKey));
    Rect segment(WidgetTester t, int i) =>
        t.getRect(find.byKey(SegmentedControl.segmentKey(i)));

    testWidgets('a 44 thumb, 3 inside a 50 track that is all hit area', (
      tester,
    ) async {
      await pumpSegments(tester, const ['الجاية', 'اللي فاتت']);
      expect(thumb(tester).height, SprintSize.controlHeightSm);
      expect(segment(tester, 0).height, 50);
      expect(segment(tester, 0).width, segment(tester, 1).width);
      expect(thumb(tester), segment(tester, 0).deflate(3));
    });

    testWidgets('the thumb slides to the tapped one, in both directions', (
      tester,
    ) async {
      for (final locale in const [Locale('ar'), Locale('en')]) {
        // A new tree for each language.
        await tester.pumpWidget(const SizedBox());
        await pumpSegments(
          tester,
          const ['أ', 'ب', 'ج'],
          locale: locale,
        );
        await tester.tap(find.byKey(SegmentedControl.segmentKey(2)));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 60));
        expect(thumb(tester).center.dx, isNot(segment(tester, 0).center.dx));
        expect(thumb(tester).center.dx, isNot(segment(tester, 2).center.dx));
        await tester.pumpAndSettle();
        expect(
          thumb(tester).center.dx,
          moreOrLessEquals(segment(tester, 2).center.dx, epsilon: 0.01),
        );
      }
    });

    testWidgets('the arrows move the selection and the focus with it', (
      tester,
    ) async {
      final picked = <int>[];
      await pumpSegments(
        tester,
        const ['أ', 'ب', 'ج'],
        onChanged: picked.add,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      // Arabic: the next one is on the left.
      for (var i = 0; i < 3; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
        await tester.pumpAndSettle();
      }
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(picked, [1, 2, 1]);
    });

    testWidgets('a screen reader meets a named list of tabs', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpSegments(tester, const ['الجاية', 'اللي فاتت']);
      expect(find.bySemanticsLabel('حجوزاتي'), findsOneWidget);
      final open = tester.getSemantics(
        find.byKey(SegmentedControl.segmentKey(0)),
      );
      expect(open.role, SemanticsRole.tab);
      expect(open.flagsCollection.isSelected, Tristate.isTrue);
      handle.dispose();
    });

    testWidgets('the raised one has a shadow in Light only', (tester) async {
      for (final dark in [false, true]) {
        await pumpSegments(
          tester,
          const ['الجاية', 'اللي فاتت'],
          dark: dark,
        );
        final box =
            tester
                    .widget<DecoratedBox>(find.byKey(SegmentedControl.thumbKey))
                    .decoration
                as BoxDecoration;
        expect(box.boxShadow, dark ? isEmpty : isNotEmpty);
      }
    });
  });

  group('SettingsRow and Avatar', () {
    testWidgets('rows are at least 52 high and tap', (tester) async {
      var taps = 0;
      await pumpWidgetUnder(
        tester,
        Column(
          children: [
            SettingsRow(label: 'اللغة', value: 'العربية', onTap: () => taps++),
            SettingsRow(
              label: 'تسجيل الخروج',
              type: SettingsRowType.destructive,
              onTap: () => taps++,
            ),
          ],
        ),
      );
      for (final r in tester.widgetList<SettingsRow>(
        find.byType(SettingsRow),
      )) {
        expect(
          tester.getSize(find.byWidget(r)).height,
          greaterThanOrEqualTo(52),
        );
      }
      await tester.tap(find.text('اللغة'));
      await tester.tap(find.text('تسجيل الخروج'));
      expect(taps, 2);
    });

    testWidgets('avatar: initial without a photo, photo with bytes', (
      tester,
    ) async {
      await pumpWidgetUnder(tester, const Avatar(name: 'منى سالم'));
      expect(find.byKey(Avatar.initialKey), findsOneWidget);
      expect(find.text('م'), findsOneWidget);
      expect(Avatar.initialOf('  '), '?');
      final png = Uint8List.fromList(const [
        0x89,
        0x50,
        0x4E,
        0x47,
        0x0D,
        0x0A,
        0x1A,
        0x0A,
        0x00,
        0x00,
        0x00,
        0x0D,
        0x49,
        0x48,
        0x44,
        0x52,
        0x00,
        0x00,
        0x00,
        0x01,
        0x00,
        0x00,
        0x00,
        0x01,
        0x08,
        0x06,
        0x00,
        0x00,
        0x00,
        0x1F,
        0x15,
        0xC4,
        0x89,
        0x00,
        0x00,
        0x00,
        0x0D,
        0x49,
        0x44,
        0x41,
        0x54,
        0x78,
        0x9C,
        0x63,
        0xF8,
        0xFF,
        0xFF,
        0x3F,
        0x00,
        0x05,
        0xFE,
        0x02,
        0xFE,
        0xA7,
        0x35,
        0x81,
        0x84,
        0x00,
        0x00,
        0x00,
        0x00,
        0x49,
        0x45,
        0x4E,
        0x44,
        0xAE,
        0x42,
        0x60,
        0x82,
      ]);
      await pumpWidgetUnder(tester, Avatar(name: 'منى', photo: png, size: 48));
      expect(find.byKey(Avatar.photoKey), findsOneWidget);
    });
  });

  group('SprintBanner', () {
    testWidgets('every tone shows its text and its own icon (decision U4)', (
      tester,
    ) async {
      const icons = {
        SprintBannerTone.success: PhosphorIconsRegular.checkCircle,
        SprintBannerTone.danger: PhosphorIconsRegular.xCircle,
        SprintBannerTone.info: PhosphorIconsRegular.info,
        SprintBannerTone.neutral: PhosphorIconsRegular.info,
        SprintBannerTone.hold: PhosphorIconsRegular.hourglass,
      };
      expect(icons.keys.toSet(), SprintBannerTone.values.toSet());
      for (final tone in SprintBannerTone.values) {
        await pumpWidgetUnder(
          tester,
          SprintBanner(tone: tone, text: 'الحجز اتلغى'),
        );
        expect(find.text('الحجز اتلغى'), findsOneWidget, reason: '$tone');
        expect(find.byIcon(icons[tone]!), findsOneWidget, reason: '$tone');
        expect(
          tester.getSize(find.byKey(SprintBanner.bannerKey)).height,
          greaterThanOrEqualTo(48),
        );
      }
    });

    for (final locale in const [Locale('ar'), Locale('en')]) {
      testWidgets('the icon is at the start, the action at the end '
          '(${locale.languageCode}, X12)', (tester) async {
        await pumpWidgetUnder(
          tester,
          SprintBanner(
            tone: SprintBannerTone.danger,
            text: 'الحجز اتلغى',
            trailing: const SizedBox(key: Key('act'), width: 48, height: 48),
          ),
          locale: locale,
        );
        final icon = tester.getCenter(find.byType(Icon)).dx;
        final text = tester.getCenter(find.text('الحجز اتلغى')).dx;
        final action = tester.getCenter(find.byKey(const Key('act'))).dx;
        if (locale.languageCode == 'ar') {
          expect(icon, greaterThan(text));
          expect(action, lessThan(text));
        } else {
          expect(icon, lessThan(text));
          expect(action, greaterThan(text));
        }
      });
    }

    testWidgets('a long text wraps at 200% without overflow', (tester) async {
      await pumpWidgetUnder(
        tester,
        const SprintBanner(
          tone: SprintBannerTone.info,
          text: 'هتقدر تلغي الحجز لحد ساعتين قبل الميعاد ومش هتقدر بعد كده',
        ),
        textScale: 2,
        size: const Size(390, 800),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('SprintPopover', () {
    testWidgets('rows are 48 high, select returns the value, Escape closes', (
      tester,
    ) async {
      String? chosen = 'unset';
      await pumpWidgetUnder(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              chosen = await showSprintPopover<String>(
                anchorContext: context,
                options: const [
                  PopoverOption(value: 'ar', label: 'العربية', selected: true),
                  PopoverOption(value: 'en', label: 'English'),
                ],
              );
            },
            child: const Text('open'),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.byKey(SprintPopover.panelKey), findsOneWidget);
      expect(
        tester.getSize(find.text('English')).height,
        lessThanOrEqualTo(48),
      );
      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();
      expect(chosen, 'en');

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byKey(SprintPopover.panelKey), findsNothing);
      expect(chosen, isNull);
    });
  });

  group('SprintTextField locked and search', () {
    testWidgets('locked shows the value read-only with a lock and the helper', (
      tester,
    ) async {
      await pumpWidgetUnder(
        tester,
        const SprintTextField(
          label: 'الإيميل',
          type: SprintTextFieldType.email,
          locked: true,
          lockedValue: 'mona@tanta.edu.eg',
          helper: 'مربوط بتسجيل الدخول ومش بيتعدل من هنا',
        ),
      );
      expect(find.text('mona@tanta.edu.eg'), findsOneWidget);
      expect(find.byKey(SprintTextField.lockIconKey), findsOneWidget);
      expect(
        find.text('مربوط بتسجيل الدخول ومش بيتعدل من هنا'),
        findsOneWidget,
      );
      expect(find.byType(TextField), findsNothing);
      expect(
        tester.getSize(find.byKey(SprintTextField.fieldKey)).height,
        greaterThanOrEqualTo(48),
      );
    });

    testWidgets(
      'search: clear button (48) only when filled, plus cancel slot',
      (tester) async {
        final c = TextEditingController();
        var cleared = 0;
        var cancelled = 0;
        await pumpWidgetUnder(
          tester,
          SprintTextField(
            label: 'بحث',
            type: SprintTextFieldType.search,
            controller: c,
            onClear: () => cleared++,
            cancelLabel: 'إلغاء',
            onCancel: () => cancelled++,
          ),
        );
        expect(find.byKey(SprintTextField.clearKey), findsNothing);
        await tester.enterText(find.byType(TextField), 'سباحة');
        await tester.pump();
        expect(
          tester.getSize(find.byKey(SprintTextField.clearKey)).shortestSide,
          greaterThanOrEqualTo(48),
        );
        await tester.tap(find.byKey(SprintTextField.clearKey));
        await tester.pump();
        expect(c.text, isEmpty);
        expect(cleared, 1);
        await tester.tap(find.byKey(SprintTextField.cancelKey));
        expect(cancelled, 1);
      },
    );
  });

  testWidgets('real-shaped skeletons', (tester) async {
    await pumpWidgetUnder(
      tester,
      const Column(children: [ProfileCardSkeleton(), SettingsRowSkeleton()]),
    );
    expect(tester.getSize(find.byKey(ProfileCardSkeleton.key0)).height, 140);
    expect(tester.getSize(find.byKey(SettingsRowSkeleton.key0)).height, 52);
  });

  testWidgets('M3: the ticket shows a past status once, not twice', (t) async {
    for (final status in [
      SprintStatus.cancelled,
      SprintStatus.noShow,
      SprintStatus.attended,
    ]) {
      await pumpWidgetUnder(
        t,
        BookingTicket(
          state: BookingTicketState.past,
          status: status,
          facilityName: 'حمام السباحة',
          unitName: 'حارة 2',
          start: DateTime(2026, 11, 1, 17),
          end: DateTime(2026, 11, 1, 18),
          code: 'SP-1042',
          paid: '80 ج.م',
        ),
      );
      expect(find.byType(StatusBadge), findsOneWidget, reason: '$status');
    }
  });

  group('BookingRow header (H3)', () {
    Widget row() => BookingRow(
      status: SprintStatus.confirmed,
      facilityName: 'حمام السباحة',
      notes: 'حارة 2',
      dateLabel: 'الخميس 12 نوفمبر · 6:00 – 8:00 م',
      isToday: false,
      code: 'SP-1042',
      action: 'عرض التذكرة',
      onTap: () {},
      semanticLabel: 'مؤكد',
    );

    for (final en in [false, true]) {
      testWidgets(
        'wide: date at the start, badge at the end (${en ? 'LTR' : 'RTL'})',
        (t) async {
          await pumpWidgetUnder(
            t,
            SizedBox(width: 380, child: row()),
            locale: Locale(en ? 'en' : 'ar'),
          );
          final chip = t.getCenter(find.byKey(BookingRow.dateChipKey)).dx;
          final badge = t.getCenter(find.byType(StatusBadge)).dx;
          expect(en ? chip < badge : chip > badge, isTrue);
        },
      );
    }

    testWidgets('narrow: the badge keeps the end edge on its own line', (
      t,
    ) async {
      await pumpWidgetUnder(t, SizedBox(width: 252, child: row()));
      final badge = t.getRect(find.byType(StatusBadge));
      final chip = t.getRect(find.byKey(BookingRow.dateChipKey));
      final box = t.getRect(find.byType(BookingRow));
      expect(badge.top, lessThan(chip.top));
      // RTL: the end edge is the left one.
      expect(badge.left - box.left, lessThan(24));
      expect(box.right - chip.right, lessThan(24));
    });
  });
}
