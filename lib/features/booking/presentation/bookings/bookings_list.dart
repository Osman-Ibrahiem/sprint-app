import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:sprint/app/router/routes.dart';
import 'package:sprint/core/adaptive/adaptive_refresh.dart';
import 'package:sprint/core/time/clock_provider.dart';
import 'package:sprint/core/tokens/sprint_spacing.g.dart';
import 'package:sprint/core/widgets/booking_card/booking_card.dart';
import 'package:sprint/features/booking/presentation/bookings/booking_row_data.dart';
import 'package:sprint/features/booking/presentation/providers/my_bookings_providers.dart';
import 'package:sprint/features/booking/presentation/widgets/empty_state.dart';
import 'package:sprint/core/widgets/sprint_button/sprint_button.dart';
import 'package:sprint/core/window/bottom_clearance.dart';
import 'package:sprint/l10n/gen/app_localizations.dart';

/// The tickets of one segment, or its empty state (US-14, FR-MYB-02): skeletons
/// while loading, never a spinner. [header] scrolls with the list.
class BookingsList extends ConsumerWidget {
  const BookingsList({
    required this.segment,
    required this.selectedId,
    required this.hasUpcoming,
    required this.hasPast,
    required this.onOpen,
    this.header = const [],
    this.margin = 0,
    super.key,
  });

  final BookingSegment segment;

  /// The selected row (wide only); null draws none.
  final String? selectedId;
  final bool hasUpcoming;
  final bool hasPast;
  final ValueChanged<String> onOpen;
  final List<Widget> header;

  /// At both sides, inside the scroll: the frame and the shadow of a card
  /// reach into it.
  final double margin;

  static const emptyKey = ValueKey<String>('bookings-empty');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final rows = ref.watch(myBookingRowsProvider(segment));
    final now = ref.watch(appClockProvider).now();

    Future<void> refresh() async {
      ref.invalidate(myBookingsProvider(segment));
      await ref.read(myBookingRowsProvider(segment).future);
    }

    Widget body(List<Widget> children) => AdaptiveRefresh(
      onRefresh: refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsetsDirectional.only(
          start: margin,
          end: margin,
          bottom: bottomClearance(context),
        ),
        children: [...header, ...children],
      ),
    );

    return rows.when(
      loading: () => body([
        for (var i = 0; i < 3; i++) ...[
          const BookingCard.loading(),
          const SizedBox(height: SprintSpacing.space3),
        ],
      ]),
      error: (_, _) => body([
        EmptyState(
          icon: PhosphorIconsRegular.warningCircle,
          title: l10n.bookingsLoadError,
          actionLabel: l10n.bookingsRetry,
          onAction: refresh,
        ),
      ]),
      data: (list) {
        if (list.isEmpty) return body([_empty(context, l10n)]);
        return body([
          for (final info in list) ...[
            bookingCardOf(
              context,
              info,
              now,
              selected: info.booking.id == selectedId,
              onTap: () => onOpen(info.booking.id),
            ),
            const SizedBox(height: SprintSpacing.space3),
          ],
        ]);
      },
    );
  }

  Widget _empty(BuildContext context, AppLocalizations l10n) {
    final nothing = !hasUpcoming && !hasPast;
    final (title, body) = nothing
        ? (l10n.bookingsEmptyTitle, l10n.bookingsEmptyBody)
        : segment == BookingSegment.upcoming
        ? (l10n.bookingsUpcomingEmptyTitle, l10n.bookingsUpcomingEmptyBody)
        : (l10n.bookingsPastEmptyTitle, null);
    final browse = segment == BookingSegment.upcoming;
    return SizedBox(
      key: emptyKey,
      child: EmptyState(
        icon: PhosphorIconsRegular.ticket,
        title: title,
        body: body,
        actionLabel: browse ? l10n.bookingsBrowse : null,
        actionVariant: SprintButtonVariant.primary,
        onAction: browse ? () => context.go(AppPaths.facilities) : null,
      ),
    );
  }
}
