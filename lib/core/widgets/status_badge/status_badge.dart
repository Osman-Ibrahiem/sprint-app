import 'package:flutter/material.dart';
import 'package:sprint/core/tokens/context_extensions.dart';
import 'package:sprint/core/widgets/status_badge/sprint_status.dart';
import 'package:sprint/core/widgets/status_badge/status_pill.dart';
import 'package:sprint/l10n/gen/app_localizations.dart';

/// A [SprintStatus] as a [StatusPill] (FR-032 – FR-034).
class StatusBadge extends StatelessWidget {
  const StatusBadge({required this.status, super.key});

  final SprintStatus status;

  static const wordKey = ValueKey<String>('status-badge-word');
  static const pillKey = ValueKey<String>('status-badge');

  @override
  Widget build(BuildContext context) => StatusPill(
    key: pillKey,
    wordKey: wordKey,
    word: status.label(AppLocalizations.of(context)),
    colors: status.colors(context.colors),
  );
}
