import 'package:sprint/core/widgets/place/place_look.dart';
import 'package:sprint/features/catalogue/domain/facility.dart';

/// Which look each facility type takes. A trainer-led place is indoors.
extension FacilityPlaceLook on FacilityType {
  PlaceLook get placeLook => switch (this) {
    FacilityType.swimming => PlaceLook.pool,
    FacilityType.football => PlaceLook.pitch,
    FacilityType.gym => PlaceLook.gym,
    FacilityType.tennis => PlaceLook.tennis,
    FacilityType.hall || FacilityType.training => PlaceLook.hall,
  };
}
