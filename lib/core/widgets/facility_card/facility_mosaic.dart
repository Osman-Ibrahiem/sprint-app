import 'package:flutter/widgets.dart';
import 'package:sprint/core/tokens/sprint_extras.dart';
import 'package:sprint/core/tokens/sprint_spacing.g.dart';
import 'package:sprint/core/widgets/facility_card/facility_card_data.dart';

/// The home's facilities as tiles of different sizes: a big one, two beside
/// it, then pairs. The first card given is the big one. With large text the
/// tiles are too narrow for a name, so they stand under each other as wide
/// cards (FacilityCard README § الموزاييك).
class FacilityMosaic extends StatelessWidget {
  const FacilityMosaic({required this.count, required this.builder, super.key});

  final int count;

  /// Builds card [index] in the form its place in the mosaic asks for.
  final Widget Function(BuildContext context, int index, FacilityCardForm form)
  builder;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final large =
          MediaQuery.textScalerOf(context).scale(1) >
          SprintExtras.navLabelMaxTextScale;
      if (large) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: SprintSpacing.space2,
          children: [
            for (var i = 0; i < count; i++)
              builder(context, i, const FacilityCardForm.wide()),
          ],
        );
      }

      final roomy = box.maxWidth >= SprintExtras.facilityGridMinWidth;
      final gap = roomy ? SprintSpacing.space3 : SprintSpacing.space2;
      final lead = FacilityCardForm.tile(
        minHeight: roomy
            ? SprintExtras.facilityLeadHeightWide
            : SprintExtras.facilityLeadHeight,
        roomy: roomy,
        isLead: true,
      );
      final small = FacilityCardForm.tile(
        minHeight: roomy
            ? SprintExtras.facilityTileHeightWide
            : SprintExtras.facilityTileHeight,
        roomy: roomy,
      );
      final pair = FacilityCardForm.tile(
        minHeight: roomy
            ? SprintExtras.facilityPairHeightWide
            : SprintExtras.facilityPairHeight,
        roomy: roomy,
      );

      Widget row(List<Widget> children) => IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: gap,
          children: children,
        ),
      );
      Widget stack(int above, int below, {required int flex}) => Expanded(
        flex: flex,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: gap,
          children: [
            Expanded(child: builder(context, above, small)),
            Expanded(child: builder(context, below, small)),
          ],
        ),
      );

      final rows = <Widget>[];
      var at = 0;
      if (count >= 5 && box.maxWidth >= SprintExtras.facilityGridWebWidth) {
        rows.add(
          row([
            Expanded(flex: 7, child: builder(context, 0, lead)),
            stack(1, 3, flex: 6),
            stack(2, 4, flex: 6),
          ]),
        );
        at = 5;
      } else if (count >= 3) {
        rows.add(
          row([
            Expanded(flex: 10, child: builder(context, 0, lead)),
            stack(1, 2, flex: 7),
          ]),
        );
        at = 3;
      }
      for (var wideFirst = false; at < count; wideFirst = !wideFirst) {
        final two = at + 1 < count;
        rows.add(
          row([
            Expanded(
              flex: wideFirst ? 10 : 7,
              child: builder(context, at, pair),
            ),
            if (two)
              Expanded(
                flex: wideFirst ? 7 : 10,
                child: builder(context, at + 1, pair),
              ),
          ]),
        );
        at += two ? 2 : 1;
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: gap,
        children: rows,
      );
    },
  );
}
