import 'package:flutter/widgets.dart';
import 'package:sprint/features/booking/domain/schedule_selection.dart' show cairoDayOf;
import 'package:sprint/core/l10n/sprint_format.dart';
import 'package:sprint/core/time/cairo_time.dart';
import 'package:sprint/core/widgets/booking_card/booking_card.dart';
import 'package:sprint/core/widgets/place/place_look.dart';
import 'package:sprint/core/widgets/status_badge/sprint_status.dart';
import 'package:sprint/features/booking/domain/booking.dart';
import 'package:sprint/l10n/gen/app_localizations.dart';

/// The status chip of a booking: always read from the booking itself, never
/// assumed (FR-MYB-02).
SprintStatus sprintStatusOf(BookingStatus status) => switch (status) {
  BookingStatus.confirmed => SprintStatus.confirmed,
  BookingStatus.pendingPayment => SprintStatus.pendingPayment,
  BookingStatus.cancelled => SprintStatus.cancelled,
  BookingStatus.attended => SprintStatus.attended,
  BookingStatus.noShow => SprintStatus.noShow,
  BookingStatus.expired => SprintStatus.expired,
};

/// A booking with the names and the money its card shows.
class BookingRowInfo {
  const BookingRowInfo({
    required this.booking,
    required this.facilityName,
    required this.unitName,
    this.place = PlaceLook.hall,
    this.trainerName,
    this.paid = 0,
    this.refunded = 0,
  });

  final Booking booking;
  final String facilityName;
  final String unitName;
  final PlaceLook place;
  final String? trainerName;

  /// The sums of succeeded payments and refunds.
  final int paid;
  final int refunded;
}

/// The `BookingCard` of [info], already worded (FR-MYB-02). [now] is the app
/// clock's instant, so "today" and the hold countdown follow the demo clock.
BookingCard bookingCardOf(
  BuildContext context,
  BookingRowInfo info,
  DateTime now, {
  required bool selected,
  required VoidCallback onTap,
}) {
  final l10n = AppLocalizations.of(context);
  final format = SprintFormat.of(context);
  final b = info.booking;
  final start = CairoTime.toCairo(b.start);
  final end = CairoTime.toCairo(b.end);
  final day = cairoDayOf(b.start);
  final today = cairoDayOf(now);
  final isToday = day == today;
  final isTomorrow = day == DateTime(today.year, today.month, today.day + 1);
  final hours = format.timeRange(start, end);
  final free = b.priceAtBooking == 0;
  final status = sprintStatusOf(b.status).label(l10n);
  final coming =
      b.status == BookingStatus.confirmed ||
      b.status == BookingStatus.pendingPayment;

  final hold = b.status == BookingStatus.pendingPayment
      ? b.holdExpiresAt
      : null;
  final details = [
    info.unitName,
    if (info.trainerName != null) l10n.bookingsNoteTrainer(info.trainerName!),
  ].join(' · ');
  // The minutes left to pay come before everything else.
  final note = hold == null
      ? details
      : l10n.bookingsNoteHold(_minutesLeft(hold, now));
  final money = switch (b.status) {
    _ when free => l10n.bookingsNoteFree,
    BookingStatus.confirmed || BookingStatus.pendingPayment => null,
    BookingStatus.cancelled when info.refunded > 0 =>
      l10n.bookingsNoteRefunded(format.price(info.refunded)),
    _ when info.paid == 0 => l10n.bookingDetailsNotPaid,
    BookingStatus.cancelled => l10n.bookingsNoteNoRefund,
    _ => format.price(info.paid),
  };

  final spoken = l10n.bookingsRowSpoken(
    status,
    isToday
        ? '${l10n.bookingsToday} · $hours'
        : format.dateTimeLine(start, end),
    info.facilityName,
    [details, if (hold != null) note, ?money].join('، '),
    b.code.split('').join(' '),
    switch (b.status) {
      BookingStatus.confirmed => l10n.bookingsActionTicket,
      BookingStatus.pendingPayment => l10n.bookingsActionPay,
      _ => l10n.bookingsActionDetails,
    },
  );

  if (!coming) {
    return BookingCard.over(
      place: info.place,
      name: info.facilityName,
      date: format.dayAndMonth(start, today: isToday),
      time: hours,
      end: BookingCardEnd(
        word: status,
        attended: b.status == BookingStatus.attended,
        note: money,
      ),
      selected: selected,
      semanticLabel: spoken,
      onTap: onTap,
    );
  }
  return BookingCard.coming(
    place: info.place,
    name: info.facilityName,
    time: hours,
    note: note,
    urgent: hold != null,
    day: BookingCardDay(
      name: isToday
          ? l10n.dayToday
          : isTomorrow
          ? l10n.dayTomorrow
          : format.dayStripName(start),
      number: '${start.day}',
      month: format.monthName(start),
      soon: isToday || isTomorrow,
    ),
    selected: selected,
    semanticLabel: spoken,
    onTap: onTap,
  );
}

int _minutesLeft(DateTime holdEnd, DateTime now) {
  final left = holdEnd.difference(now);
  return left.isNegative ? 0 : (left.inSeconds / 60).ceil();
}
