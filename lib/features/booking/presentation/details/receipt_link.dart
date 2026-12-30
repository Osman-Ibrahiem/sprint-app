import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:sprint/app/router/routes.dart';
import 'package:sprint/core/widgets/ticket/ticket_link_row.dart';
import 'package:sprint/l10n/gen/app_localizations.dart';

/// "عرض الإيصال": the end of a paid booking's ticket.
class ReceiptLink extends StatelessWidget {
  const ReceiptLink({required this.bookingId, super.key});

  final String bookingId;

  static const key0 = ValueKey<String>('details-receipt');

  @override
  Widget build(BuildContext context) => TicketLinkRow(
    key: key0,
    icon: PhosphorIconsRegular.receipt,
    label: AppLocalizations.of(context).bookingDetailsReceipt,
    onTap: () => context.go(AppPaths.bookingReceipt(bookingId)),
  );
}
