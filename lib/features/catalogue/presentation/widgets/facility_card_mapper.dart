import 'package:flutter/foundation.dart';
import 'package:sprint/core/l10n/sprint_format.dart';
import 'package:sprint/core/providers/session_provider.dart';
import 'package:sprint/core/widgets/facility_card/facility_card.dart';
import 'package:sprint/features/catalogue/domain/facility.dart';
import 'package:sprint/features/catalogue/domain/facility_summary.dart';
import 'package:sprint/features/catalogue/domain/price.dart';
import 'package:sprint/features/catalogue/presentation/facility_place_look.dart';
import 'package:sprint/l10n/gen/app_localizations.dart';

/// The card of [summary] for the person looking at it. They see one price,
/// their own tier's; a guest sees the full price, the one a new account pays
/// (BR-21), and both tiers on the facility's own page. Prices that differ over
/// the units read "from" the lowest.
FacilityCard facilityCardOf({
  required FacilitySummary summary,
  required Session session,
  required AppLocalizations l10n,
  required VoidCallback onTap,
  FacilityCardForm form = const FacilityCardForm.wide(),
  Key? key,
}) {
  final format = SprintFormat(l10n.localeName);
  final facility = summary.facility;
  final next = summary.today.next;
  final internal = !session.isGuest && session.tier == PriceTier.internal;
  final range = internal ? summary.priceInternal : summary.priceExternal;
  return FacilityCard(
    key: key,
    kind: summary.kind,
    place: facility.type.placeLook,
    name: facility.name,
    owningUnit: summary.owningUnitName,
    form: form,
    next: next == null
        ? null
        : FacilityNext(
            time: format.time(next.start),
            spots: !next.isShared
                ? l10n.facilityVacant
                : next.isFew
                ? l10n.slotFewLeft(next.places)
                : l10n.slotAvailablePlaces(next.places),
            few: next.isFew,
          ),
    price: FacilityPrice(
      amount: facility.isFree || range == null
          ? null
          : range.isSingle
          ? format.price(range.min)
          : l10n.facilityPriceFrom(format.price(range.min)),
    ),
    onTap: onTap,
  );
}

/// The Arabic or English label of a facility type.
String typeLabelOf(FacilityType type, AppLocalizations l10n) => switch (type) {
      FacilityType.swimming => l10n.catalogueTypeSwimming,
      FacilityType.football => l10n.catalogueTypeFootball,
      FacilityType.gym => l10n.catalogueTypeGym,
      FacilityType.tennis => l10n.catalogueTypeTennis,
      FacilityType.hall => l10n.catalogueTypeHall,
      FacilityType.training => l10n.catalogueTypeTraining,
    };
