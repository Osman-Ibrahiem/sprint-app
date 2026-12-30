import 'package:flutter/material.dart';
import 'package:sprint/core/tokens/sprint_size.g.dart';
import 'package:sprint/core/tokens/sprint_stroke.g.dart';
import 'package:sprint/core/adaptive/adaptive_haptics.dart';
import 'package:sprint/core/adaptive/adaptive_pressable.dart';
import 'package:sprint/core/l10n/sprint_format.dart';
import 'package:sprint/core/tokens/context_extensions.dart';
import 'package:sprint/core/tokens/reduced_motion.dart';
import 'package:sprint/core/tokens/sprint_colors.g.dart';
import 'package:sprint/core/tokens/sprint_extras.dart';
import 'package:sprint/core/tokens/sprint_motion.g.dart';
import 'package:sprint/core/tokens/sprint_radius.g.dart';
import 'package:sprint/core/tokens/sprint_spacing.g.dart';
import 'package:sprint/core/widgets/place/place_look.dart';
import 'package:sprint/core/widgets/place/place_material.dart';
import 'package:sprint/core/widgets/slot_chip/slot_state.dart';
import 'package:sprint/core/window/window_size.dart';
import 'package:sprint/l10n/gen/app_localizations.dart';

/// A bookable hour with its state written in words under it (SlotChip README,
/// FR-023 – FR-027). It stands on a card: its grey does not show on the page.
class SlotChip extends StatelessWidget {
  const SlotChip({
    required this.start,
    required this.state,
    required this.fewLeftThreshold,
    this.remaining,
    this.price,
    this.discountPercent,
    this.place,
    this.expand = false,
    this.onSelected,
    super.key,
  });

  /// Derives the state with [resolveSlotState] so every screen agrees.
  factory SlotChip.resolved({
    required DateTime start,
    required int fewLeftThreshold,
    int? remaining,
    num? price,
    int? discountPercent,
    PlaceLook? place,
    bool expand = false,
    VoidCallback? onSelected,
    bool isPast = false,
    bool isSelected = false,
    bool isFull = false,
    bool isInRange = false,
    Key? key,
  }) {
    return SlotChip(
      key: key,
      start: start,
      state: resolveSlotState(
        remaining: remaining,
        fewLeftThreshold: fewLeftThreshold,
        isPast: isPast,
        isSelected: isSelected,
        isFull: isFull,
        isInRange: isInRange,
      ),
      fewLeftThreshold: fewLeftThreshold,
      remaining: remaining,
      price: price,
      discountPercent: discountPercent,
      place: place,
      expand: expand,
      onSelected: onSelected,
    );
  }

  final DateTime start;
  final SlotState state;

  /// The remaining places on a shared unit; null on an exclusive one.
  final int? remaining;

  /// Spoken only ("الساعة 6 مساءً، فاضل مكان واحد، 120 ج.م").
  final num? price;

  /// The offer on this hour, shown as "خصم 30%" (US-24).
  final int? discountPercent;

  /// The place whose material fills the hour when it is chosen; without one it
  /// takes the plain `selected` fill.
  final PlaceLook? place;

  /// Fills the width it is given, in a grid of hours.
  final bool expand;

  final int fewLeftThreshold;
  final VoidCallback? onSelected;

  static const visualKey = ValueKey<String>('slot-chip-visual');
  static const materialKey = ValueKey<String>('slot-chip-material');
  static const wordKey = ValueKey<String>('slot-chip-word');

  /// The two ends of a choice and the hours between them look the same: they
  /// are one booking.
  bool get _chosen =>
      state == SlotState.selected || state == SlotState.inRange;

  /// The hour's own word, which stays when it is chosen: how many places are
  /// left, else the offer, else that it is free.
  String _word(AppLocalizations l10n) => switch (state) {
    SlotState.past => l10n.slotPast,
    SlotState.full => remaining == null ? l10n.slotTaken : l10n.slotFull,
    SlotState.fewLeft => l10n.slotFewLeft(remaining ?? 0),
    _ when remaining != null && remaining! <= fewLeftThreshold =>
      l10n.slotFewLeft(remaining!),
    _ when discountPercent != null => l10n.slotDiscount(discountPercent!),
    _ =>
      remaining == null
          ? l10n.slotFree
          : l10n.slotAvailablePlaces(remaining!),
  };

  /// The resting fill, then hover and pressed, each a step darker.
  Color? _fill(SprintColors c, AdaptivePressState s) {
    final (resting, hover, pressed) = switch (state) {
      SlotState.available || SlotState.fewLeft => (
        c.surfaceSunken,
        c.primarySoftHover,
        c.primarySoftPressed,
      ),
      SlotState.selected ||
      SlotState.inRange => (c.selected, c.selectedHover, c.selectedPressed),
      SlotState.full || SlotState.past => (null, null, null),
    };
    return switch (s) {
      AdaptivePressState.hovered => hover,
      AdaptivePressState.pressed => pressed,
      _ => resting,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final format = SprintFormat.of(context);

    final material = _chosen ? place : null;
    final word = _word(l10n);
    final offer = state == SlotState.available && discountPercent != null;
    final few = state == SlotState.fewLeft;

    // White on the material, whatever the theme; on the plain `selected` fill
    // its own text colour. A gone hour is information: ink-muted, never
    // ink-disabled (X5).
    final timeColor = material != null
        ? colors.onPhotoLight
        : _chosen
        ? colors.onSelected
        : state == SlotState.full || state == SlotState.past
        ? colors.inkMuted
        : colors.ink;
    final wordColor = few
        ? colors.warning
        : offer && word == l10n.slotDiscount(discountPercent!)
        ? colors.success
        : _chosen
        ? timeColor
        : colors.inkMuted;

    final highContrast = MediaQuery.highContrastOf(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    // The dark materials are too close to a dark card to show the choice on
    // their own, so it gets a `selected` line there, and with Increase
    // Contrast, where every free hour has its edge as well.
    final edge = _chosen
        ? (material != null && (dark || highContrast)
              ? Border.all(
                  color: colors.selected,
                  width: SprintExtras.selectedBorderWidth,
                )
              : null)
        : highContrast && (state == SlotState.available || few)
        ? Border.all(color: colors.controlBorder, width: SprintStroke.hairline)
        : null;

    final spokenState = switch (state) {
      SlotState.available when offer => word,
      SlotState.available =>
        remaining == null
            ? l10n.slotAvailableWord
            : l10n.slotAvailablePlaces(remaining!),
      SlotState.selected => l10n.slotSelected,
      SlotState.fewLeft => l10n.slotFewLeftSpoken(remaining ?? 0),
      SlotState.full || SlotState.past => word,
      SlotState.inRange => l10n.slotInRange,
    };
    final spokenTime =
        '${start.hour % 12 == 0 ? 12 : start.hour % 12} '
        '${start.hour >= 12 ? l10n.timePm : l10n.timeAm}';
    final spoken = price == null
        ? l10n.slotSpoken(spokenTime, spokenState)
        : l10n.slotSpokenWithPrice(
            spokenTime,
            spokenState,
            format.price(price!),
          );

    final pressable = state != SlotState.full && state != SlotState.past;
    final duration = ReducedMotion.fade(context, SprintMotion.durationBase);

    return AdaptivePressable(
      label: spoken,
      selected: state == SlotState.selected,
      liveRegion: true,
      onTap: pressable && onSelected != null
          ? () {
              AdaptiveHaptics.selection(context);
              onSelected!();
            }
          : null,
      borderRadius: SprintRadius.smBorder,
      expand: expand,
      // The chip paints its own hover and pressed fill per state (X3), so no
      // hover ever looks like another state. This is the ripple's tint, and
      // it keeps the press from fading the chip as well.
      pressedColor: _chosen ? colors.selectedPressed : colors.primarySoftPressed,
      builder: (context, pressState) => AnimatedContainer(
        key: visualKey,
        duration: duration,
        constraints: BoxConstraints(
          minWidth: SprintSize.slotMinWidth,
          minHeight: WindowSize.of(context).isCompact
              ? SprintSize.slotHeight
              : SprintSize.slotHeightWide,
        ),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: _fill(colors, pressState),
          borderRadius: SprintRadius.smBorder,
        ),
        foregroundDecoration: BoxDecoration(
          borderRadius: SprintRadius.smBorder,
          border: edge,
        ),
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            Positioned.fill(
              child: AnimatedSwitcher(
                key: materialKey,
                duration: duration,
                layoutBuilder: (current, previous) => Stack(
                  fit: StackFit.expand,
                  children: [...previous, ?current],
                ),
                child: material == null
                    ? const SizedBox.shrink()
                    : PlaceMaterial(
                        place: material,
                        shade: switch (pressState) {
                          AdaptivePressState.hovered =>
                            SprintExtras.materialHoverShade,
                          AdaptivePressState.pressed =>
                            SprintExtras.materialPressedShade,
                          _ => 0,
                        },
                      ),
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.all(SprintSpacing.space1),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    format.localTime(start),
                    style: context.text.number.copyWith(
                      color: timeColor,
                      decoration: state == SlotState.full
                          ? TextDecoration.lineThrough
                          : null,
                      decorationColor: timeColor,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  AnimatedSwitcher(
                    key: wordKey,
                    duration: duration,
                    child: Text(
                      word,
                      key: ValueKey<String>(word),
                      style: context.text.micro.copyWith(
                        color: wordColor,
                        fontWeight: few || offer ? FontWeight.w700 : null,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
