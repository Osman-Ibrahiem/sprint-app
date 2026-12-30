import 'package:flutter/material.dart';
import 'package:sprint/core/tokens/sprint_spacing.g.dart';
import 'package:sprint/core/widgets/place/place_look.dart';
import 'package:sprint/core/widgets/slot_chip/slot_chip.dart';
import 'package:sprint/core/widgets/slot_chip/slot_state.dart';
import 'package:sprint/features/demo/presentation/component_gallery/gallery_section.dart';
import 'package:sprint/l10n/gen/app_localizations.dart';

/// Every chip state, an offer, and the chosen hour in each place's material.
class SlotChipSection extends StatelessWidget {
  const SlotChipSection({
    required this.l10n,
    required this.fewLeftThreshold,
    super.key,
  });

  final AppLocalizations l10n;
  final int fewLeftThreshold;

  static final _start = DateTime(2026, 11, 10, 18);

  @override
  Widget build(BuildContext context) {
    return GallerySection(
      title: l10n.gallerySlotChipSection,
      caption:
          '${l10n.gallerySampleNote} · ${l10n.slotFewLeft(fewLeftThreshold)}',
      children: [
        for (final state in SlotState.values)
          GalleryRow(
            label: switch (state) {
              SlotState.available => l10n.slotAvailableWord,
              SlotState.selected => l10n.slotSelected,
              SlotState.fewLeft => l10n.slotFewLeft(2),
              SlotState.full => l10n.slotFull,
              SlotState.past => l10n.slotPast,
              SlotState.inRange => l10n.slotInRange,
            },
            child: SlotChip(
              start: _start,
              state: state,
              remaining: state == SlotState.available
                  ? 5
                  : state == SlotState.fewLeft
                      ? 2
                      : state == SlotState.full
                          ? 0
                          : null,
              fewLeftThreshold: fewLeftThreshold,
              price: 120,
              onSelected: () {},
            ),
          ),
        GalleryRow(
          label: l10n.slotDiscount(30),
          child: SlotChip(
            start: _start,
            state: SlotState.available,
            remaining: 5,
            discountPercent: 30,
            fewLeftThreshold: fewLeftThreshold,
            onSelected: () {},
          ),
        ),
        // The chosen hour in each place's own material.
        GalleryRow(
          label: l10n.slotSelected,
          child: Wrap(
            spacing: SprintSpacing.space1,
            runSpacing: SprintSpacing.space1,
            children: [
              for (final place in PlaceLook.values)
                SlotChip(
                  start: _start.add(Duration(hours: place.index)),
                  state: SlotState.selected,
                  remaining: 5,
                  place: place,
                  fewLeftThreshold: fewLeftThreshold,
                  onSelected: () {},
                ),
            ],
          ),
        ),
      ],
    );
  }
}
