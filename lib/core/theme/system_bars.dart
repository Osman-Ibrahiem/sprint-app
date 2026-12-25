import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sprint/core/adaptive/is_web.dart';
import 'package:sprint/core/tokens/context_extensions.dart';
import 'package:sprint/core/tokens/sprint_stroke.g.dart';
import 'package:sprint/l10n/gen/app_localizations.dart';

/// The look of the bars the app does not draw: the clock and battery on a
/// phone, and the browser's own bars around the page on the web.
///
/// Screens without an app bar say nothing about them, so without this they
/// keep whatever the last screen asked for (white on white in Light).
class SystemBars extends StatelessWidget {
  const SystemBars({
    required this.child,
    this.browser = runsInBrowser,
    super.key,
  });

  final Widget child;

  /// True on the web, where the bars take a colour instead of light or dark.
  final bool browser;

  static SystemUiOverlayStyle styleFor(
    Brightness background, {
    Color color = Colors.transparent,
  }) {
    final icons = background == Brightness.dark
        ? Brightness.light
        : Brightness.dark;
    return SystemUiOverlayStyle(
      statusBarColor: color,
      // iOS names the background, Android the icons.
      statusBarBrightness: background,
      statusBarIconBrightness: icons,
    );
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    if (!browser) {
      return AnnotatedRegion<SystemUiOverlayStyle>(
        value: styleFor(brightness),
        child: child,
      );
    }
    // The browser paints its bars with one colour, the page's background in
    // the current theme. The strip lies on top of the app bars, which would
    // otherwise clear that colour or make it transparent.
    final color = context.colors.bg;
    return Title(
      title: AppLocalizations.of(context).appName,
      color: color,
      child: Stack(
        fit: StackFit.expand,
        children: [
          child,
          Align(
            alignment: Alignment.topCenter,
            child: IgnorePointer(
              child: AnnotatedRegion<SystemUiOverlayStyle>(
                value: styleFor(brightness, color: color),
                child: const SizedBox(
                  width: double.infinity,
                  height: SprintStroke.hairline,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
