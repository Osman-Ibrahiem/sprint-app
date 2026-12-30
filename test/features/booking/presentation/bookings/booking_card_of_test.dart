import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sprint/core/time/cairo_time.dart';
import 'package:sprint/core/widgets/booking_card/booking_card.dart';
import 'package:sprint/features/booking/domain/booking.dart';
import 'package:sprint/features/booking/presentation/bookings/booking_row_data.dart';
import 'package:sprint/features/catalogue/domain/price.dart';

import '../../../../helpers/pump_app.dart' show ar;
import '../../../../helpers/widget_harness.dart';

/// The words of a booking's card (FR-MYB-02, BR-12, BR-30).
void main() {
  // The last evening of a month: "tomorrow" is in the next one.
  final now = CairoTime.atWallClock(2026, 11, 30, 21);

  Booking booking({
    BookingStatus status = BookingStatus.confirmed,
    int day = 30,
    int price = 80,
    DateTime? hold,
  }) => Booking(
    id: 'b',
    code: 'SP-1042',
    userId: 'u',
    facilityId: 'f',
    unitId: 'n',
    start: CairoTime.atWallClock(2026, 11, day, 22),
    end: CairoTime.atWallClock(2026, 11, day, 23),
    seats: 1,
    tierAtBooking: PriceTier.internal,
    priceAtBooking: price,
    status: status,
    qrToken: 'q',
    holdExpiresAt: hold,
  );

  Future<BookingCard> cardOf(
    WidgetTester tester,
    Booking booking, {
    int paid = 0,
    int refunded = 0,
  }) async {
    late BookingCard card;
    await pumpWidgetUnder(
      tester,
      Builder(
        builder: (context) => card = bookingCardOf(
          context,
          BookingRowInfo(
            booking: booking,
            facilityName: 'حمام السباحة',
            unitName: 'حارة 2',
            trainerName: 'أحمد سالم',
            paid: paid,
            refunded: refunded,
          ),
          now,
          selected: false,
          onTap: () {},
        ),
      ),
    );
    return card;
  }

  testWidgets('the stub says today, tomorrow, or the day', (tester) async {
    for (final (day, name, number, month, soon) in [
      (30, ar.dayToday, '30', 'نوفمبر', true),
      (31, ar.dayTomorrow, '1', 'ديسمبر', true),
      (32, 'الأربعاء', '2', 'ديسمبر', false),
    ]) {
      final card = await cardOf(tester, booking(day: day));
      expect(card.day!.name, name);
      expect(card.day!.number, number);
      expect(card.day!.month, month);
      expect(card.day!.soon, soon);
      expect(card.note, 'حارة 2 · مع أحمد سالم');
      expect(card.semanticLabel, contains(ar.statusConfirmed));
      expect(card.semanticLabel, contains('S P - 1 0 4 2'));
    }
  });

  testWidgets('waiting for payment says how long is left', (tester) async {
    final card = await cardOf(
      tester,
      booking(
        status: BookingStatus.pendingPayment,
        hold: now.add(const Duration(minutes: 7, seconds: 10)),
      ),
    );
    expect(card.note, ar.bookingsNoteHold(8));
    expect(card.urgent, isTrue);
    expect(card.semanticLabel, contains(ar.statusPendingPayment));
  });

  testWidgets('over: the state, and what happened to the money', (
    tester,
  ) async {
    for (final (status, price, paid, refunded, note) in [
      (BookingStatus.attended, 80, 80, 0, '80 ج.م'),
      (BookingStatus.attended, 0, 0, 0, ar.bookingsNoteFree),
      (BookingStatus.noShow, 80, 80, 0, '80 ج.م'),
      (BookingStatus.cancelled, 80, 80, 80, ar.bookingsNoteRefunded('80 ج.م')),
      (BookingStatus.cancelled, 80, 80, 0, ar.bookingsNoteNoRefund),
      (BookingStatus.cancelled, 80, 0, 0, ar.bookingDetailsNotPaid),
      (BookingStatus.expired, 80, 0, 0, ar.bookingDetailsNotPaid),
    ]) {
      final card = await cardOf(
        tester,
        booking(status: status, price: price, day: 7),
        paid: paid,
        refunded: refunded,
      );
      expect(card.end!.note, note, reason: '$status $price $paid $refunded');
      expect(card.end!.attended, status == BookingStatus.attended);
      expect(card.line, 'السبت 7 نوفمبر');
      expect(card.semanticLabel, contains(card.end!.word));
    }
  });
}
