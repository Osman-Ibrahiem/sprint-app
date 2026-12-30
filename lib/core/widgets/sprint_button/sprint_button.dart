import 'package:flutter/material.dart';
import 'package:sprint/core/adaptive/adaptive_loader.dart';
import 'package:sprint/core/adaptive/adaptive_pressable.dart';
import 'package:sprint/core/l10n/directional_icon.dart';
import 'package:sprint/core/tokens/context_extensions.dart';
import 'package:sprint/core/tokens/sprint_extras.dart';
import 'package:sprint/core/tokens/sprint_radius.g.dart';
import 'package:sprint/core/tokens/sprint_size.g.dart';
import 'package:sprint/core/tokens/sprint_spacing.g.dart';
import 'package:sprint/core/window/window_size.dart';
import 'package:sprint/l10n/gen/app_localizations.dart';

enum SprintButtonVariant {
  /// The one main action of the screen, in `primary`.
  primary,

  /// The quieter choice next to it, grey inside a card or a ticket.
  soft,

  /// A white button that stands alone on the page or over a photo, where a
  /// grey one would not show.
  surface,

  /// "إلغاء الحجز"، "رفض": red text on `danger-soft`.
  danger,

  /// No fill: "الكل"، "نسيت الباسورد؟".
  text,
}

/// `md` is 48, and 56 on a phone when the button is the main action or fills
/// the width. `sm` is 44 with a 48 hit area.
enum SprintButtonSize { md, sm }

enum SprintButtonIconPosition { start, end }

/// An optional icon and where it sits; directional icons mirror in RTL.
@immutable
class SprintButtonIcon {
  const SprintButtonIcon(
    this.icon, {
    this.position = SprintButtonIconPosition.start,
    this.mirrorInRtl = false,
  });

  final IconData icon;
  final SprintButtonIconPosition position;
  final bool mirrorInRtl;
}

/// The design system's action button (Button README, FR-013 – FR-017).
class SprintButton extends StatelessWidget {
  const SprintButton({
    required this.label,
    this.variant = SprintButtonVariant.primary,
    this.size = SprintButtonSize.md,
    this.icon,
    this.loading = false,
    this.loadingLabel,
    this.onPressed,
    this.expand = false,
    super.key,
  });

  /// A full-width action (a bottom bar, a form): fills the width it is given.
  final bool expand;

  final String label;
  final SprintButtonVariant variant;
  final SprintButtonSize size;
  final SprintButtonIcon? icon;
  final bool loading;
  final String? loadingLabel;
  final VoidCallback? onPressed;

  static const visualKey = ValueKey<String>('sprint-button-visual');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;

    final (variantBackground, variantForeground) = switch (variant) {
      SprintButtonVariant.primary => (colors.primary, colors.onPrimary),
      SprintButtonVariant.soft => (colors.primarySoft, colors.onPrimarySoft),
      SprintButtonVariant.surface => (colors.surface, colors.ink),
      SprintButtonVariant.danger => (colors.dangerSoft, colors.danger),
      SprintButtonVariant.text => (null, colors.primaryInk),
    };

    final busy = loading;
    final enabled = onPressed != null && !busy;
    // Disabled (no action, not loading): `surface-track` with `ink-disabled`
    // for every variant (Button README); the semantics still say why.
    final disabled = onPressed == null && !busy;
    final background = disabled ? colors.surfaceTrack : variantBackground;
    final foreground = disabled ? colors.inkDisabled : variantForeground;
    final spokenLabel = busy
        ? (loadingLabel ?? l10n.buttonBusy)
        : enabled
        ? label
        : '$label${l10n.buttonDisabledSuffix}';

    // Loading keeps the button's own label; the loader takes the place of
    // the icon, so the width does not change (decision X13). With no icon the
    // loader sits in the start padding instead, beside the label.
    final md = size == SprintButtonSize.md;
    final sidePadding = md ? SprintSpacing.space5 : SprintSpacing.space4;
    final loader = AdaptiveLoader(
      semanticLabel: loadingLabel ?? l10n.buttonBusy,
      size: icon == null
          ? sidePadding - SprintExtras.buttonLoaderGap * 2
          : SprintSize.iconSm,
      color: foreground,
      strokeWidth: SprintExtras.buttonLoaderStroke,
    );
    Widget iconWidget() => DirectionalIcon(
      icon!.icon,
      mirror: icon!.mirrorInRtl,
      size: SprintSize.iconMd,
      color: foreground,
    );
    final atStart =
        icon != null && icon!.position == SprintButtonIconPosition.start;
    final atEnd =
        icon != null && icon!.position == SprintButtonIconPosition.end;
    final leading = atStart ? (busy ? _slot(loader) : iconWidget()) : null;
    final trailing = atEnd ? (busy ? _slot(loader) : iconWidget()) : null;

    // The thumb-sized button of the phone: the main action, and whatever is
    // stacked with it at full width.
    final tall =
        md &&
        WindowSize.of(context).isCompact &&
        (expand || variant == SprintButtonVariant.primary);
    final height = !md
        ? SprintSize.controlHeightSm
        : tall
        ? SprintSize.controlHeightLg
        : SprintSize.controlHeight;
    const radius = SprintRadius.fullBorder;

    return AdaptivePressable(
      label: spokenLabel,
      onTap: enabled ? onPressed : null,
      restingColor: background,
      // Every variant changes on hover and press in its own colour family
      // (decision U1, refactor 000). A text button has no fill to darken, so
      // its press fades.
      pressedColor: switch (variant) {
        SprintButtonVariant.primary => colors.primaryPressed,
        SprintButtonVariant.soft ||
        SprintButtonVariant.surface => colors.primarySoftPressed,
        SprintButtonVariant.danger => colors.dangerSoftPressed,
        SprintButtonVariant.text => null,
      },
      hoverColor: switch (variant) {
        SprintButtonVariant.primary => colors.primaryHover,
        SprintButtonVariant.soft ||
        SprintButtonVariant.surface => colors.primarySoftHover,
        SprintButtonVariant.danger => colors.dangerSoftHover,
        SprintButtonVariant.text => colors.surfaceSunken,
      },
      shadow: variant == SprintButtonVariant.surface && !disabled
          ? colors.shadowCard
          : null,
      borderRadius: radius,
      expand: expand,
      builder: (context, state) => ConstrainedBox(
        key: visualKey,
        constraints: BoxConstraints(
          minHeight: height,
          // A pill with the shortest word, not a circle.
          minWidth: SprintExtras.buttonMinWidth,
        ),
        child: Padding(
          padding: EdgeInsetsDirectional.symmetric(
            horizontal: sidePadding,
            vertical: md ? SprintSpacing.space2 : SprintSpacing.space1,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (leading != null) ...[
                leading,
                const SizedBox(width: SprintSpacing.space2),
              ],
              Flexible(
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Text(
                      label,
                      style: (md ? context.text.button : context.text.label)
                          .copyWith(color: foreground),
                      textAlign: TextAlign.center,
                    ),
                    if (busy && icon == null)
                      PositionedDirectional(
                        start: SprintExtras.buttonLoaderGap - sidePadding,
                        top: 0,
                        bottom: 0,
                        child: Center(child: loader),
                      ),
                  ],
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: SprintSpacing.space2),
                trailing,
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// The loader in the icon's 20 slot, so the label does not move.
  static Widget _slot(Widget loader) => SizedBox.square(
    dimension: SprintSize.iconMd,
    child: Center(child: loader),
  );
}
