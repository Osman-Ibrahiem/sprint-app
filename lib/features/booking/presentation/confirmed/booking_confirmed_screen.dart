import 'package:flutter/material.dart';
import 'package:sprint/features/booking/presentation/confirmed/just_confirmed.dart';
import 'package:sprint/core/widgets/toast/sprint_toast.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:sprint/core/time/cairo_time.dart';
import 'package:sprint/app/router/routes.dart';
import 'package:sprint/app/shell/tab_reset.dart';
import 'package:sprint/core/adaptive/adaptive_app_bar.dart';
import 'package:sprint/core/adaptive/adaptive_haptics.dart';
import 'package:sprint/core/l10n/sprint_format.dart';
import 'package:sprint/core/motion/skeleton.dart';
import 'package:sprint/core/time/clock_provider.dart';
import 'package:sprint/core/tokens/context_extensions.dart';
import 'package:sprint/core/tokens/sprint_extras.dart';
import 'package:sprint/core/tokens/sprint_size.g.dart';
import 'package:sprint/core/tokens/sprint_spacing.g.dart';
import 'package:sprint/core/widgets/booking_ticket/booking_ticket.dart';
import 'package:sprint/core/widgets/photo_page/photo_page.dart';
import 'package:sprint/core/widgets/place/place_look.dart';
import 'package:sprint/core/widgets/sprint_button/sprint_button.dart';
import 'package:sprint/core/widgets/status_badge/sprint_status.dart';
import 'package:sprint/core/widgets/ticket/ticket_link_row.dart';
import 'package:sprint/features/booking/domain/booking.dart';
import 'package:sprint/features/catalogue/presentation/facility_place_look.dart';
import 'package:sprint/features/catalogue/presentation/providers/catalogue_providers.dart';
import 'package:sprint/features/booking/domain/schedule_selection.dart';
import 'package:sprint/features/booking/presentation/providers/checkout_providers.dart';
import 'package:sprint/features/booking/presentation/widgets/empty_state.dart';
import 'package:sprint/features/payments/domain/payment.dart';
import 'package:sprint/l10n/gen/app_localizations.dart';

/// The confirmation ticket of a paid or a free booking (US-12, BR-19, BR-28)
/// over the photo of its place: "تم الحجز", the ticket with its QR and code,
/// the cancellation line and a link to the receipt (paid only), and the way
/// home. It is reached with `go`, so there is no way back to payment. A booking that is
/// not confirmed (yet) is sent to its checkout.
class BookingConfirmedScreen extends ConsumerStatefulWidget {
  const BookingConfirmedScreen({required this.bookingId, super.key});

  final String bookingId;

  static const homeKey = ValueKey<String>('confirmed-home');
  static const receiptKey = ValueKey<String>('confirmed-receipt');
  static const notFoundKey = ValueKey<String>('confirmed-not-found');

  @override
  ConsumerState<BookingConfirmedScreen> createState() =>
      _BookingConfirmedScreenState();
}

class _BookingConfirmedScreenState extends ConsumerState<BookingConfirmedScreen>
    with TabReset {
  bool _redirected = false;

  /// Whether this booking just became confirmed in this session (H7).
  late bool _fresh = JustConfirmed.take(widget.bookingId);

  @override
  void didUpdateWidget(BookingConfirmedScreen old) {
    super.didUpdateWidget(old);
    if (old.bookingId != widget.bookingId) {
      _fresh = JustConfirmed.take(widget.bookingId);
    }
  }

  /// The bookings tab shows the list next, not this ticket again.
  void _goHome() => leaveTab(AppPaths.home, resetTo: AppPaths.bookings);

  void _redirect(String location) {
    if (_redirected) return;
    _redirected = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.go(location);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final id = widget.bookingId;
    final async = ref.watch(bookingCheckoutProvider(id));
    final summary = ref.watch(checkoutSummaryProvider(id));
    final settings = ref.watch(checkoutSettingsProvider(id)).value;

    final state = async.value;
    if (state == null && !async.isLoading) return _notFound(context);
    if (state == null || summary.value == null || settings == null) {
      return _loading(context);
    }
    final b = state.booking;
    if (b.status == BookingStatus.pendingPayment ||
        b.status == BookingStatus.expired) {
      _redirect(AppPaths.bookingCheckoutFor(b.facilityId, b.id));
      return _loading(context);
    }
    if (b.status != BookingStatus.confirmed &&
        b.status != BookingStatus.attended &&
        b.status != BookingStatus.noShow) {
      return _notFound(context);
    }

    // A place taken off the catalogue since then still has a ticket.
    final facility = ref.watch(facilityByIdProvider(b.facilityId));
    if (facility.isLoading) return _loading(context);
    final view = summary.value!;
    final paid = state.latestPayment?.status == PaymentStatus.succeeded
        ? state.latestPayment
        : null;
    final now = ref.read(appClockProvider).now();
    final format = SprintFormat.of(context);
    final free = b.priceAtBooking == 0;
    final cancelUntil = b.start.subtract(
      Duration(hours: settings.cancellationCutoffHours),
    );

    final ticket = BookingTicket(
      state: cairoDayOf(b.start) == cairoDayOf(now)
          ? BookingTicketState.today
          : BookingTicketState.upcoming,
      status: SprintStatus.confirmed,
      facilityName: view.facilityName,
      unitName: view.unitName,
      trainerName: view.trainerName,
      // The ticket formats Cairo wall-clock times (as the schedule does);
      // the booking stores UTC instants.
      start: CairoTime.toCairo(b.start),
      end: CairoTime.toCairo(b.end),
      code: b.code,
      qrToken: b.qrToken,
      paid: free ? l10n.bookingFree : format.price(b.priceAtBooking),
      priceLabel: free ? l10n.bookingRowPrice : null,
      cancelUntil: now.isBefore(cancelUntil) ? cancelUntil : null,
      footer: paid == null
          ? null
          : TicketLinkRow(
              key: BookingConfirmedScreen.receiptKey,
              icon: PhosphorIconsRegular.receipt,
              label: l10n.confirmedReceiptRow,
              onTap: () => context.push(AppPaths.bookingReceipt(id)),
            ),
      overPhoto: true,
      onCodeCopied: () {
        SemanticsService.sendAnnouncement(
          View.of(context),
          l10n.ticketCopied,
          Directionality.of(context),
        );
        showSprintToast(
          context,
          message: l10n.ticketCopied,
          tone: SprintToastTone.success,
        );
      },
    );
    SprintButton home({required bool small}) => SprintButton(
      key: BookingConfirmedScreen.homeKey,
      label: l10n.photoDone,
      variant: SprintButtonVariant.surface,
      size: small ? SprintButtonSize.sm : SprintButtonSize.md,
      expand: !small,
      onPressed: _goHome,
    );

    final page = LayoutBuilder(
      builder: (context, box) {
        // On a wide page the one button moves up beside the title.
        final small =
            box.maxWidth - PhotoPage.marginFor(box.maxWidth) * 2 >=
            SprintExtras.ticketWideMinWidth;
        return PhotoPage(
          place: facility.value?.type.placeLook ?? PlaceLook.hall,
          title: l10n.confirmedTitle,
          subtitle: l10n.photoTicketReady,
          announce: true,
          action: small ? home(small: true) : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ticket,
              if (!small)
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: SprintExtras.ticketWidth,
                    ),
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(
                        top: SprintSpacing.space4,
                      ),
                      child: home(small: false),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
    // Only a booking confirmed just now plays the success haptic (H7).
    return _fresh ? HapticOnce(success: true, child: page) : page;
  }

  Widget _loading(BuildContext context) => Column(
    children: [
      AdaptiveAppBar(
        title: AppLocalizations.of(context).confirmedTitle,
        leading: const SizedBox.shrink(),
      ),
      Expanded(
        child: ListView(
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsetsDirectional.all(SprintSpacing.space4),
          children: const [
            Skeleton(height: SprintExtras.dayPillHeight * 3),
            SizedBox(height: SprintSpacing.space4),
            Skeleton(height: SprintSize.controlHeight),
          ],
        ),
      ),
    ],
  );

  Widget _notFound(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        AdaptiveAppBar(title: l10n.confirmedTitle),
        Expanded(
          child: EmptyState(
            key: BookingConfirmedScreen.notFoundKey,
            icon: PhosphorIconsRegular.ticket,
            title: l10n.bookingDoneNotFoundTitle,
            body: l10n.bookingDoneNotFoundBody,
            actionLabel: l10n.backToHome,
            onAction: _goHome,
          ),
        ),
      ],
    );
  }
}
