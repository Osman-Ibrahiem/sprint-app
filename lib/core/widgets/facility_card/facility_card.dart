import 'package:flutter/material.dart';
import 'package:sprint/core/adaptive/adaptive_pressable.dart';
import 'package:sprint/core/adaptive/adaptive_traits.dart';
import 'package:sprint/core/motion/skeleton.dart';
import 'package:sprint/core/tokens/context_extensions.dart';
import 'package:sprint/core/tokens/reduced_motion.dart';
import 'package:sprint/core/tokens/sprint_extras.dart';
import 'package:sprint/core/tokens/sprint_motion.g.dart';
import 'package:sprint/core/tokens/sprint_radius.g.dart';
import 'package:sprint/core/tokens/sprint_spacing.g.dart';
import 'package:sprint/core/widgets/facility_card/facility_card_data.dart';
import 'package:sprint/core/widgets/place/place_look.dart';
import 'package:sprint/core/widgets/place/place_photo.dart';
import 'package:sprint/l10n/gen/app_localizations.dart';

export 'package:sprint/core/widgets/facility_card/facility_card_data.dart';

/// A facility in the catalogue. The photo of the place is the card: its name,
/// the nearest hour, what is left in it and the one price that applies stand
/// on the photo itself, over the place's own dark colour. The whole card is
/// one pressable target (FacilityCard README, FR-CAT-01, FR-CAT-03).
class FacilityCard extends StatelessWidget {
  const FacilityCard({
    required this.kind,
    required this.place,
    required this.name,
    required this.owningUnit,
    required this.price,
    required this.onTap,
    this.next,
    this.form = const FacilityCardForm.wide(),
    super.key,
  }) : isLoading = false;

  const FacilityCard.loading({
    this.form = const FacilityCardForm.wide(),
    super.key,
  }) : kind = FacilityKind.paid,
       place = PlaceLook.pool,
       name = '',
       owningUnit = '',
       price = const FacilityPrice(),
       next = null,
       onTap = null,
       isLoading = true;

  final FacilityKind kind;
  final PlaceLook place;
  final String name;

  /// Shown on the wide form, spoken on both.
  final String owningUnit;

  /// Null when nothing is left today.
  final FacilityNext? next;
  final FacilityPrice price;
  final FacilityCardForm form;
  final VoidCallback? onTap;
  final bool isLoading;

  static const photoKey = ValueKey<String>('facility-card-photo');
  static const spotsKey = ValueKey<String>('facility-card-spots');
  static const oldPriceKey = ValueKey<String>('facility-card-old-price');
  static const veilKey = ValueKey<String>('facility-card-veil');
  static const loadingKey = ValueKey<String>('facility-card-loading');

  BorderRadius get _radius =>
      form.isTile && !form.roomy ? SprintRadius.mdBorder : SprintRadius.lgBorder;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return ExcludeSemantics(
        child: ConstrainedBox(
          key: loadingKey,
          constraints: BoxConstraints(minHeight: form.minHeight),
          child: Skeleton(height: form.minHeight, borderRadius: _radius),
        ),
      );
    }

    final colors = context.colors;
    final l10n = AppLocalizations.of(context);
    final priceWords = kind == FacilityKind.free
        ? l10n.facilityFree
        : price.amount;
    final next = this.next;
    final spoken = l10n.facilitySpoken(
      name,
      owningUnit,
      next == null
          ? l10n.facilityAvailabilityNone
          : [
              next.spots,
              l10n.facilityNearest(next.time),
            ].join(l10n.catalogueListSeparator),
      priceWords ?? '',
    );
    final ripple =
        AdaptiveTraits.of(context).pressFeedback == PressFeedback.ripple;
    // Text this big covers most of the photo, and Increase Contrast wants more
    // than the gradients give: the place's colour covers all of it.
    final large =
        MediaQuery.textScalerOf(context).scale(1) >
        SprintExtras.navLabelMaxTextScale;
    final covered = large || MediaQuery.highContrastOf(context);
    final placeColor = place.color(colors);

    return AdaptivePressable(
      label: spoken,
      onTap: onTap,
      borderRadius: _radius,
      expand: true,
      // The card shrinks and lightens itself. A pressed colour here only keeps
      // it from fading, and tints the ripple.
      pressedColor: ripple ? colors.onPhotoLight : Colors.transparent,
      builder: (context, state) => AnimatedScale(
        scale: state == AdaptivePressState.pressed
            ? SprintExtras.facilityPressedScale
            : 1,
        duration: ReducedMotion.skip(context, SprintMotion.durationPress),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: form.minHeight),
          child: ClipRRect(
            borderRadius: _radius,
            child: Stack(
              fit: StackFit.passthrough,
              children: [
                Positioned.fill(
                  child: PlacePhoto(
                    key: photoKey,
                    place: place,
                    across: !form.isLead,
                    close: !form.roomy,
                  ),
                ),
                if (covered)
                  Positioned.fill(
                    child: ColoredBox(
                      color: placeColor.withValues(
                        alpha: SprintExtras.photoScrimFew,
                      ),
                    ),
                  )
                else if (!form.isTile)
                  Positioned.fill(child: _SideScrim(color: placeColor)),
                Positioned.fill(
                  child: ColoredBox(
                    key: veilKey,
                    color: colors.onPhotoLight.withValues(
                      alpha: state == AdaptivePressState.hovered
                          ? SprintExtras.photoHoverVeil
                          : 0,
                    ),
                  ),
                ),
                _Words(
                  card: this,
                  priceWords: priceWords,
                  placeColor: placeColor,
                  large: large,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Dark where the name starts, clear where the photo has its subject.
class _SideScrim extends StatelessWidget {
  const _SideScrim({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: AlignmentDirectional.centerStart,
        end: AlignmentDirectional.centerEnd,
        colors: [
          color.withValues(alpha: SprintExtras.photoScrimSide),
          color.withValues(alpha: SprintExtras.photoScrim),
          color.withValues(alpha: 0),
        ],
        // The name takes three fifths of the width at most.
        stops: const [0, 0.62, 0.95],
      ),
    ),
  );
}

/// The name and what is left at the top of the wide form, or at the foot and
/// the top of a tile; the hour and the price at the foot of both.
class _Words extends StatelessWidget {
  const _Words({
    required this.card,
    required this.priceWords,
    required this.placeColor,
    required this.large,
  });

  final FacilityCard card;
  final String? priceWords;
  final Color placeColor;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final form = card.form;
    final text = context.text;
    final onPhoto = context.colors.onPhotoLight;
    final roomy = form.roomy;
    final tile = form.isTile;

    final name = Text(
      card.name,
      style: switch (form) {
        _ when tile && form.isLead => roomy ? text.title : text.button,
        _ when tile => roomy ? text.headline : text.label,
        _ => roomy ? text.pageTitle : text.headline,
      }.copyWith(color: onPhoto),
    );
    final spots = card.next == null
        ? null
        : _Spots(next: card.next!, placeColor: placeColor, roomy: roomy);

    final side = tile
        ? (roomy ? SprintSpacing.space5 : SprintSpacing.space3)
        : (roomy ? SprintSpacing.space5 : SprintSpacing.space4);
    final corner = switch (form) {
      _ when tile => roomy ? SprintSpacing.space3 : SprintSpacing.space2,
      _ => roomy ? SprintSpacing.space4 : SprintSpacing.space3,
    };

    final foot = CustomPaint(
      painter: _FootScrim(color: placeColor, fade: form.minHeight / 3),
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          start: side,
          end: side,
          bottom: roomy ? SprintSpacing.space4 : SprintSpacing.space3,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [if (tile) name, _hourAndPrice(context)],
        ),
      ),
    );

    final Widget head;
    if (tile) {
      head = Padding(
        padding: EdgeInsetsDirectional.only(start: corner, top: corner),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          heightFactor: 1,
          child: spots,
        ),
      );
    } else {
      final names = Padding(
        padding: const EdgeInsetsDirectional.only(top: SprintSpacing.space1),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            name,
            Text(
              card.owningUnit,
              style: (roomy ? text.body : text.caption).copyWith(
                color: onPhoto,
              ),
            ),
          ],
        ),
      );
      head = Padding(
        padding: EdgeInsetsDirectional.only(
          start: side,
          end: corner,
          top: corner,
        ),
        child: large
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                spacing: SprintSpacing.space2,
                children: [names, ?spots],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: SprintSpacing.space2,
                children: [
                  Expanded(flex: 3, child: names),
                  Expanded(
                    flex: 2,
                    child: Align(
                      alignment: AlignmentDirectional.centerEnd,
                      heightFactor: 1,
                      child: spots,
                    ),
                  ),
                ],
              ),
      );
    }

    // Painted from the foot up, so its scrim never dims the words above it.
    return Column(
      verticalDirection: VerticalDirection.up,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      mainAxisSize: MainAxisSize.min,
      children: [
        foot,
        const SizedBox(height: SprintSpacing.space3),
        head,
      ],
    );
  }

  Widget _hourAndPrice(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final form = card.form;
    final style = switch (form) {
      _ when form.isTile && !form.roomy => context.text.micro,
      _ when form.roomy && !form.isTile => context.text.bodyStrong,
      _ => context.text.label,
    }.copyWith(color: context.colors.onPhotoLight);
    final next = card.next;
    final hour = next == null
        ? l10n.facilityAvailabilityNone
        // A small tile has room for the hour alone.
        : form.isTile && !form.roomy
        ? next.time
        : l10n.facilityNearest(next.time);
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      spacing: SprintSpacing.space2,
      children: [
        Text(hour, style: style),
        if (priceWords != null)
          Text.rich(
            TextSpan(
              children: [
                if (card.price.oldAmount != null) ...[
                  TextSpan(
                    text: card.price.oldAmount,
                    // Cairo's own line is too thin to see over a photo.
                    style: style.copyWith(
                      decoration: TextDecoration.lineThrough,
                      decorationColor: style.color,
                      decorationThickness: SprintExtras.photoStrikeThickness,
                    ),
                  ),
                  const TextSpan(text: '  '),
                ],
                TextSpan(text: priceWords),
              ],
            ),
            key: card.price.oldAmount == null ? null : FacilityCard.oldPriceKey,
            style: style,
          ),
      ],
    );
  }
}

/// What is left in the nearest hour, on the place's own colour.
class _Spots extends StatelessWidget {
  const _Spots({
    required this.next,
    required this.placeColor,
    required this.roomy,
  });

  final FacilityNext next;
  final Color placeColor;
  final bool roomy;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      key: FacilityCard.spotsKey,
      decoration: BoxDecoration(
        color: placeColor.withValues(
          alpha: next.few
              ? SprintExtras.photoScrimFew
              : SprintExtras.photoScrim,
        ),
        borderRadius: SprintRadius.fullBorder,
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.symmetric(
          horizontal: roomy ? SprintSpacing.space3 : SprintSpacing.space2,
          vertical: roomy ? SprintSpacing.space1 : SprintSpacing.space1 / 2,
        ),
        child: Text(
          next.spots,
          style: context.text.micro.copyWith(
            color: next.few ? colors.onPhotoFew : colors.onPhotoLight,
          ),
        ),
      ),
    );
  }
}

/// The place's colour behind the words at the foot, however many lines they
/// take, then a fade above them.
class _FootScrim extends CustomPainter {
  const _FootScrim({required this.color, required this.fade});

  final Color color;
  final double fade;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTRB(0, -fade, size.width, size.height);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            color.withValues(alpha: SprintExtras.photoScrimFoot),
            color.withValues(alpha: SprintExtras.photoScrimFew),
            color.withValues(alpha: 0),
          ],
          stops: [0, size.height / rect.height, 1],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_FootScrim old) => old.color != color || old.fade != fade;
}
