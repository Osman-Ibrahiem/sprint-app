import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sprint/core/tokens/sprint_size.g.dart';
import 'package:sprint/core/time/cairo_time.dart';
import 'package:sprint/core/tokens/sprint_spacing.g.dart';
import 'package:sprint/core/widgets/place/place_look.dart';
import 'package:sprint/core/widgets/slot_chip/slot_chip.dart';
import 'package:sprint/core/widgets/slot_chip/slot_state.dart' as chip;
import 'package:sprint/core/window/window_size.dart';
import 'package:sprint/features/booking/domain/facility_schedule.dart';
import 'package:sprint/features/booking/domain/schedule_selection.dart';
import 'package:sprint/features/booking/domain/slot.dart';
import 'package:sprint/features/catalogue/domain/price.dart';

/// The existing [SlotChip] in a wrapping grid, early to late in reading
/// direction (FR-005 – FR-007). The domain slot state decides the look (BR-45
/// is already applied by the availability repository); selection and the range
/// fill come from the address's [selection]. Only bookable slots get a tap.
class SlotGrid extends StatelessWidget {
  const SlotGrid({
    required this.slots,
    required this.units,
    required this.selection,
    required this.place,
    this.tier,
    this.onTap,
    super.key,
  });

  final List<ScheduleSlot> slots;
  final Map<String, ScheduleUnit> units;
  final ScheduleSelection selection;

  /// The facility's look, whose material fills the chosen hours.
  final PlaceLook place;

  /// The signed-in person's tier, to speak the price; null for a guest.
  final PriceTier? tier;
  final ValueChanged<ScheduleSlot>? onTap;

  static const _phoneColumns = 4;

  bool _isSelected(ScheduleSlot s) =>
      selection.hasTime &&
      selection.unitId == s.unitId &&
      (s.startMinutes == selection.startMinutes ||
          s.endMinutes == selection.endMinutes);

  bool _inRange(ScheduleSlot s) =>
      selection.hasTime &&
      selection.unitId == s.unitId &&
      s.startMinutes > selection.startMinutes! &&
      s.endMinutes < selection.endMinutes!;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // As many columns as fit at the chip's minimum width, which grows with
        // the text; four at most on a phone, and never more than there are
        // hours, so a few hours share the whole width (SlotChip README).
        const gap = SprintSpacing.space1;
        final minWidth = MediaQuery.textScalerOf(
          context,
        ).scale(SprintSize.slotMinWidth);
        final fitting = math.max(
          1,
          ((constraints.maxWidth + gap) / (minWidth + gap)).floor(),
        );
        final columns = math.max(
          1,
          math.min(
            slots.length,
            WindowSize.of(context).isCompact
                ? math.min(fitting, _phoneColumns)
                : fitting,
          ),
        );
        final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final s in slots) SizedBox(width: width, child: _chip(s)),
          ],
        );
      },
    );
  }

  Widget _chip(ScheduleSlot s) {
    final unit = units[s.unitId];
    final shared = unit?.isShared ?? false;
    final selected = _isSelected(s);
    final state = selected
        ? chip.SlotState.selected
        : _inRange(s) && s.isBookable
        ? chip.SlotState.inRange
        : switch (s.slot.state) {
            SlotState.available => chip.SlotState.available,
            SlotState.fewLeft => chip.SlotState.fewLeft,
            SlotState.full => chip.SlotState.full,
            SlotState.past || SlotState.closed => chip.SlotState.past,
          };
    return SlotChip(
      key: ValueKey('slot-${s.unitId}-${s.startMinutes}'),
      start: CairoTime.toCairo(s.slot.start),
      state: state,
      place: place,
      expand: true,
      fewLeftThreshold: unit?.fewLeftThreshold ?? 0,
      remaining: shared ? s.slot.remaining : null,
      price: tier == null ? null : unit?.priceFor(tier!),
      onSelected: s.isBookable && onTap != null ? () => onTap!(s) : null,
    );
  }
}
