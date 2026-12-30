import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sprint/core/tokens/sprint_colors.g.dart';
import 'package:sprint/core/tokens/sprint_extras.dart';
import 'package:sprint/core/tokens/sprint_size.g.dart';
import 'package:sprint/core/widgets/booking_card/booking_card.dart';
import 'package:sprint/core/widgets/place/place_look.dart';
import 'package:sprint/core/widgets/ticket/ticket.dart';

import '../../helpers/widget_harness.dart';

BookingCard coming({
  PlaceLook place = PlaceLook.pool,
  String name = 'حمام السباحة',
  String time = '6:00 – 7:00 م',
  String note = 'حارة 2',
  bool soon = false,
  bool urgent = false,
  bool selected = false,
  VoidCallback? onTap,
}) => BookingCard.coming(
  place: place,
  name: name,
  time: time,
  note: note,
  urgent: urgent,
  day: BookingCardDay(
    name: soon ? 'بكرة' : 'الخميس',
    number: '12',
    month: 'نوفمبر',
    soon: soon,
  ),
  selected: selected,
  semanticLabel: 'حجز',
  onTap: onTap ?? () {},
);

BookingCard over({
  PlaceLook place = PlaceLook.hall,
  String name = 'الصالة المغطاة',
  String date = 'السبت 7 نوفمبر',
  String time = '6:00 – 7:00 م',
  bool attended = false,
  bool selected = false,
}) => BookingCard.over(
  place: place,
  name: name,
  date: date,
  time: time,
  end: BookingCardEnd(
    word: attended ? 'حضر' : 'اتلغى',
    attended: attended,
    note: 'رجع 120 ج.م',
  ),
  selected: selected,
  semanticLabel: 'حجز',
  onTap: () {},
);

Widget wide(Widget card, [double width = 358]) =>
    SizedBox(width: width, child: card);

/// BookingCard README of design system v2.
void main() {
  Color? inkOf(WidgetTester tester, String text) =>
      tester.widget<Text>(find.text(text)).style?.color;

  testWidgets('coming: the photo at the start, the stub at the end, 118 high', (
    tester,
  ) async {
    for (final locale in const [Locale('ar'), Locale('en')]) {
      await pumpWidgetUnderAndSettle(tester, wide(coming()), locale: locale);
      final card = tester.getRect(find.byType(BookingCard));
      final stub = tester.getRect(find.byKey(BookingCard.stubKey));
      expect(card.height, SprintExtras.bookingCardHeight);
      expect(stub.width, SprintSize.stubWidth);
      expect(stub.height, card.height);
      if (locale.languageCode == 'ar') {
        expect(stub.left, card.left);
      } else {
        expect(stub.right, card.right);
      }
    }
  });

  testWidgets('the stub is white paper in both themes, a near day is orange', (
    tester,
  ) async {
    for (final dark in [false, true]) {
      final colors = dark ? SprintColors.dark : SprintColors.light;
      await pumpWidgetUnderAndSettle(tester, wide(coming()), dark: dark);
      expect(colors.paper, SprintColors.light.paper);
      expect(inkOf(tester, '12'), colors.paperInk);
      expect(inkOf(tester, 'الخميس'), colors.paperInkMuted);
      await pumpWidgetUnderAndSettle(
        tester,
        wide(coming(soon: true)),
        dark: dark,
      );
      expect(inkOf(tester, 'بكرة'), colors.paperAccent);
    }
  });

  testWidgets('the time left to pay takes the "few" colour', (tester) async {
    await pumpWidgetUnderAndSettle(
      tester,
      wide(coming(note: 'فاضل 8 دقايق للدفع', urgent: true)),
    );
    expect(
      inkOf(tester, 'فاضل 8 دقايق للدفع'),
      SprintColors.light.onPhotoFew,
    );
  });

  testWidgets('over: the stub is torn off and its state is on the page', (
    tester,
  ) async {
    await pumpWidgetUnderAndSettle(tester, wide(over()));
    final card = tester.getRect(find.byType(BookingCard));
    final ticket = tester.getRect(find.byType(Ticket));
    expect(
      tester.widget<Ticket>(find.byType(Ticket)).tornEdge,
      TicketEdge.end,
    );
    expect(ticket.right, card.right);
    expect(ticket.left - card.left, SprintSize.stubWidth);
    expect(find.text('اتلغى'), findsOneWidget);
    expect(find.text('رجع 120 ج.م'), findsOneWidget);
    expect(find.byType(ColorFiltered), findsOneWidget);
  });

  testWidgets('the open one has a frame around it and nothing moves', (
    tester,
  ) async {
    for (final card in [coming(selected: true), over(selected: true)]) {
      // The test font is much wider than Cairo.
      await pumpWidgetUnderAndSettle(
        tester,
        wide(card, 560),
        size: const Size(600, 800),
      );
      final frame = tester.getRect(find.byKey(BookingCard.selectedKey));
      final box = tester.getRect(find.byType(BookingCard));
      expect(box.height, SprintExtras.bookingCardHeight);
      expect(frame, box.inflate(SprintExtras.bookingCardRing));
    }
  });

  testWidgets('the whole card opens it, the torn part too', (tester) async {
    var taps = 0;
    await pumpWidgetUnderAndSettle(tester, wide(coming(onTap: () => taps++)));
    await tester.tap(find.byKey(BookingCard.stubKey));
    await tester.tap(find.text('حمام السباحة'));
    expect(taps, 2);
  });

  testWidgets('large text: the stub goes under the photo', (tester) async {
    for (final card in [coming(), over()]) {
      await pumpWidgetUnderAndSettle(tester, wide(card, 288), textScale: 2);
      expect(tester.takeException(), isNull);
      expect(
        tester.getRect(find.byKey(BookingCard.stubKey)).top,
        greaterThanOrEqualTo(
          tester.getRect(find.byKey(BookingCard.wordsKey)).bottom,
        ),
      );
    }
  });

  // White keeps 4.5:1 on the real photo under every word, measured on blocks
  // of 12. A narrow phone, a phone, and the list beside a ticket.
  for (final place in PlaceLook.values) {
    for (final width in const [288.0, 343.0, 400.0]) {
      testWidgets('contrast on ${place.name}, $width wide', (tester) async {
        const blank = '\u00a0';
        const shot = ValueKey('shot');
        for (final card in [
          coming(place: place, name: blank, time: blank, note: blank),
          over(place: place, name: blank, date: blank, time: blank),
        ]) {
          await pumpWidgetUnderAndSettle(
            tester,
            RepaintBoundary(key: shot, child: wide(card, width)),
          );
          await tester.runAsync(
            () => precacheImage(
              AssetImage(place.photo),
              tester.element(find.byType(BookingCard)),
            ),
          );
          await tester.pumpAndSettle();
          final origin = tester.getTopLeft(find.byKey(shot));
          final body = tester
              .getRect(find.byKey(BookingCard.photoKey))
              .shift(-origin);
          final words = tester
              .getRect(find.byKey(BookingCard.wordsKey))
              .shift(-origin);
          // As far as a long name may reach, from the start of the words.
          final box = Rect.fromLTRB(
            body.right - body.width * SprintExtras.bookingCardWords,
            words.top,
            words.right,
            words.bottom,
          );
          late ByteData data;
          late int stride;
          await tester.runAsync(() async {
            final image = await tester
                .renderObject<RenderRepaintBoundary>(find.byKey(shot))
                .toImage();
            stride = image.width;
            data = (await image.toByteData(
              format: ui.ImageByteFormat.rawRgba,
            ))!;
          });
          const block = 12;
          var worst = double.infinity;
          var count = 0;
          for (var y = box.top.ceil(); y + block <= box.bottom; y += block) {
            for (var x = box.left.ceil(); x + block <= box.right; x += block) {
              var r = 0, g = 0, b = 0;
              for (var dy = 0; dy < block; dy++) {
                for (var dx = 0; dx < block; dx++) {
                  final at = ((y + dy) * stride + x + dx) * 4;
                  r += data.getUint8(at);
                  g += data.getUint8(at + 1);
                  b += data.getUint8(at + 2);
                }
              }
              const n = block * block;
              final ground = Color.fromARGB(255, r ~/ n, g ~/ n, b ~/ n);
              final ratio = 1.05 / (ground.computeLuminance() + 0.05);
              if (ratio < worst) worst = ratio;
              count++;
            }
          }
          expect(count, greaterThan(20));
          expect(worst, greaterThanOrEqualTo(4.5));
        }
      });
    }
  }
}
