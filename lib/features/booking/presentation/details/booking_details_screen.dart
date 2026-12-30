import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:sprint/app/router/routes.dart';
import 'package:sprint/core/adaptive/adaptive_app_bar.dart';
import 'package:sprint/core/adaptive/adaptive_back_button.dart';
import 'package:sprint/core/l10n/sprint_format.dart';
import 'package:sprint/core/motion/skeleton.dart';
import 'package:sprint/core/time/cairo_time.dart';
import 'package:sprint/core/time/clock_provider.dart';
import 'package:sprint/core/tokens/context_extensions.dart';
import 'package:sprint/core/tokens/sprint_extras.dart';
import 'package:sprint/core/tokens/sprint_spacing.g.dart';
import 'package:sprint/core/widgets/booking_ticket/booking_ticket.dart';
import 'package:sprint/core/widgets/photo_page/photo_page.dart';
import 'package:sprint/core/window/bottom_clearance.dart';
import 'package:sprint/features/booking/domain/booking.dart';
import 'package:sprint/features/booking/domain/schedule_selection.dart';
import 'package:sprint/features/booking/presentation/bookings/booking_row_data.dart';
import 'package:sprint/features/catalogue/domain/price.dart';
import 'package:sprint/features/catalogue/presentation/facility_place_look.dart';
import 'package:sprint/features/booking/presentation/details/details_actions.dart';
import 'package:sprint/features/booking/presentation/details/receipt_link.dart';
import 'package:sprint/features/booking/presentation/details/status_banner.dart';
import 'package:sprint/features/booking/presentation/providers/my_bookings_providers.dart';
import 'package:sprint/features/booking/presentation/widgets/empty_state.dart';
import 'package:sprint/l10n/gen/app_localizations.dart';

/// The details of one booking of the signed-in person for every status
/// (US-13, US-14, FR-MYB-02, BR-17, BR-30). Pushed on compact; the detail pane
/// of "حجوزاتي" from the medium class. Another person's booking id shows the
/// not-found state and reveals nothing (FR-009).
class BookingDetailsScreen extends StatelessWidget {
  const BookingDetailsScreen({required this.bookingId, super.key});

  final String bookingId;

  @override
  Widget build(BuildContext context) =>
      BookingDetailsView(bookingId: bookingId);
}

/// A coming booking is its ticket over the photo of its place; one that is
/// over is on the plain page.
class BookingDetailsView extends ConsumerStatefulWidget {
  const BookingDetailsView({
    required this.bookingId,
    this.panel = false,
    super.key,
  });

  final String bookingId;

  /// Beside the list of "حجوزاتي": the photo is a panel with round corners,
  /// and nothing leads back.
  final bool panel;

  static const notFoundKey = ValueKey<String>('details-not-found');
  static const tierKey = ValueKey<String>('details-tier');
  static const refundedKey = ValueKey<String>('details-refunded');
  static const refundWayKey = ValueKey<String>('details-refund-way');

  @override
  ConsumerState<BookingDetailsView> createState() => _BookingDetailsViewState();
}

class _BookingDetailsViewState extends ConsumerState<BookingDetailsView> {
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    // The hold countdown and the cutoff follow the clock; the repository
    // writes (no-show, expiry) already refresh the provider.
    _tick = Timer.periodic(SprintExtras.detailsRefreshPeriod, (_) {
      if (mounted) {
        ref.invalidate(bookingDetailsProvider(widget.bookingId));
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(bookingDetailsProvider(widget.bookingId));
    final now = ref.watch(appClockProvider).now();

    return async.when(
      loading: () => _plain(
        const Padding(
          padding: EdgeInsetsDirectional.all(SprintSpacing.space4),
          child: Skeleton(height: SprintExtras.bookingCardHeight),
        ),
      ),
      error: (_, _) => _plain(
        EmptyState(
          icon: PhosphorIconsRegular.warningCircle,
          title: l10n.bookingsLoadError,
          actionLabel: l10n.bookingsRetry,
          onAction: () =>
              ref.invalidate(bookingDetailsProvider(widget.bookingId)),
        ),
      ),
      data: (details) {
        if (details == null) return _plain(_notFound(context, l10n));
        return switch (details.booking.status) {
          BookingStatus.confirmed || BookingStatus.pendingPayment => _coming(
            context,
            l10n,
            details,
            now,
          ),
          _ => _plain(_over(context, l10n, details, now)),
        };
      },
    );
  }

  void _back() =>
      context.canPop() ? context.pop() : context.go(AppPaths.bookings);

  /// The page with no photo, under its title.
  Widget _plain(Widget body) {
    final title = AppLocalizations.of(context).bookingDetailsTitle;
    if (!widget.panel) {
      return Column(
        children: [
          AdaptiveAppBar(
            title: title,
            leading: AdaptiveBackButton(onPressed: _back),
          ),
          Expanded(child: body),
        ],
      );
    }
    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              SprintSpacing.space6,
              SprintSpacing.space6,
              SprintSpacing.space6,
              SprintSpacing.space2,
            ),
            child: Semantics(
              header: true,
              child: Text(title, style: context.text.title),
            ),
          ),
          Expanded(child: ClipRect(child: body)),
        ],
      ),
    );
  }

  /// The ticket over the photo of its place.
  Widget _coming(
    BuildContext context,
    AppLocalizations l10n,
    BookingDetails d,
    DateTime now,
  ) {
    final b = d.booking;
    final pending = b.status == BookingStatus.pendingPayment;
    final next = ref.watch(myBookingsProvider(BookingSegment.upcoming)).value;
    final canCancel = d.cancelPreview.canCancel;
    final page = LayoutBuilder(
      builder: (context, box) {
        // On a wide page the one button moves up beside the title.
        final roomy =
            box.maxWidth - PhotoPage.marginFor(box.maxWidth) * 2 >=
            SprintExtras.ticketWideMinWidth;
        final small = roomy && DetailsActions.fitSmall(d);
        return PhotoPage(
          place: d.facility.type.placeLook,
          title: !pending && next != null && next.firstOrNull?.id == b.id
              ? l10n.photoNextBooking
              : l10n.photoTicket,
          subtitle: pending ? null : _subtitle(l10n, d, now),
          panel: widget.panel,
          onBack: widget.panel ? null : _back,
          action: small && canCancel
              ? DetailsActions(details: d, small: true)
              : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (pending) ...[
                StatusBanner(details: d, now: now),
                const SizedBox(height: SprintSpacing.space3),
              ],
              _ticket(l10n, d, now, overPhoto: true),
              if (!small && (canCancel || pending))
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: SprintExtras.ticketWidth,
                    ),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsetsDirectional.only(
                        top: SprintSpacing.space4,
                      ),
                      child: DetailsActions(details: d),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
    if (!widget.panel) return page;
    return Padding(
      padding: EdgeInsetsDirectional.only(
        top: MediaQuery.paddingOf(context).top + SprintSpacing.space6,
        end: SprintSpacing.space6,
        bottom: bottomClearance(context),
      ),
      child: page,
    );
  }

  /// Until when the money comes back; after that, from when the door opens
  /// (BR-30, BR-35).
  String _subtitle(AppLocalizations l10n, BookingDetails d, DateTime now) {
    final format = SprintFormat.of(context);
    if (d.cancelPreview.canCancel) {
      final until = CairoTime.toCairo(d.cancelPreview.cancelUntil);
      final when = '${format.date(until)} ${format.time(until)}';
      return d.booking.priceAtBooking == 0
          ? l10n.ticketCancelUntil(when)
          : l10n.photoRefundUntil(when);
    }
    final opens = d.booking.start.subtract(
      Duration(minutes: d.settings.checkInOpensMinutes),
    );
    return now.isBefore(opens)
        ? l10n.photoEntryFrom(format.time(CairoTime.toCairo(opens)))
        : l10n.photoTicketReady;
  }

  Widget _notFound(BuildContext context, AppLocalizations l10n) => EmptyState(
    key: BookingDetailsView.notFoundKey,
    icon: PhosphorIconsRegular.ticket,
    title: l10n.bookingDetailsNotFoundTitle,
    body: l10n.bookingDetailsNotFoundBody,
    actionLabel: l10n.bookingDetailsBackToBookings,
    onAction: () => context.go(AppPaths.bookings),
  );

  Widget _ticket(
    AppLocalizations l10n,
    BookingDetails d,
    DateTime now, {
    bool overPhoto = false,
  }) {
    final format = SprintFormat.of(context);
    final b = d.booking;
    final free = b.priceAtBooking == 0;
    final live = b.status == BookingStatus.confirmed;
    final today = cairoDayOf(b.start) == cairoDayOf(now);
    final price = format.price(b.priceAtBooking);

    // The amount row follows the status: paid, still due, or never paid.
    final (label, value) = switch (b.status) {
      _ when free => (l10n.bookingDetailsPrice, l10n.bookingDetailsFree),
      BookingStatus.pendingPayment => (l10n.bookingDetailsRequired, price),
      BookingStatus.expired => (
        l10n.bookingDetailsAmount,
        '$price · ${l10n.bookingDetailsNotPaid}',
      ),
      _ when d.paidAmount == 0 => (
        l10n.bookingDetailsAmount,
        '$price · ${l10n.bookingDetailsNotPaid}',
      ),
      _ => (l10n.bookingDetailsPaid, format.price(d.paidAmount)),
    };

    return BookingTicket(
      state: live
          ? (today ? BookingTicketState.today : BookingTicketState.upcoming)
          : BookingTicketState.past,
      status: sprintStatusOf(b.status),
      facilityName: d.facility.name,
      unitName: d.unit.name,
      trainerName: d.trainerUser?.name,
      start: CairoTime.toCairo(b.start),
      end: CairoTime.toCairo(b.end),
      code: b.code,
      qrToken: live ? b.qrToken : null,
      paid: value,
      priceLabel: label,
      cancelUntil: live && d.cancelPreview.canCancel
          ? CairoTime.toCairo(d.cancelPreview.cancelUntil)
          : null,
      // Until then the page's title says it.
      cancelLine: !d.cancelPreview.canCancel,
      overPhoto: overPhoto,
      footer: d.hasSucceededPayment ? ReceiptLink(bookingId: b.id) : null,
    );
  }

  /// Attended, missed, cancelled or expired.
  Widget _over(
    BuildContext context,
    AppLocalizations l10n,
    BookingDetails d,
    DateTime now,
  ) {
    final b = d.booking;
    return SingleChildScrollView(
      padding: EdgeInsetsDirectional.fromSTEB(
        SprintSpacing.space4,
        SprintSpacing.space4,
        SprintSpacing.space4,
        bottomClearance(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          StatusBanner(details: d, now: now),
          const SizedBox(height: SprintSpacing.space3),
          _ticket(l10n, d, now),
          const SizedBox(height: SprintSpacing.space3),
          _TierRow(tier: b.tierAtBooking),
          if (b.status == BookingStatus.cancelled && d.refundAmount > 0) ...[
            const SizedBox(height: SprintSpacing.space2),
            _InfoRow(
              key: BookingDetailsView.refundedKey,
              label: l10n.bookingDetailsRefundedRow,
              value: SprintFormat.of(context).price(d.refundAmount),
            ),
            const SizedBox(height: SprintSpacing.space1),
            Text(
              l10n.bookingDetailsRefundWay,
              key: BookingDetailsView.refundWayKey,
              style: context.text.caption.copyWith(
                color: context.colors.inkMuted,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _TierRow extends StatelessWidget {
  const _TierRow({required this.tier});

  final PriceTier tier;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final internal = tier == PriceTier.internal;
    return Row(
      key: BookingDetailsView.tierKey,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            l10n.bookingDetailsTier,
            style: context.text.body.copyWith(color: colors.inkMuted),
          ),
        ),
        Text(
          internal
              ? l10n.bookingDetailsTierInternal
              : l10n.bookingDetailsTierExternal,
          style: context.text.bodyStrong.copyWith(color: colors.ink),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value, super.key});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: context.text.body.copyWith(color: colors.inkMuted),
          ),
        ),
        Text(value, style: context.text.bodyStrong.copyWith(color: colors.ink)),
      ],
    );
  }
}
