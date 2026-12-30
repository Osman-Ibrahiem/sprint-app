import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sprint/core/l10n/sprint_format.dart';
import 'package:sprint/core/providers/data_providers.dart';
import 'package:sprint/core/tokens/sprint_extras.dart';
import 'package:sprint/core/tokens/sprint_spacing.g.dart';
import 'package:sprint/core/widgets/facility_card/facility_card.dart';
import 'package:sprint/core/widgets/facility_card/facility_mosaic.dart';
import 'package:sprint/features/catalogue/domain/catalogue_repository.dart';
import 'package:sprint/features/catalogue/domain/facility.dart';
import 'package:sprint/features/catalogue/domain/price.dart';
import 'package:sprint/features/catalogue/domain/home_content.dart';
import 'package:sprint/features/catalogue/presentation/facility_place_look.dart';
import 'package:sprint/features/demo/presentation/component_gallery/gallery_section.dart';
import 'package:sprint/l10n/gen/app_localizations.dart';

/// Cards built from the seed facilities through the repositories (FR-066): the
/// home's mosaic, the rows of the facilities list with the last places, an
/// offer and a day with nothing left, the tablet size, and the loading forms.
class FacilityCardSection extends ConsumerWidget {
  const FacilityCardSection({required this.l10n, super.key});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalogue = ref.watch(catalogueRepositoryProvider);
    final format = SprintFormat(Localizations.localeOf(context).languageCode);
    return GallerySection(
      title: l10n.galleryFacilityCardSection,
      caption: l10n.gallerySampleNote,
      children: [
        FutureBuilder<List<_Row>>(
          future: _load(catalogue),
          builder: (context, snapshot) {
            final rows = snapshot.data ?? const <_Row>[];
            return Wrap(
              spacing: SprintSpacing.space4,
              runSpacing: SprintSpacing.space4,
              children: [
                if (rows.isNotEmpty) ...[
                  SizedBox(
                    width: SprintExtras.ticketWidth,
                    child: FacilityMosaic(
                      count: homeFeaturedLimit,
                      builder: (_, index, form) =>
                          _card(rows[index], index, format, form),
                    ),
                  ),
                  SizedBox(
                    width: SprintExtras.ticketWidth,
                    child: Column(
                      spacing: SprintSpacing.space3,
                      children: [
                        for (final (index, row) in rows.indexed)
                          _card(row, index, format),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: SprintExtras.facilityGridMinWidth,
                    child: _card(
                      rows.first,
                      0,
                      format,
                      const FacilityCardForm.wide(
                        minHeight: SprintExtras.facilityWideHeightTablet,
                        roomy: true,
                      ),
                    ),
                  ),
                ],
                const SizedBox(
                  width: SprintExtras.ticketWidth,
                  child: FacilityCard.loading(),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _card(
    _Row row,
    int index,
    SprintFormat format, [
    FacilityCardForm form = const FacilityCardForm.wide(),
  ]) {
    final f = row.facility;
    final price = row.internal;
    final offer = index == 3 && price != null;
    final shared = index == 0 || index == 2;
    return FacilityCard(
      kind: f.isFree
          ? FacilityKind.free
          : f.requiresTrainer
          ? FacilityKind.withTrainer
          : FacilityKind.paid,
      place: f.type.placeLook,
      name: f.name,
      owningUnit: row.owner,
      form: form,
      next: index == 5
          ? null
          : FacilityNext(
              time: format.localTime(DateTime(2026, 11, 10, 14 + index)),
              spots: !shared
                  ? l10n.facilityVacant
                  : index == 2
                  ? l10n.slotFewLeft(4)
                  : l10n.slotAvailablePlaces(39),
              few: index == 2,
            ),
      price: FacilityPrice(
        amount: price == null ? null : format.price(offer ? price * 0.8 : price),
        oldAmount: offer ? format.price(price) : null,
      ),
      onTap: () {},
    );
  }

  Future<List<_Row>> _load(CatalogueRepository catalogue) async {
    final facilities = await catalogue.listFacilities();
    final owners = {
      for (final o in await catalogue.listOwningUnits()) o.id: o.name,
    };
    final rows = <_Row>[];
    for (final f in facilities) {
      final units = await catalogue.listUnits(f.id);
      int? internal;
      if (units.isNotEmpty) {
        final prices = await catalogue.prices(units.first.id);
        for (final p in prices) {
          if (p.tier == PriceTier.internal) internal = p.amount;
        }
      }
      rows.add(_Row(f, owners[f.owningUnitId] ?? '', internal));
    }
    return rows;
  }
}

class _Row {
  const _Row(this.facility, this.owner, this.internal);
  final Facility facility;
  final String owner;
  final int? internal;
}
