import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sprint/core/tokens/sprint_colors.g.dart';
import 'package:sprint/core/tokens/sprint_extras.dart';
import 'package:sprint/core/widgets/booking_ticket/booking_ticket.dart';
import 'package:sprint/core/widgets/booking_ticket/qr_painter.dart';
import 'package:sprint/core/widgets/status_badge/sprint_status.dart';
import 'package:sprint/core/widgets/status_badge/status_badge.dart';
import 'package:sprint/core/widgets/ticket/ticket.dart';

import '../../helpers/no_truncation.dart';
import '../../helpers/widget_harness.dart';

BookingTicket ticket({
  BookingTicketState state = BookingTicketState.upcoming,
  SprintStatus status = SprintStatus.confirmed,
  String? token = 'qr.abc123.x1',
  DateTime? cancelUntil,
  String? trainer,
  VoidCallback? onCopied,
}) =>
    BookingTicket(
      state: state,
      status: status,
      facilityName: 'حمام السباحة',
      unitName: 'حارة 3',
      trainerName: trainer,
      start: DateTime(2026, 11, 10, 17),
      end: DateTime(2026, 11, 10, 18),
      qrToken: token,
      code: 'SPR-4821',
      paid: '120 ج.م',
      cancelUntil: cancelUntil,
      onCodeCopied: onCopied,
    );

void main() {
  final light = SprintColors.light;

  Ticket paper(WidgetTester tester) =>
      tester.widget<Ticket>(find.byKey(BookingTicket.cardKey));

  testWidgets('a coming booking: the QR over the cut, the facts under it, and '
      'no badge', (tester) async {
    await pumpWidgetUnderAndSettle(tester, ticket(trainer: 'منى عادل'));
    expect(find.byKey(BookingTicket.qrKey), findsOneWidget);
    expect(paper(tester).axis, Axis.vertical);
    expect(paper(tester).stub, isNotNull);
    expect(find.byType(StatusBadge), findsNothing);
    final name = tester.getRect(find.text('حمام السباحة'));
    expect(
      tester.getRect(find.byKey(BookingTicket.qrKey)).bottom,
      lessThan(name.top),
    );
    for (final text in [
      'حارة 3',
      'التلات 10 نوفمبر',
      'منى عادل',
      'المدفوع',
      '120 ج.م',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(find.textContaining('5:00'), findsOneWidget);
  });

  testWidgets('today is named', (tester) async {
    await pumpWidgetUnderAndSettle(
      tester,
      ticket(state: BookingTicketState.today),
    );
    expect(find.text('النهارده 10 نوفمبر'), findsOneWidget);
  });

  testWidgets('a booking that is over is torn: no QR, its status, and the '
      'code to read', (tester) async {
    for (final status in [
      SprintStatus.attended,
      SprintStatus.noShow,
      SprintStatus.cancelled,
      SprintStatus.expired,
    ]) {
      await pumpWidgetUnderAndSettle(
        tester,
        ticket(state: BookingTicketState.past, status: status),
      );
      expect(
        paper(tester).tornEdge,
        TicketEdge.foot,
        reason: status.name,
      );
      expect(paper(tester).stub, isNull);
      expect(find.byKey(BookingTicket.qrKey), findsNothing);
      expect(find.byType(StatusBadge), findsOneWidget);
      expect(find.text('SPR-4821'), findsOneWidget);
      expect(
        tester.getRect(find.text('SPR-4821')).right,
        closeTo(tester.getRect(find.text('كود الحجز')).right, 0.5),
      );
      expect(find.text('الإلغاء مش متاح'), findsNothing);
    }
  });

  testWidgets('a booking waiting for payment is one whole sheet with no QR', (
    tester,
  ) async {
    await pumpWidgetUnderAndSettle(
      tester,
      ticket(
        state: BookingTicketState.past,
        status: SprintStatus.pendingPayment,
      ),
    );
    expect(paper(tester).tornEdge, isNull);
    expect(paper(tester).stub, isNull);
    expect(find.byKey(BookingTicket.qrKey), findsNothing);
    expect(find.text('في انتظار الدفع'), findsOneWidget);
    // It can still be cancelled, from the screen's own button.
    expect(find.text('الإلغاء مش متاح'), findsNothing);
  });

  testWidgets('the QR is dark on white in both themes', (tester) async {
    for (final dark in [false, true]) {
      await pumpWidgetUnderAndSettle(tester, ticket(), dark: dark);
      final painter =
          tester
                  .widget<CustomPaint>(
                    find.descendant(
                      of: find.byKey(BookingTicket.qrKey),
                      matching: find.byType(CustomPaint),
                    ),
                  )
                  .painter!
              as SprintQrPainter;
      expect(painter.ink, light.qrInk);
      expect(painter.ground, light.qrGround);
    }
  });

  testWidgets('empty and over-long tokens show QR غير متاح', (tester) async {
    for (final token in ['', null, 'x' * 5000]) {
      await pumpWidgetUnderAndSettle(tester, ticket(token: token));
      expect(find.byKey(BookingTicket.qrUnavailableKey), findsOneWidget);
      expect(find.text('QR غير متاح'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('code is LTR and copying announces اتنسخ', (tester) async {
    final log = <MethodCall>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        log.add(call);
        return null;
      },
    );
    addTearDown(() => tester.binding.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null));
    var copied = 0;
    await pumpWidgetUnderAndSettle(tester, ticket(onCopied: () => copied++));
    final direction = Directionality.of(
      tester.element(find.byKey(BookingTicket.codeKey)),
    );
    expect(direction, TextDirection.ltr);
    await tester.tap(find.byKey(BookingTicket.codeKey));
    await tester.pump();
    expect(log.any((c) => c.method == 'Clipboard.setData'), isTrue);
    expect(copied, 1);
    expect(find.text('اتنسخ'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('cancellation row, with and without a cut-off', (tester) async {
    await pumpWidgetUnderAndSettle(tester, ticket());
    expect(find.text('الإلغاء مش متاح'), findsOneWidget);
    await pumpWidgetUnderAndSettle(
      tester,
      ticket(cancelUntil: DateTime(2026, 11, 9, 17)),
    );
    expect(find.textContaining('الإلغاء متاح لحد'), findsOneWidget);
  });

  testWidgets('with room it turns on its side, the QR on the end; upright it '
      'stops at ticketWidth', (tester) async {
    for (final locale in const [Locale('ar'), Locale('en')]) {
      await pumpWidgetUnderAndSettle(
        tester,
        ticket(),
        size: const Size(900, 1000),
        locale: locale,
      );
      expect(paper(tester).axis, Axis.horizontal);
      final qr = tester.getCenter(find.byKey(BookingTicket.qrKey)).dx;
      final name = tester.getCenter(find.text('حمام السباحة')).dx;
      expect(locale.languageCode == 'ar' ? qr < name : qr > name, isTrue);
    }
    await pumpWidgetUnderAndSettle(
      tester,
      ticket(),
      size: const Size(560, 1000),
    );
    expect(paper(tester).axis, Axis.vertical);
    expect(
      tester.getSize(find.byKey(BookingTicket.cardKey)).width,
      SprintExtras.ticketWidth,
    );
  });

  group('text size', () {
    setUpAll(loadSprintFonts);
    for (final scale in componentScales) {
      for (final lang in ['ar', 'en']) {
        for (final width in [328.0, 900.0]) {
          testWidgets('nothing is cut short, $lang x$scale at $width', (
            tester,
          ) async {
            for (final t in [
              ticket(trainer: 'منى عادل'),
              ticket(
                state: BookingTicketState.past,
                status: SprintStatus.expired,
              ),
            ]) {
              await pumpWidgetUnderAndSettle(
                tester,
                t,
                size: Size(width, 1000),
                textScale: scale,
                locale: Locale(lang),
              );
              expect(tester.takeException(), isNull);
              expectNoTruncation(tester);
            }
          });
        }
      }
    }
  });

  testWidgets('spoken label has facility, status and the code by digit',
      (tester) async {
    final handle = tester.ensureSemantics();
    await pumpWidgetUnderAndSettle(tester, ticket());
    final label = tester
        .getSemantics(find.bySemanticsLabel(RegExp('تذكرة')).first)
        .label;
    expect(label, contains('حمام السباحة'));
    expect(label, contains('S P R - 4 8 2 1'));
    handle.dispose();
  });

  testWidgets('loading form is silent to readers', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpWidgetUnder(tester, const BookingTicket.loading());
    expect(find.byKey(BookingTicket.loadingKey), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('.+')), findsNothing);
    handle.dispose();
  });
}
