import 'package:flutter/material.dart';
import 'package:sprint/core/tokens/sprint_stroke.g.dart';
import 'package:flutter/services.dart';
import 'package:sprint/core/adaptive/adaptive_pressable.dart';
import 'package:sprint/core/l10n/ltr_isolate.dart';
import 'package:sprint/core/l10n/sprint_format.dart';
import 'package:sprint/core/motion/skeleton.dart';
import 'package:sprint/core/tokens/context_extensions.dart';
import 'package:sprint/core/tokens/reduced_motion.dart';
import 'package:sprint/core/tokens/sprint_extras.dart';
import 'package:sprint/core/tokens/sprint_motion.g.dart';
import 'package:sprint/core/tokens/sprint_radius.g.dart';
import 'package:sprint/core/tokens/sprint_spacing.g.dart';
import 'package:sprint/core/widgets/booking_ticket/qr_painter.dart';
import 'package:sprint/core/widgets/status_badge/sprint_status.dart';
import 'package:sprint/core/widgets/status_badge/status_badge.dart';
import 'package:sprint/core/widgets/ticket/ticket.dart';
import 'package:sprint/l10n/gen/app_localizations.dart';

enum BookingTicketState { upcoming, today, past }

/// A booking as a cut ticket (BookingTicket README, FR-041 – FR-047, FR-064).
///
/// - Coming: the QR and the code, and the place, day and time on the other
///   side of the cut. From `ticketWideMinWidth` on it turns on its side.
/// - Waiting for payment: one whole sheet with its status, no QR yet.
/// - Over (attended, missed, cancelled, expired): the stub is torn off, and
///   the status says why.
///
/// Plain values only; the caller applies the cancellation cut-off setting and
/// passes [cancelUntil].
class BookingTicket extends StatefulWidget {
  const BookingTicket({
    required this.state,
    required this.status,
    required this.facilityName,
    required this.unitName,
    required this.start,
    required this.end,
    required this.code,
    required this.paid,
    this.trainerName,
    this.qrToken,
    this.cancelUntil,
    this.onCodeCopied,
    this.priceLabel,
    this.footer,
    this.cancelLine = true,
    this.overPhoto = false,
    super.key,
  }) : isLoading = false;

  const BookingTicket.loading({super.key})
    : state = BookingTicketState.upcoming,
      status = SprintStatus.confirmed,
      facilityName = '',
      unitName = '',
      trainerName = null,
      start = null,
      end = null,
      qrToken = null,
      code = '',
      paid = '',
      cancelUntil = null,
      onCodeCopied = null,
      priceLabel = null,
      footer = null,
      cancelLine = true,
      overPhoto = false,
      isLoading = true;

  final BookingTicketState state;
  final SprintStatus status;
  final String facilityName;
  final String unitName;
  final String? trainerName;
  final DateTime? start;
  final DateTime? end;
  final String? qrToken;
  final String code;

  /// Display string from `SprintFormat.price`.
  final String paid;

  /// Cairo-local; null means "الإلغاء مش متاح".
  final DateTime? cancelUntil;
  final VoidCallback? onCodeCopied;

  /// Replaces "المدفوع" for a booking that cost nothing ("السعر" with
  /// "مجاني" as [paid]).
  final String? priceLabel;

  /// Ends the ticket under a line: the receipt's `TicketLinkRow`.
  final Widget? footer;

  /// Says until when it can be cancelled. False where the page's title does.
  final bool cancelLine;

  /// On a `PhotoPage`: the deep shadow.
  final bool overPhoto;
  final bool isLoading;

  static const qrKey = ValueKey<String>('ticket-qr');
  static const qrUnavailableKey = ValueKey<String>('ticket-qr-unavailable');
  static const codeKey = ValueKey<String>('ticket-code');
  static const copiedKey = ValueKey<String>('ticket-copied');
  static const loadingKey = ValueKey<String>('ticket-loading');
  static const cardKey = ValueKey<String>('ticket-card');

  @override
  State<BookingTicket> createState() => _BookingTicketState();
}

class _BookingTicketState extends State<BookingTicket> {
  bool _copied = false;

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.code));
    widget.onCodeCopied?.call();
    if (!mounted) return;
    setState(() => _copied = true);
    await Future<void>.delayed(SprintMotion.durationSlow * 4);
    if (mounted) setState(() => _copied = false);
  }

  /// Nothing opens the door with it any more.
  bool get _over => switch (widget.status) {
    SprintStatus.pendingPayment => false,
    SprintStatus.confirmed => widget.state == BookingTicketState.past,
    _ => true,
  };

  bool get _showQr => !_over && widget.status != SprintStatus.pendingPayment;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final wide =
          _showQr && box.maxWidth >= SprintExtras.ticketWideMinWidth;
      return Align(
        alignment: AlignmentDirectional.topCenter,
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: wide ? double.infinity : SprintExtras.ticketWidth,
          ),
          child: widget.isLoading ? _loading() : _ticket(context, wide: wide),
        ),
      );
    },
  );

  Widget _loading() => const ExcludeSemantics(
    child: Ticket(
      key: BookingTicket.loadingKey,
      body: Padding(
        padding: EdgeInsetsDirectional.all(SprintSpacing.space5),
        child: Center(
          child: Skeleton(
            width: SprintExtras.ticketQr,
            height: SprintExtras.ticketQr,
            borderRadius: SprintRadius.smBorder,
          ),
        ),
      ),
      stub: Padding(
        padding: EdgeInsetsDirectional.all(SprintSpacing.space5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Skeleton(
              height: SprintSpacing.space6,
              borderRadius: SprintRadius.smBorder,
            ),
            SizedBox(height: SprintSpacing.space3),
            Skeleton(
              height: SprintSpacing.space8,
              borderRadius: SprintRadius.smBorder,
            ),
          ],
        ),
      ),
    ),
  );

  Widget _ticket(BuildContext context, {required bool wide}) {
    final l10n = AppLocalizations.of(context);
    final format = SprintFormat.of(context);
    final info = _info(context, l10n, format, wide: wide);
    final entry = _showQr ? _entry(context, l10n, wide: wide) : null;

    return Semantics(
      container: true,
      label: l10n.ticketSpoken(
        widget.facilityName,
        format.dateTimeLine(widget.start!, widget.end!),
        widget.status.label(l10n),
        widget.code.split('').join(' '),
      ),
      child: _Reveal(
        reduced: ReducedMotion.of(context),
        // The QR leads on a phone; on its side the ticket reads first and the
        // QR is on the stub.
        child: Ticket(
          key: BookingTicket.cardKey,
          axis: wide ? Axis.horizontal : Axis.vertical,
          tornEdge: _over ? TicketEdge.foot : null,
          overPhoto: widget.overPhoto,
          body: entry == null || wide ? info : entry,
          stub: entry == null
              ? null
              : wide
              ? entry
              : info,
        ),
      ),
    );
  }

  /// The place, and the booking's facts in a small grid.
  Widget _info(
    BuildContext context,
    AppLocalizations l10n,
    SprintFormat format, {
    required bool wide,
  }) {
    final colors = context.colors;
    final footer = widget.footer;
    final today = widget.state == BookingTicketState.today;
    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: SprintSpacing.space6,
        end: SprintSpacing.space6,
        top: SprintSpacing.space5,
        // The torn edge needs room above its holes.
        bottom: _over
            ? SprintSpacing.space6
            : footer == null
            ? SprintSpacing.space5
            : SprintSpacing.space1,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The badge drops under a long or large name instead of squeezing
          // it. With a QR the ticket itself says that it is confirmed.
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: SprintSpacing.space2,
            runSpacing: SprintSpacing.space1,
            children: [
              Text(widget.facilityName, style: context.text.headline),
              if (!_showQr) StatusBadge(status: widget.status),
            ],
          ),
          Text(
            widget.unitName,
            style: context.text.caption.copyWith(color: colors.inkMuted),
          ),
          const SizedBox(height: SprintSpacing.space2),
          _Facts(
            muted: _over,
            columns: wide ? 3 : 2,
            facts: [
              (
                l10n.bookingRowDate,
                format.dayAndMonth(widget.start!, today: today),
              ),
              (l10n.ticketTime, format.timeRange(widget.start!, widget.end!)),
              if (widget.trainerName != null)
                (l10n.bookingRowTrainer, widget.trainerName!),
              (widget.priceLabel ?? l10n.ticketPaid, widget.paid),
            ],
            // With a QR the code is under it.
            code: _showQr ? null : (l10n.ticketCodeLabel, widget.code),
          ),
          if (_showQr && widget.cancelLine) ...[
            const SizedBox(height: SprintSpacing.space3),
            _cancelLine(context, l10n, format),
          ],
          if (footer != null) ...[
            const SizedBox(height: SprintSpacing.space3),
            ColoredBox(
              color: colors.line,
              child: const SizedBox(height: SprintStroke.hairline),
            ),
            footer,
          ],
        ],
      ),
    );
  }

  Widget _cancelLine(
    BuildContext context,
    AppLocalizations l10n,
    SprintFormat format,
  ) {
    final until = widget.cancelUntil;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.surfaceSunken,
        borderRadius: SprintRadius.smBorder,
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: SprintSpacing.space4,
          vertical: SprintSpacing.space2,
        ),
        child: Text(
          until == null
              ? l10n.ticketCancelUnavailable
              : l10n.ticketCancelUntil(
                  '${format.date(until)} ${format.time(until)}',
                ),
          style: context.text.caption,
        ),
      ),
    );
  }

  /// What opens the door: the QR and the code under it.
  Widget _entry(
    BuildContext context,
    AppLocalizations l10n, {
    required bool wide,
  }) => Padding(
    padding: const EdgeInsetsDirectional.symmetric(
      vertical: SprintSpacing.space3,
      horizontal: SprintSpacing.space4,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _qr(context, l10n, wide ? SprintExtras.ticketQrWide : SprintExtras.ticketQr),
        _code(context, l10n),
      ],
    ),
  );

  Widget _qr(BuildContext context, AppLocalizations l10n, double modules) {
    final colors = context.colors;
    final token = widget.qrToken ?? '';
    final side = modules + SprintExtras.qrQuietMargin * 2;
    if (token.isEmpty || !SprintQrPainter.canEncode(token)) {
      return SizedBox(
        key: BookingTicket.qrUnavailableKey,
        height: side,
        child: Center(
          child: Text(
            l10n.ticketQrUnavailable,
            style: context.text.body.copyWith(color: colors.inkMuted),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    return Semantics(
      image: true,
      label: l10n.ticketQrLabel,
      child: ClipRRect(
        borderRadius: SprintRadius.smBorder,
        child: SizedBox.square(
          key: BookingTicket.qrKey,
          dimension: side,
          child: CustomPaint(
            painter: SprintQrPainter(
              token: token,
              ink: colors.qrInk,
              ground: colors.qrGround,
              margin: SprintExtras.qrQuietMargin,
            ),
          ),
        ),
      ),
    );
  }

  /// The code, copied on a tap; "اتنسخ" takes its place for a moment.
  Widget _code(BuildContext context, AppLocalizations l10n) {
    final colors = context.colors;
    return AdaptivePressable(
      label: _copied
          ? l10n.ticketCopied
          : '${l10n.ticketCodeLabel} ${widget.code.split('').join(' ')}',
      liveRegion: true,
      onTap: _copy,
      borderRadius: SprintRadius.smBorder,
      hoverColor: colors.surfaceSunken,
      pressedColor: colors.primarySoftPressed,
      builder: (context, _) => Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: SprintSpacing.space3,
        ),
        child: _copied
            ? Text(
                l10n.ticketCopied,
                key: BookingTicket.copiedKey,
                style: context.text.code.copyWith(color: colors.success),
              )
            : LtrIsolate(
                child: Text(
                  widget.code,
                  key: BookingTicket.codeKey,
                  style: context.text.code,
                ),
              ),
      ),
    );
  }
}

/// Labels over values in [columns], and one in a row when large text would
/// break a time or a price.
class _Facts extends StatelessWidget {
  const _Facts({
    required this.facts,
    required this.columns,
    required this.muted,
    this.code,
  });

  final List<(String, String)> facts;

  /// The booking's code, last and left to right.
  final (String, String)? code;
  final int columns;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final large =
        MediaQuery.textScalerOf(context).scale(1) >
        SprintExtras.navLabelMaxTextScale;
    final valueStyle = context.text.bodyStrong.copyWith(
      color: muted ? colors.inkMuted : null,
    );

    Widget fact(String label, Widget value) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: context.text.micro.copyWith(color: colors.inkMuted),
        ),
        value,
      ],
    );

    final cells = [
      for (final (label, value) in facts)
        fact(label, Text(value, style: valueStyle)),
      if (code case (final label, final value))
        fact(
          label,
          LtrIsolate(
            child: Text(value, key: BookingTicket.codeKey, style: valueStyle),
          ),
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: SprintSpacing.space2,
      children: [
        if (large)
          ...cells
        else
          for (var row = 0; row < cells.length; row += columns)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: SprintSpacing.space3,
              children: [
                for (var i = row; i < row + columns; i++)
                  Expanded(
                    // The day, first in its row, is longer than the time.
                    flex: i == row ? 5 : 4,
                    child: i < cells.length ? cells[i] : const SizedBox.shrink(),
                  ),
              ],
            ),
      ],
    );
  }
}

/// Fades and rises once at `duration-slow` (fade only under reduced motion).
class _Reveal extends StatelessWidget {
  const _Reveal({required this.reduced, required this.child});

  final bool reduced;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    const from = 0.0;
    const to = 1.0;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: from, end: to),
      duration: ReducedMotion.fade(context, SprintMotion.durationSlow),
      curve: SprintMotion.easeEnter,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: reduced
            ? child
            : Transform.translate(
                offset: Offset(0, (1 - t) * SprintSpacing.space4),
                child: child,
              ),
      ),
      child: child,
    );
  }
}
