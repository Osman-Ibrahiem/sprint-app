import 'package:flutter/material.dart';
import 'package:sprint/core/theme/bold_text.dart';
import 'package:sprint/core/tokens/sprint_colors.g.dart';
import 'package:sprint/core/tokens/sprint_text.g.dart';

extension SprintContext on BuildContext {
  /// Colour tokens for the current theme.
  SprintColors get colors => Theme.of(this).extension<SprintColors>()!;

  /// Type tokens, already coloured with `ink`.
  SprintTextStyles get text =>
      SprintTextStyles(colors.ink, bold: SprintBoldText.of(this));
}

/// [SprintText] styles bound to a colour (default `ink`).
class SprintTextStyles {
  const SprintTextStyles(this._color, {this.bold = false});
  final Color _color;

  /// Bold Text is on: every style is one weight step heavier (H1).
  final bool bold;

  TextStyle _c(TextStyle s) => s.copyWith(
    color: _color,
    fontWeight: bold ? SprintBoldText.step(s.fontWeight!) : s.fontWeight,
  );

  TextStyle get display => _c(SprintText.display);
  TextStyle get titleLg => _c(SprintText.titleLg);
  TextStyle get title => _c(SprintText.title);
  TextStyle get pageTitle => _c(SprintText.pageTitle);
  TextStyle get dialogTitle => _c(SprintText.dialogTitle);
  TextStyle get headline => _c(SprintText.headline);
  TextStyle get button => _c(SprintText.button);
  TextStyle get numberLg => _c(SprintText.numberLg);
  TextStyle get numberDay => _c(SprintText.numberDay);
  TextStyle get price => _c(SprintText.price);
  TextStyle get number => _c(SprintText.number);
  TextStyle get body => _c(SprintText.body);
  TextStyle get bodyStrong => _c(SprintText.bodyStrong);
  TextStyle get label => _c(SprintText.label);
  TextStyle get caption => _c(SprintText.caption);
  TextStyle get micro => _c(SprintText.micro);
  TextStyle get fieldLabel => _c(SprintText.fieldLabel);
  TextStyle get field => _c(SprintText.field);
  TextStyle get fieldError => _c(SprintText.fieldError);
  TextStyle get codeDigit => _c(SprintText.codeDigit);
  TextStyle get tabLabel => _c(SprintText.tabLabel);
  TextStyle get dayName => _c(SprintText.dayName);
  TextStyle get code => _c(SprintText.code);
}
