import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:sprint/core/adaptive/adaptive_pressable.dart';
import 'package:sprint/core/l10n/directional_icon.dart';
import 'package:sprint/core/tokens/context_extensions.dart';
import 'package:sprint/core/tokens/sprint_radius.g.dart';
import 'package:sprint/core/tokens/sprint_size.g.dart';
import 'package:sprint/core/tokens/sprint_spacing.g.dart';
import 'package:sprint/core/widgets/app_navigation/app_navigation.dart';
import 'package:sprint/core/widgets/app_navigation/nav_destination.dart';
import 'package:sprint/core/widgets/place/place_look.dart';
import 'package:sprint/core/widgets/place/place_photo.dart';
import 'package:sprint/core/window/window_size.dart';

/// A page about one place (PhotoHeader README): its photo fills it, the title
/// stands on the photo, and the ticket in [child] is at the foot.
///
/// - Phone and tablet: the title is at the top, with the back button before
///   it. A page taller than the window scrolls, the title with it.
/// - Wide web: no back button, and the title stands right over the ticket.
/// - As a [panel] beside a list the photo has the card's corners, and the
///   title is at its top.
class PhotoPage extends StatelessWidget {
  const PhotoPage({
    required this.place,
    required this.title,
    required this.child,
    this.subtitle,
    this.onBack,
    this.action,
    this.panel = false,
    this.announce = false,
    super.key,
  });

  final PlaceLook place;
  final String title;
  final String? subtitle;

  /// Null where there is nothing to go back to (a finished step).
  final VoidCallback? onBack;

  /// One small button at the end of the title's row, on wide pages.
  final Widget? action;
  final Widget child;
  final bool panel;

  /// The title is news (the booking is done): a screen reader says it.
  final bool announce;

  static const titleKey = ValueKey<String>('photo-page-title');
  static const subtitleKey = ValueKey<String>('photo-page-subtitle');
  static const backKey = ValueKey<String>('photo-page-back');

  /// The room between the ticket and the sides of a page [width] wide.
  static double marginFor(double width) =>
      WindowSize.fromWidth(width).isCompact
      ? SprintSpacing.space4
      : SprintSpacing.space8;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final topBar = AppNavigation.formOf(context) == NavigationForm.topBar;
    final overTicket = topBar && !panel;
    final ink = place.onPhoto(colors);
    final safe = panel ? EdgeInsets.zero : MediaQuery.paddingOf(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      // The clock and the battery take the title's colour.
      value: ink == colors.onPhotoDark
          ? SystemUiOverlayStyle.dark
          : SystemUiOverlayStyle.light,
      child: ClipRRect(
        borderRadius: panel ? SprintRadius.xlBorder : BorderRadius.zero,
        child: Stack(
          fit: StackFit.expand,
          children: [
            PlaceBackdrop(place: place),
            LayoutBuilder(
              builder: (context, box) {
                // Over the ticket everything lines up with the top bar.
                final margin = overTicket
                    ? SprintSpacing.space4
                    : marginFor(box.maxWidth);
                final header = _Header(
                  title: title,
                  subtitle: subtitle,
                  ink: ink,
                  onBack: topBar ? null : onBack,
                  action: action,
                  announce: announce,
                );
                final foot = Padding(
                  padding: EdgeInsetsDirectional.only(
                    start: margin,
                    end: margin,
                    bottom: safe.bottom + SprintSpacing.space6,
                  ),
                  child: child,
                );
                final shade = place.titleShade(colors);
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: box.maxHeight),
                    child: overTicket
                        ? Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              CustomPaint(
                                painter: _Shade(shade, fadesAtTop: true),
                                child: Center(
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      maxWidth: SprintSize.contentMax,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        Padding(
                                          padding: EdgeInsetsDirectional.only(
                                            start: margin,
                                            end: margin,
                                            top: _Shade.fade,
                                            bottom: SprintSpacing.space4,
                                          ),
                                          child: header,
                                        ),
                                        foot,
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          )
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              CustomPaint(
                                painter: _Shade(shade, fadesAtTop: false),
                                child: Padding(
                                  padding: EdgeInsetsDirectional.only(
                                    start: margin,
                                    end: margin,
                                    top: math.max(
                                      panel
                                          ? SprintSpacing.space6
                                          : SprintSpacing.space4,
                                      safe.top + SprintSpacing.space2,
                                    ),
                                    bottom: _Shade.fade,
                                  ),
                                  child: header,
                                ),
                              ),
                              foot,
                            ],
                          ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.title,
    required this.subtitle,
    required this.ink,
    required this.onBack,
    required this.action,
    required this.announce,
  });

  final String title;
  final String? subtitle;
  final Color ink;
  final VoidCallback? onBack;
  final Widget? action;
  final bool announce;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    final compact = WindowSize.of(context).isCompact;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: SprintSpacing.space3,
      children: [
        if (onBack != null) _Back(onBack!),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: SprintSpacing.space1,
            children: [
              Semantics(
                header: true,
                liveRegion: announce,
                container: true,
                child: Text(
                  title,
                  key: PhotoPage.titleKey,
                  style: (compact ? text.title : text.titleLg).copyWith(
                    color: ink,
                  ),
                ),
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  key: PhotoPage.subtitleKey,
                  style: text.fieldLabel.copyWith(color: ink),
                ),
            ],
          ),
        ),
        ?action,
      ],
    );
  }
}

/// White in both themes, like everything that stands on a photo.
class _Back extends StatelessWidget {
  const _Back(this.onTap);

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AdaptivePressable(
      key: PhotoPage.backKey,
      label: MaterialLocalizations.of(context).backButtonTooltip,
      onTap: onTap,
      restingColor: colors.onPhotoLight,
      hoverColor: colors.photoMist,
      pressedColor: colors.photoMist,
      borderRadius: SprintRadius.fullBorder,
      builder: (context, _) => SizedBox.square(
        dimension: SprintSize.controlHeight,
        child: Center(
          child: DirectionalIcon(
            PhosphorIconsBold.caretLeft,
            size: SprintSize.iconMd,
            color: colors.onPhotoDark,
          ),
        ),
      ),
    );
  }
}

/// The least shade that keeps the title readable. It fades out over [fade]
/// towards the open photo, so it never ends in a line.
class _Shade extends CustomPainter {
  const _Shade(this.color, {required this.fadesAtTop});

  final Color color;
  final bool fadesAtTop;

  static const double fade = SprintSpacing.space8;

  @override
  void paint(Canvas canvas, Size size) {
    final clear = color.withValues(alpha: 0);
    final share = size.height <= 0 ? 1.0 : (fade / size.height).clamp(0.0, 1.0);
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: fadesAtTop ? Alignment.topCenter : Alignment.bottomCenter,
          end: fadesAtTop ? Alignment.bottomCenter : Alignment.topCenter,
          colors: [clear, color, color],
          stops: [0, share, 1],
        ).createShader(Offset.zero & size),
    );
  }

  @override
  bool shouldRepaint(_Shade old) =>
      old.color != color || old.fadesAtTop != fadesAtTop;
}
