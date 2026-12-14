import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sprint/core/l10n/sprint_icon.dart';
import 'package:sprint/core/tokens/context_extensions.dart';
import 'package:sprint/core/tokens/reduced_motion.dart';
import 'package:sprint/core/tokens/sprint_extras.dart';
import 'package:sprint/core/tokens/sprint_motion.g.dart';
import 'package:sprint/core/tokens/sprint_radius.g.dart';
import 'package:sprint/core/tokens/sprint_size.g.dart';
import 'package:sprint/core/tokens/sprint_spacing.g.dart';
import 'package:sprint/core/widgets/banner/banner.dart';
import 'package:sprint/core/widgets/toast/sticky_bottom_bar.dart';
import 'package:sprint/core/widgets/sprint_button/sprint_button.dart';

/// The tones of a toast; each has its own icon next to the words (never
/// colour alone), the same as the banner's (decision X4 of refactor 000).
enum SprintToastTone { neutral, success, danger }

/// A short message that appears for 4 seconds and goes (decision X4):
/// `surface-raised`, `shadow-popover`, `radius-md`, an icon and a statement.
/// The same look on every platform; a polite live region for screen readers.
class SprintToast extends StatelessWidget {
  const SprintToast({
    required this.message,
    this.tone = SprintToastTone.neutral,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final String message;
  final SprintToastTone tone;

  /// An optional text button ("تراجع").
  final String? actionLabel;
  final VoidCallback? onAction;

  static const toastKey = ValueKey<String>('sprint-toast');

  static SprintBannerTone _bannerTone(SprintToastTone t) => switch (t) {
    SprintToastTone.neutral => SprintBannerTone.neutral,
    SprintToastTone.success => SprintBannerTone.success,
    SprintToastTone.danger => SprintBannerTone.danger,
  };

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final iconColor = switch (tone) {
      SprintToastTone.neutral => colors.ink,
      SprintToastTone.success => colors.success,
      SprintToastTone.danger => colors.danger,
    };
    return Semantics(
      container: true,
      liveRegion: true,
      label: message,
      child: ExcludeSemantics(
        child: Material(
          type: MaterialType.transparency,
          child: Container(
            key: toastKey,
            constraints: const BoxConstraints(
              minHeight: SprintSize.controlHeight,
              maxWidth: SprintExtras.toastMaxWidth,
            ),
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: SprintSpacing.space4,
              vertical: SprintSpacing.space2,
            ),
            decoration: BoxDecoration(
              color: colors.surfaceRaised,
              borderRadius: SprintRadius.mdBorder,
              border: Border.all(color: colors.line),
              boxShadow: colors.shadowPopover,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SprintIcon(
                  SprintBanner.iconFor(_bannerTone(tone)),
                  size: SprintSize.iconMd,
                  color: iconColor,
                ),
                const SizedBox(width: SprintSpacing.space3),
                Flexible(
                  child: Text(
                    message,
                    style: context.text.body.copyWith(color: colors.ink),
                  ),
                ),
                if (actionLabel != null) ...[
                  const SizedBox(width: SprintSpacing.space2),
                  SprintButton(
                    label: actionLabel!,
                    variant: SprintButtonVariant.ghost,
                    size: SprintButtonSize.sm,
                    onPressed: onAction,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

OverlayEntry? _current;

/// Shows a [SprintToast] above the tab bar and the booking summary bar, in
/// the root overlay, and removes it after 4 seconds. A new toast replaces the
/// one showing. Returns a function that dismisses it early.
VoidCallback showSprintToast(
  BuildContext context, {
  required String message,
  SprintToastTone tone = SprintToastTone.neutral,
  String? actionLabel,
  VoidCallback? onAction,
}) {
  final overlay = Overlay.of(context, rootOverlay: true);
  _current?.remove();
  final key = GlobalKey<_ToastHostState>();
  late OverlayEntry entry;
  void dismiss() {
    final host = key.currentState;
    if (host == null) {
      if (entry.mounted) entry.remove();
      return;
    }
    host.leave().then((_) {
      if (entry.mounted) entry.remove();
      if (_current == entry) _current = null;
    });
  }

  entry = OverlayEntry(
    builder: (_) => _ToastHost(
      key: key,
      onExpire: () => dismiss(),
      child: SprintToast(
        message: message,
        tone: tone,
        actionLabel: actionLabel,
        onAction: onAction == null
            ? null
            : () {
                onAction();
                dismiss();
              },
      ),
    ),
  );
  _current = entry;
  overlay.insert(entry);
  return dismiss;
}

class _ToastHost extends StatefulWidget {
  const _ToastHost({required this.child, required this.onExpire, super.key});

  final Widget child;

  /// Called when the 4 seconds are up (the timer belongs to this state, so a
  /// disposed tree leaves none behind).
  final VoidCallback onExpire;

  @override
  State<_ToastHost> createState() => _ToastHostState();
}

class _ToastHostState extends State<_ToastHost>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this);
  bool _started = false;
  Timer? _timer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _c.duration = ReducedMotion.fade(context, SprintMotion.durationBase);
    _c.forward();
    _timer = Timer(SprintExtras.toastDuration, widget.onExpire);
  }

  Future<void> leave() async {
    _timer?.cancel();
    if (!mounted) return;
    _c.duration = ReducedMotion.fade(context, SprintMotion.durationFast);
    await _c.reverse();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    // Above the sticky bars showing now (tab bar, summary and selection
    // bars) and above the home indicator.
    final curve = CurvedAnimation(
      parent: _c,
      curve: SprintMotion.easeEnter,
      reverseCurve: SprintMotion.easeExit,
    );
    return ValueListenableBuilder<double>(
      valueListenable: StickyBars.total,
      builder: (context, bars, child) => Positioned(
        left: SprintSpacing.space4,
        right: SprintSpacing.space4,
        bottom: (bars > 0 ? bars : media.padding.bottom) + SprintSpacing.space4,
        child: child!,
      ),
      child: SafeArea(
        top: false,
        bottom: false,
        child: Align(
          alignment: Alignment.bottomCenter,
          child: FadeTransition(
            opacity: curve,
            child: SlideTransition(
              position: Tween(
                begin: const Offset(0, 0.3),
                end: Offset.zero,
              ).animate(curve),
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}
