/// Plain values a [FacilityCard] shows (data-model.md). The caller decides
/// every one of them; the card never reads a repository.
library;

import 'package:sprint/core/tokens/sprint_extras.dart';

enum FacilityKind { paid, free, withTrainer }

enum AvailabilityLevel { plenty, few, none }

/// The nearest hour that can still be booked today, in display words.
class FacilityNext {
  const FacilityNext({
    required this.time,
    required this.spots,
    this.few = false,
  });

  /// "2:00 م".
  final String time;

  /// "39 مكان", "فاضل 4", or "فاضي" for a place one booking takes whole.
  final String spots;

  /// The last places (BR-45). [spots] says it in words too.
  final bool few;
}

/// The one amount the user pays. An offer carries the struck [oldAmount].
/// Free facilities carry neither.
class FacilityPrice {
  const FacilityPrice({this.amount, this.oldAmount});

  /// Display strings (from `SprintFormat.price`).
  final String? amount;
  final String? oldAmount;
}

/// The two shapes of a card (FacilityCard README).
class FacilityCardForm {
  /// A row of the facilities list: the name over the quiet side of the photo,
  /// the hour and the price along its foot.
  const FacilityCardForm.wide({
    this.minHeight = SprintExtras.facilityWideHeight,
    this.roomy = false,
  }) : isTile = false,
       isLead = false;

  /// A tile of the home's mosaic: everything at its foot.
  const FacilityCardForm.tile({
    this.minHeight = SprintExtras.facilityTileHeight,
    this.roomy = false,
    this.isLead = false,
  }) : isTile = true;

  final bool isTile;

  /// The one big tile, with a bigger name.
  final bool isLead;

  /// Tablet and web sizes: bigger text, wider margins, the whole place.
  final bool roomy;
  final double minHeight;
}
