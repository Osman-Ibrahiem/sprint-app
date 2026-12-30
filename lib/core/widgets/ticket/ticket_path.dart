import 'package:flutter/painting.dart';
import 'package:sprint/core/tokens/sprint_extras.dart';

/// Where a ticket is cut: across it, at a distance from the top, or down it,
/// at a distance from the left edge.
sealed class TicketCut {
  const TicketCut(this.at);

  final double at;
}

class TicketCutAcross extends TicketCut {
  const TicketCutAcross(super.at);
}

class TicketCutDown extends TicketCut {
  const TicketCutDown(super.at);
}

/// The outline of a ticket: rounded corners, and a half circle cut out of
/// each side where the stub starts. Shape, shadow and clip all use this one
/// path, so what is behind the ticket shows through the holes
/// (BookingTicket README § الشكل).
Path ticketPath(
  Size size, {
  required double radius,
  required double notch,
  TicketCut? cut,
  bool torn = false,
}) {
  final Size(:width, :height) = size;
  final corner = Radius.circular(radius);
  final hole = Radius.circular(notch);
  final across = cut is TicketCutAcross ? cut.at : null;
  final down = cut is TicketCutDown ? cut.at : null;

  final path = Path()..moveTo(radius, 0);
  if (down != null) {
    path
      ..lineTo(down - notch, 0)
      ..arcToPoint(Offset(down + notch, 0), radius: hole, clockwise: false);
  }
  path
    ..lineTo(width - radius, 0)
    ..arcToPoint(Offset(width, radius), radius: corner);
  if (across != null) {
    path
      ..lineTo(width, across - notch)
      ..arcToPoint(
        Offset(width, across + notch),
        radius: hole,
        clockwise: false,
      );
  }
  if (torn) {
    _tearBottom(path, size);
  } else {
    path
      ..lineTo(width, height - radius)
      ..arcToPoint(Offset(width - radius, height), radius: corner);
    if (down != null) {
      path
        ..lineTo(down + notch, height)
        ..arcToPoint(
          Offset(down - notch, height),
          radius: hole,
          clockwise: false,
        );
    }
    path
      ..lineTo(radius, height)
      ..arcToPoint(Offset(0, height - radius), radius: corner);
  }
  if (across != null) {
    path
      ..lineTo(0, across + notch)
      ..arcToPoint(Offset(0, across - notch), radius: hole, clockwise: false);
  }
  return path
    ..lineTo(0, radius)
    ..arcToPoint(Offset(radius, 0), radius: corner)
    ..close();
}

/// The edge left when the stub is torn off: a row of small half holes, from
/// the right corner to the left one.
void _tearBottom(Path path, Size size) {
  const step = SprintExtras.ticketTearStep;
  const r = SprintExtras.ticketTearRadius;
  final count = (size.width / step).floor();
  final margin = (size.width - count * step) / 2;
  path.lineTo(size.width, size.height);
  for (var i = 0; i < count; i++) {
    final center = size.width - margin - step * i - step / 2;
    path
      ..lineTo(center + r, size.height)
      ..arcToPoint(
        Offset(center - r, size.height),
        radius: const Radius.circular(r),
        clockwise: false,
      );
  }
  path.lineTo(0, size.height);
}
