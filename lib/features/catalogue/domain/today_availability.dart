import 'package:sprint/core/widgets/facility_card/facility_card_data.dart';
import 'package:sprint/features/booking/domain/slot.dart';

/// The nearest hour of today that can still be booked, over all the units.
class NextOpening {
  const NextOpening({
    required this.start,
    required this.places,
    required this.isShared,
    required this.isFew,
  });

  /// A UTC instant.
  final DateTime start;

  /// Places left in that hour, added over the units.
  final int places;

  /// False when each booking takes a whole unit: then the number means
  /// nothing to the booker and the card says it is free.
  final bool isShared;

  /// At or below the `fewLeftThreshold` setting (BR-45), on shared units only.
  final bool isFew;
}

/// Today's availability of a facility, in the words the card and the details
/// page use (FR-011, BR-45). Pure: "now" is already applied by the availability
/// repository, which returns past slots as `past`.
class TodayAvailability {
  const TodayAvailability({
    required this.level,
    required this.count,
    required this.closedToday,
    this.next,
  });

  final AvailabilityLevel level;

  /// Places left today over the bookable slots that have not started.
  final int count;

  /// True when the facility (or all its units) has no operating slot today.
  final bool closedToday;

  /// Null when nothing is left today.
  final NextOpening? next;

  static const noneToday =
      TodayAvailability(level: AvailabilityLevel.none, count: 0, closedToday: true);

  /// `count` sums `remaining` over slots where [Slot.isBookable]; the level is
  /// `none` at 0, `few` at or below [fewLeftThreshold] (BR-45) and `plenty`
  /// above it. An empty list means the facility is closed today.
  factory TodayAvailability.fromSlots(
    List<Slot> slots, {
    required int fewLeftThreshold,
  }) {
    final count = slots
        .where((s) => s.isBookable)
        .fold<int>(0, (sum, s) => sum + s.remaining);
    final level = count == 0
        ? AvailabilityLevel.none
        : count <= fewLeftThreshold
            ? AvailabilityLevel.few
            : AvailabilityLevel.plenty;
    return TodayAvailability(
      level: level,
      count: count,
      closedToday: slots.isEmpty,
      next: _nextOf(slots, fewLeftThreshold),
    );
  }

  static NextOpening? _nextOf(List<Slot> slots, int fewLeftThreshold) {
    final open = slots.where((s) => s.isBookable && s.remaining > 0);
    if (open.isEmpty) return null;
    final start = open
        .map((s) => s.start)
        .reduce((a, b) => b.isBefore(a) ? b : a);
    final nearest = open.where((s) => s.start.isAtSameMomentAs(start));
    final places = nearest.fold<int>(0, (sum, s) => sum + s.remaining);
    final shared = nearest.any((s) => s.capacity > 1);
    return NextOpening(
      start: start,
      places: places,
      isShared: shared,
      isFew: shared && places <= fewLeftThreshold,
    );
  }
}
