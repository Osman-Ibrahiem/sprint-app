import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:sprint/core/tokens/sprint_colors.g.dart';
import 'package:sprint/core/tokens/sprint_extras.dart';
import 'package:sprint/core/tokens/sprint_radius.g.dart';
import 'package:sprint/core/tokens/sprint_size.g.dart';
import 'package:sprint/core/tokens/sprint_text.g.dart';

/// Builds light and dark [ThemeData] from the colour tokens (FR-009, FR-011).
///
/// `pageTransitionsTheme` is deliberately not set: page, sheet and back
/// gesture timing stay the platform's (FR-018). `primary` fills the one main
/// action; as text it is `primary-ink`.
abstract final class SprintTheme {
  static ThemeData get light => _build(SprintColors.light, Brightness.light);
  static ThemeData get dark => _build(SprintColors.dark, Brightness.dark);

  /// Increase Contrast (decision H1): the darker sets, text 7:1, controls 4.5:1.
  static ThemeData get lightHighContrast =>
      _build(SprintColors.lightHighContrast, Brightness.light);
  static ThemeData get darkHighContrast =>
      _build(SprintColors.darkHighContrast, Brightness.dark);

  static ThemeData _build(SprintColors c, Brightness brightness) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: c.primary,
      onPrimary: c.onPrimary,
      primaryContainer: c.primarySoft,
      onPrimaryContainer: c.onPrimarySoft,
      secondary: c.selected,
      onSecondary: c.onSelected,
      error: c.danger,
      onError: c.onDanger,
      errorContainer: c.dangerSoft,
      onErrorContainer: c.danger,
      surface: c.surface,
      onSurface: c.ink,
      onSurfaceVariant: c.inkMuted,
      surfaceContainerLowest: c.bg,
      surfaceContainerLow: c.surface,
      surfaceContainer: c.surface,
      surfaceContainerHigh: c.surfaceRaised,
      surfaceContainerHighest: c.surfaceSunken,
      outline: c.controlBorder,
      outlineVariant: c.line,
      shadow: Colors.transparent,
      scrim: c.scrim,
      surfaceTint: Colors.transparent,
    );

    final text = _textTheme(c.ink);
    final isDark = brightness == Brightness.dark;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      extensions: <ThemeExtension<dynamic>>[c],
      scaffoldBackgroundColor: c.bg,
      canvasColor: c.bg,
      textTheme: text,
      primaryTextTheme: text,
      fontFamily: SprintText.body.fontFamily,
      dividerColor: c.line,
      focusColor: c.focusRing,
      // Dark lifts surfaces instead of using shadows (FR-011).
      shadowColor: isDark ? Colors.transparent : null,
      cardTheme: CardThemeData(
        color: c.surface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: SprintRadius.lgBorder,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.surfaceRaised,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: SprintRadius.xlBorder,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.surfaceRaised,
        surfaceTintColor: Colors.transparent,
        modalBarrierColor: c.scrim,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: SprintRadius.xlRadius),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: c.surface,
        foregroundColor: c.ink,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        elevation: 0,
        titleTextStyle: SprintText.dialogTitle.copyWith(color: c.ink),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) =>
              s.contains(WidgetState.selected) ? c.onPrimary : c.controlBorder,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? c.primary : c.surfaceSunken,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.focused)
              ? c.focusRing
              : Colors.transparent,
        ),
        trackOutlineWidth: WidgetStateProperty.resolveWith(
          (s) =>
              s.contains(WidgetState.focused) ? SprintExtras.focusRingWidth : 0,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: c.primary,
          foregroundColor: c.onPrimary,
          minimumSize: const Size(
            SprintSize.controlHeight,
            SprintSize.controlHeight,
          ),
          textStyle: SprintText.button,
          shape: const RoundedRectangleBorder(
            borderRadius: SprintRadius.mdBorder,
          ),
        ).copyWith(side: _focusSide(c, null)),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: c.primaryInk,
          minimumSize: const Size(
            SprintSize.controlHeight,
            SprintSize.controlHeight,
          ),
          textStyle: SprintText.button,
        ).copyWith(side: _focusSide(c, null)),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: c.ink,
          side: BorderSide(color: c.controlBorder),
          minimumSize: const Size(
            SprintSize.controlHeight,
            SprintSize.controlHeight,
          ),
          textStyle: SprintText.button,
          shape: const RoundedRectangleBorder(
            borderRadius: SprintRadius.mdBorder,
          ),
        ).copyWith(side: _focusSide(c, BorderSide(color: c.controlBorder))),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: SprintRadius.smBorder,
          borderSide: BorderSide(color: c.controlBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: SprintRadius.smBorder,
          borderSide: BorderSide(color: c.controlBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: SprintRadius.smBorder,
          borderSide: BorderSide(
            color: c.focusRing,
            width: SprintExtras.focusRingWidth,
          ),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: c.surfaceRaised,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: SprintRadius.mdBorder,
          side: BorderSide(color: c.line),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: c.primary),
      iconTheme: IconThemeData(color: c.ink, size: SprintSize.iconLg),
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      cupertinoOverrideTheme: NoDefaultCupertinoThemeData(
        brightness: brightness,
        primaryColor: c.primaryInk,
        primaryContrastingColor: c.onPrimary,
        scaffoldBackgroundColor: c.bg,
        barBackgroundColor: c.surface,
        textTheme: CupertinoTextThemeData(
          primaryColor: c.primaryInk,
          textStyle: SprintText.body.copyWith(color: c.ink),
          navTitleTextStyle: SprintText.headline.copyWith(color: c.ink),
          navLargeTitleTextStyle: SprintText.titleLg.copyWith(color: c.ink),
          actionTextStyle: SprintText.button.copyWith(color: c.primaryInk),
        ),
      ),
    );
  }

  /// The `focus-ring` line (2 px, `focus-ring` colour) shown while a control
  /// has keyboard focus, in place of its resting [rest] border (FR-017).
  static WidgetStateProperty<BorderSide?> _focusSide(
    SprintColors c,
    BorderSide? rest,
  ) => WidgetStateProperty.resolveWith(
    (states) => states.contains(WidgetState.focused)
        ? BorderSide(color: c.focusRing, width: SprintExtras.focusRingWidth)
        : rest,
  );

  static TextTheme _textTheme(Color ink) {
    TextStyle s(TextStyle t) => t.copyWith(color: ink);
    return TextTheme(
      displayLarge: s(SprintText.display),
      displayMedium: s(SprintText.display),
      displaySmall: s(SprintText.titleLg),
      headlineLarge: s(SprintText.titleLg),
      headlineMedium: s(SprintText.title),
      headlineSmall: s(SprintText.headline),
      titleLarge: s(SprintText.title),
      titleMedium: s(SprintText.headline),
      titleSmall: s(SprintText.bodyStrong),
      bodyLarge: s(SprintText.body),
      bodyMedium: s(SprintText.body),
      bodySmall: s(SprintText.caption),
      labelLarge: s(SprintText.button),
      labelMedium: s(SprintText.label),
      labelSmall: s(SprintText.micro),
    );
  }
}
