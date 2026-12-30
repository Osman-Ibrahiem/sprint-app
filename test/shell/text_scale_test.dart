import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sprint/core/tokens/sprint_text.g.dart';
import 'package:sprint/core/widgets/app_navigation/sprint_tab_bar.dart';

import '../helpers/pump_app.dart';

void main() {
  testWidgets('no overflow at 200% text on a compact window, every destination',
      (tester) async {
    await pumpSprintApp(tester, size: const Size(320, 640), textScale: 2);
    for (final path in ['/home', '/facilities', '/bookings', '/profile']) {
      routerOf(tester).go(path);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: path);
    }
  });

  testWidgets('the app clamps the text scale at 300% (decision H2)', (
    tester,
  ) async {
    await pumpSprintApp(tester, size: const Size(400, 800), textScale: 5);
    final scaler = MediaQuery.textScalerOf(
      tester.element(find.byType(Scaffold).first),
    );
    expect(scaler.scale(10), closeTo(30, 0.001));
    expect(tester.takeException(), isNull);
  });

  testWidgets('no rendered text is below size 12, but the tab label (11)', (
    tester,
  ) async {
    await pumpSprintApp(tester, size: const Size(360, 700));
    for (final path in ['/home', '/facilities', '/bookings', '/profile']) {
      routerOf(tester).go(path);
      await tester.pumpAndSettle();
      for (final element in find.byType(Text).evaluate()) {
        final text = element.widget as Text;
        final style = DefaultTextStyle.of(element).style.merge(text.style);
        final inBar =
            element.findAncestorWidgetOfExactType<SprintTabBar>() != null;
        expect(
          style.fontSize,
          greaterThanOrEqualTo(inBar ? 11 : 12),
          reason: '"${text.data}" on $path',
        );
      }
    }
  });

  test('every type token is at least 12 and carries an explicit height', () {
    for (final s in [
      SprintText.display,
      SprintText.titleLg,
      SprintText.title,
      SprintText.pageTitle,
      SprintText.dialogTitle,
      SprintText.price,
      SprintText.headline,
      SprintText.button,
      SprintText.numberLg,
      SprintText.numberDay,
      SprintText.number,
      SprintText.body,
      SprintText.bodyStrong,
      SprintText.label,
      SprintText.caption,
      SprintText.micro,
      SprintText.code,
    ]) {
      expect(s.fontSize, greaterThanOrEqualTo(12));
      expect(s.height, isNotNull);
    }
    // The two exceptions of the constitution (V).
    expect(SprintText.tabLabel.fontSize, 11);
    expect(SprintText.dayName.fontSize, 10);
  });

  test('every type token has generic fallback fonts, so a failed font load '
      'keeps the same line height', () {
    for (final s in [
      SprintText.display,
      SprintText.title,
      SprintText.body,
      SprintText.micro,
      SprintText.code,
    ]) {
      expect(s.fontFamilyFallback, isNotEmpty);
      expect(s.height, isNotNull);
    }
    expect(SprintText.body.fontFamilyFallback, contains('sans-serif'));
    // Booking codes are Cairo too (decisions.md, 2026-11-15), so a failed load
    // falls back to the same sans-serif as the body.
    expect(SprintText.code.fontFamilyFallback, contains('sans-serif'));
  });
}
