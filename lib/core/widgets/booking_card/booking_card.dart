import 'package:flutter/material.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:sprint/core/adaptive/adaptive_pressable.dart';
import 'package:sprint/core/adaptive/adaptive_traits.dart';
import 'package:sprint/core/l10n/sprint_icon.dart';
import 'package:sprint/core/motion/skeleton.dart';
import 'package:sprint/core/tokens/context_extensions.dart';
import 'package:sprint/core/tokens/reduced_motion.dart';
import 'package:sprint/core/tokens/sprint_extras.dart';
import 'package:sprint/core/tokens/sprint_motion.g.dart';
import 'package:sprint/core/tokens/sprint_radius.g.dart';
import 'package:sprint/core/tokens/sprint_size.g.dart';
import 'package:sprint/core/tokens/sprint_spacing.g.dart';
import 'package:sprint/core/widgets/place/place_look.dart';
import 'package:sprint/core/widgets/place/place_photo.dart';
import 'package:sprint/core/widgets/ticket/ticket.dart';

/// What is on the stub of a booking that is coming: the day.
class BookingCardDay {
  const BookingCardDay({
    required this.name,
    required this.number,
    required this.month,
    this.soon = false,
  });

  /// "الخميس", or "النهارده" and "بكرة" when it is [soon].
  final String name;
  final String number;
  final String month;
  final bool soon;
}

/// What is left where the stub was once a booking is over: its state in a
/// word, and the money.
class BookingCardEnd {
  const BookingCardEnd({
    required this.word,
    required this.attended,
    this.note,
  });

  final String word;
  final bool attended;

  /// "80 ج.م", "رجع 120 ج.م".
  final String? note;
}

/// One booking in "حجوزاتي": a small ticket on its side, the photo of the
/// place with its name on it, and the stub (BookingCard README, FR-MYB-02).
/// A booking that is over has its stub torn off. The whole card is one
/// target. Plain values only: the caller words them.
class BookingCard extends StatelessWidget {
  const BookingCard.coming({
    required this.place,
    required this.name,
    required String time,
    required this.note,
    required BookingCardDay this.day,
    required this.onTap,
    required this.semanticLabel,
    this.urgent = false,
    this.selected = false,
    super.key,
  }) : line = time,
       end = null,
       isLoading = false;

  const BookingCard.over({
    required this.place,
    required this.name,
    required String date,
    required String time,
    required BookingCardEnd this.end,
    required this.onTap,
    required this.semanticLabel,
    this.selected = false,
    super.key,
  }) : line = date,
       note = time,
       urgent = false,
       day = null,
       isLoading = false;

  const BookingCard.loading({super.key})
    : place = PlaceLook.hall,
      name = '',
      line = '',
      note = '',
      urgent = false,
      day = null,
      end = null,
      onTap = null,
      semanticLabel = '',
      selected = false,
      isLoading = true;

  final PlaceLook place;
  final String name;

  /// Under the name: the hours, or the date of one that is over.
  final String line;

  /// Under that: the lane and the coach, or the hours of one that is over.
  final String note;

  /// The note cannot wait: the time left to pay.
  final bool urgent;
  final BookingCardDay? day;
  final BookingCardEnd? end;

  /// Open beside the list.
  final bool selected;
  final VoidCallback? onTap;

  /// The whole card read as one node: status, date, facility, notes, code,
  /// action.
  final String semanticLabel;
  final bool isLoading;

  static const selectedKey = ValueKey<String>('booking-card-selected');
  static const photoKey = ValueKey<String>('booking-card-photo');
  static const wordsKey = ValueKey<String>('booking-card-words');
  static const stubKey = ValueKey<String>('booking-card-stub');
  static const veilKey = ValueKey<String>('booking-card-veil');

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Skeleton(
        height: SprintExtras.bookingCardHeight,
        borderRadius: SprintRadius.lgBorder,
      );
    }
    final colors = context.colors;
    final ripple =
        AdaptiveTraits.of(context).pressFeedback == PressFeedback.ripple;
    // The stub is too narrow for text this big: it goes under the photo.
    final large =
        MediaQuery.textScalerOf(context).scale(1) >
        SprintExtras.navLabelMaxTextScale;

    final card = AdaptivePressable(
      label: semanticLabel,
      selected: selected,
      onTap: onTap,
      expand: true,
      borderRadius: SprintRadius.lgBorder,
      // As FacilityCard: the card shrinks itself, and this colour only tints
      // the ripple.
      pressedColor: ripple ? colors.onPhotoLight : Colors.transparent,
      builder: (context, state) => ExcludeSemantics(
        child: AnimatedScale(
          scale: state == AdaptivePressState.pressed
              ? SprintExtras.facilityPressedScale
              : 1,
          duration: ReducedMotion.skip(context, SprintMotion.durationPress),
          child: _paper(
            large: large,
            hovered: state == AdaptivePressState.hovered,
          ),
        ),
      ),
    );

    const ring = SprintExtras.bookingCardRing;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Around the card and what is left of its stub, so nothing moves.
        if (selected)
          PositionedDirectional(
            start: -ring,
            end: -ring,
            top: -ring,
            bottom: -ring,
            child: DecoratedBox(
              key: selectedKey,
              decoration: BoxDecoration(
                color: colors.cardSelected,
                borderRadius: BorderRadius.circular(SprintRadius.lg + ring),
              ),
            ),
          ),
        card,
      ],
    );
  }

  Widget _paper({required bool large, required bool hovered}) {
    final photo = _Photo(card: this, large: large, hovered: hovered);
    if (day case final day?) {
      return Ticket.card(
        axis: large ? Axis.vertical : Axis.horizontal,
        body: photo,
        stub: _DayStub(key: stubKey, day: day),
      );
    }
    final end = _End(key: stubKey, end: this.end!);
    return large
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Ticket.card(tornEdge: TicketEdge.foot, body: photo),
              Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  vertical: SprintSpacing.space2,
                ),
                child: end,
              ),
            ],
          )
        : Row(
            children: [
              Expanded(
                child: Ticket.card(tornEdge: TicketEdge.end, body: photo),
              ),
              SizedBox(width: SprintSize.stubWidth, child: end),
            ],
          );
  }
}

/// The photo with the booking's words on it, over the place's dark colour.
class _Photo extends StatelessWidget {
  const _Photo({
    required this.card,
    required this.large,
    required this.hovered,
  });

  final BookingCard card;
  final bool large;
  final bool hovered;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    final over = card.end != null;
    final placeColor = card.place.color(colors);
    // Big text covers most of the photo, and Increase Contrast wants more
    // than the gradient gives (as FacilityCard).
    final covered = large || MediaQuery.highContrastOf(context);
    final photo = PlacePhoto(key: BookingCard.photoKey, place: card.place);

    final words = Padding(
      padding: EdgeInsetsDirectional.only(
        start: SprintSpacing.space4,
        end: large ? SprintSpacing.space4 : 0,
        top: SprintSpacing.space3,
        bottom: SprintSpacing.space3,
      ),
      child: Column(
        key: BookingCard.wordsKey,
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            card.name,
            style: text.headline.copyWith(color: colors.onPhotoLight),
          ),
          Text(
            card.line,
            style: text.label.copyWith(color: colors.onPhotoLight),
          ),
          Text(
            card.note,
            style: (card.urgent ? text.fieldLabel : text.caption).copyWith(
              color: card.urgent ? colors.onPhotoFew : colors.onPhotoLight,
            ),
          ),
        ],
      ),
    );

    return ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: SprintExtras.bookingCardHeight,
      ),
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          Positioned.fill(
            child: over
                ? ColorFiltered(
                    colorFilter: SprintExtras.photoOverFilter,
                    child: photo,
                  )
                : photo,
          ),
          Positioned.fill(
            child: covered
                ? ColoredBox(
                    color: placeColor.withValues(
                      alpha: SprintExtras.photoScrimFew,
                    ),
                  )
                : _Scrim(color: placeColor, over: over),
          ),
          Positioned.fill(
            child: ColoredBox(
              key: BookingCard.veilKey,
              color: colors.onPhotoLight.withValues(
                alpha: hovered ? SprintExtras.photoHoverVeil : 0,
              ),
            ),
          ),
          if (large)
            words
          else
            FractionallySizedBox(
              widthFactor: SprintExtras.bookingCardWords,
              alignment: AlignmentDirectional.centerStart,
              child: words,
            ),
        ],
      ),
    );
  }
}

/// Dark where the words start. A coming booking's photo is clear at the stub;
/// one that is over stays dim.
class _Scrim extends StatelessWidget {
  const _Scrim({required this.color, required this.over});

  final Color color;
  final bool over;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: AlignmentDirectional.centerStart,
        end: AlignmentDirectional.centerEnd,
        colors: [
          for (final alpha in over
              ? SprintExtras.bookingScrimOver
              : SprintExtras.bookingScrim)
            color.withValues(alpha: alpha),
        ],
        stops: SprintExtras.bookingScrimStops,
      ),
    ),
  );
}

/// White in both themes: a piece of paper on the photo.
class _DayStub extends StatelessWidget {
  const _DayStub({required this.day, super.key});

  final BookingCardDay day;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    return ColoredBox(
      color: colors.paper,
      child: Padding(
        padding: const EdgeInsetsDirectional.all(SprintSpacing.space2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              day.name,
              textAlign: TextAlign.center,
              style: text.fieldLabel.copyWith(
                color: day.soon ? colors.paperAccent : colors.paperInkMuted,
              ),
            ),
            Text(
              day.number,
              textAlign: TextAlign.center,
              style: text.numberDay.copyWith(color: colors.paperInk),
            ),
            Text(
              day.month,
              textAlign: TextAlign.center,
              style: text.caption.copyWith(color: colors.paperInkMuted),
            ),
          ],
        ),
      ),
    );
  }
}

/// On the page itself, where the stub was.
class _End extends StatelessWidget {
  const _End({required this.end, super.key});

  final BookingCardEnd end;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: SprintSpacing.space1,
          children: [
            SprintIcon(
              end.attended ? PhosphorIconsBold.check : PhosphorIconsBold.x,
              size: SprintSize.iconSm,
              color: colors.ink,
            ),
            Flexible(
              child: Text(
                end.word,
                style: text.label.copyWith(color: colors.ink),
              ),
            ),
          ],
        ),
        if (end.note case final note?)
          Text(
            note,
            textAlign: TextAlign.center,
            style: text.caption.copyWith(color: colors.inkMuted),
          ),
      ],
    );
  }
}
