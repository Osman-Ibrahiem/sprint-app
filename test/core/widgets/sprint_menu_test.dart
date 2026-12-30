import 'dart:ui' show CheckedState, Tristate;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sprint/core/theme/sprint_theme.dart';
import 'package:sprint/core/tokens/sprint_colors.g.dart';
import 'package:sprint/core/tokens/sprint_extras.dart';
import 'package:sprint/core/tokens/sprint_radius.g.dart';
import 'package:sprint/core/tokens/sprint_size.g.dart';
import 'package:sprint/core/tokens/sprint_spacing.g.dart';
import 'package:sprint/core/widgets/menu/sprint_menu.dart';
import 'package:sprint/l10n/gen/app_localizations.dart';

import '../../helpers/no_truncation.dart';
import '../../helpers/pump_app.dart' show setWindow;

/// Menu README of design system v2: a check beside the chosen row, a note at
/// the end, 180 to 270 wide, a scroll after six rows, next to its trigger on
/// every window size.
void main() {
  setUpAll(loadSprintFonts);

  const languages = [
    SprintMenuOption(value: 'ar', label: 'العربية', selected: true),
    SprintMenuOption(value: 'en', label: 'English'),
  ];
  const lanes = [
    SprintMenuOption(
      value: '1',
      label: 'حارة 1',
      note: 'مكتملة',
      enabled: false,
    ),
    SprintMenuOption(value: '2', label: 'حارة 2', note: '3 أماكن'),
    SprintMenuOption(
      value: '3',
      label: 'حارة 3',
      note: '8 أماكن',
      selected: true,
    ),
  ];
  List<SprintMenuOption<String>> many({int selected = 0}) => [
    for (var i = 0; i < 10; i++)
      SprintMenuOption(
        value: '$i',
        label: 'كابتن رقم $i',
        selected: i == selected,
      ),
  ];

  String? chosen;
  final panel = find.byKey(SprintMenu.panelKey);

  Future<void> open(
    WidgetTester tester, {
    List<SprintMenuOption<String>> options = languages,
    Locale locale = const Locale('ar'),
    double textScale = 1,
    bool dark = false,
    Size size = const Size(400, 800),
    AlignmentDirectional alignment = AlignmentDirectional.center,
    SprintMenuEdge edge = SprintMenuEdge.start,
    double inset = 0,
  }) async {
    chosen = 'unset';
    // A menu left open by the step before goes with its tree.
    await tester.pumpWidget(const SizedBox());
    setWindow(tester, size: size, textScale: textScale);
    await tester.pumpWidget(
      MaterialApp(
        theme: dark ? SprintTheme.dark : SprintTheme.light,
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: Align(
            alignment: alignment,
            child: Builder(
              builder: (context) => TextButton(
                onPressed: () async => chosen = await showSprintMenu<String>(
                  anchorContext: context,
                  label: 'القايمة',
                  options: options,
                  edge: edge,
                  inset: inset,
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  for (final dark in [false, true]) {
    testWidgets('surface-raised, radius-md, shadow-popover '
        '(${dark ? 'dark' : 'light'})', (tester) async {
      final colors = dark ? SprintColors.dark : SprintColors.light;
      await open(tester, dark: dark);
      final box =
          tester.widget<DecoratedBox>(panel).decoration as BoxDecoration;
      expect(box.color, colors.surfaceRaised);
      expect(box.borderRadius, SprintRadius.mdBorder);
      expect(box.boxShadow, colors.shadowPopover);
      // No debug underline: the page has a Material above the labels.
      final rich = tester.widget<RichText>(
        find.descendant(
          of: find.text('English'),
          matching: find.byType(RichText),
        ),
      );
      expect(
        rich.text.style?.decoration ?? TextDecoration.none,
        TextDecoration.none,
      );
    });
  }

  testWidgets('a check on the chosen row only, before the name, and the names '
      'line up', (tester) async {
    for (final locale in const [Locale('ar'), Locale('en')]) {
      await open(tester, locale: locale);
      final check = tester.getCenter(find.byKey(SprintMenu.checkKey(0)));
      expect(find.byKey(SprintMenu.checkKey(1)), findsNothing);
      final first = tester.getRect(find.text('العربية'));
      final second = tester.getRect(find.text('English'));
      if (locale.languageCode == 'ar') {
        expect(check.dx, greaterThan(first.right));
        expect(first.right, second.right);
      } else {
        expect(check.dx, lessThan(first.left));
        expect(first.left, second.left);
      }
      await tester.tapAt(const Offset(2, 2));
      await tester.pumpAndSettle();
    }
  });

  testWidgets('a row returns its value; a tap outside and Escape do not', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(panel, findsNothing);
    expect(chosen, 'en');

    await open(tester);
    await tester.tapAt(const Offset(2, 2));
    await tester.pumpAndSettle();
    expect(panel, findsNothing);
    expect(chosen, isNull);

    await open(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(panel, findsNothing);
    expect(chosen, isNull);
  });

  testWidgets('the ones that cannot be chosen go last and stay closed', (
    tester,
  ) async {
    await open(tester, options: lanes);
    final full = tester.getCenter(find.text('حارة 1')).dy;
    expect(full, greaterThan(tester.getCenter(find.text('حارة 2')).dy));
    expect(full, greaterThan(tester.getCenter(find.text('حارة 3')).dy));
    expect(find.text('مكتملة'), findsOneWidget);
    await tester.tap(find.text('حارة 1'));
    await tester.pumpAndSettle();
    expect(panel, findsOneWidget);
    expect(chosen, 'unset');
  });

  testWidgets('the arrows start on the chosen row, skip the closed one and '
      'come round, and Enter picks', (tester) async {
    await open(tester, options: lanes);
    // Shown as: 2, 3 (chosen), 1 (closed).
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(
      Focus.of(tester.element(find.text('حارة 3'))).hasPrimaryFocus,
      isTrue,
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(chosen, '2');
  });

  testWidgets('a named menu of radio rows for a screen reader', (tester) async {
    final handle = tester.ensureSemantics();
    await open(tester, options: lanes);
    expect(find.bySemanticsLabel('القايمة'), findsOneWidget);
    final on = tester.getSemantics(find.bySemanticsLabel('حارة 3، 8 أماكن'));
    expect(on.role, SemanticsRole.menuItemRadio);
    expect(on.flagsCollection.isInMutuallyExclusiveGroup, isTrue);
    expect(on.flagsCollection.isChecked, CheckedState.isTrue);
    final full = tester.getSemantics(
      find.bySemanticsLabel('حارة 1، مكتملة'),
    );
    expect(full.flagsCollection.isChecked, CheckedState.isFalse);
    // The row's own part of the merged node says that it is closed.
    expect(
      full.getSemanticsData().flagsCollection.isEnabled,
      Tristate.isFalse,
    );
    handle.dispose();
  });

  testWidgets('rows are 48; width is 180 for short names and stops at 270, '
      'where a long name wraps', (tester) async {
    await open(tester);
    expect(tester.getSize(panel).width, SprintExtras.menuMinWidth);
    for (var i = 0; i < languages.length; i++) {
      expect(
        tester.getSize(find.byKey(SprintMenu.rowKey(i))).height,
        SprintSize.controlHeight,
      );
    }
    await open(
      tester,
      options: const [
        SprintMenuOption(
          value: 'a',
          label: 'كلية التربية الرياضية للبنين والبنات بجامعة طنطا',
          selected: true,
        ),
      ],
    );
    expect(tester.getSize(panel).width, SprintExtras.menuMaxWidth);
    expect(
      tester.getSize(find.byKey(SprintMenu.rowKey(0))).height,
      greaterThan(SprintSize.controlHeight),
    );
    expectNoTruncation(tester);
  });

  testWidgets('six rows and a part of the seventh, the rest by scrolling; it '
      'opens on the chosen one', (tester) async {
    await open(tester, options: many());
    expect(tester.getSize(panel).height, SprintExtras.menuMaxHeight);
    final view = tester.getRect(panel);
    Rect row(int i) => tester.getRect(find.byKey(SprintMenu.rowKey(i)));
    expect(row(5).bottom, lessThan(view.bottom));
    expect(row(6).top, lessThan(view.bottom));
    expect(row(6).bottom, greaterThan(view.bottom));

    await open(tester, options: many(selected: 9));
    final last = tester.getRect(find.byKey(SprintMenu.rowKey(9)));
    expect(last.bottom, lessThanOrEqualTo(tester.getRect(panel).bottom));
  });

  for (final scale in [1.5, 2.0, 3.0]) {
    testWidgets('text x$scale: nothing cut, inside the window', (tester) async {
      for (final options in [languages, lanes, many()]) {
        await open(tester, options: options, textScale: scale);
        expect(tester.takeException(), isNull);
        expectNoTruncation(tester);
        final view = tester.getRect(panel);
        expect(view.left, greaterThanOrEqualTo(SprintSpacing.space2));
        expect(view.right, lessThanOrEqualTo(400 - SprintSpacing.space2));
        expect(view.bottom, lessThanOrEqualTo(800 - SprintSpacing.space2));
      }
    });
  }

  for (final locale in const [Locale('ar'), Locale('en')]) {
    final rtl = locale.languageCode == 'ar';
    testWidgets('lines up with the start or the end of its trigger '
        '(${locale.languageCode})', (tester) async {
      for (final edge in SprintMenuEdge.values) {
        await open(
          tester,
          locale: locale,
          size: const Size(1100, 800),
          edge: edge,
          inset: 8,
        );
        final view = tester.getRect(panel);
        final trigger = tester.getRect(find.byType(TextButton));
        expect(view.top, trigger.bottom + SprintSpacing.space1);
        if (rtl == (edge == SprintMenuEdge.start)) {
          expect(view.right, closeTo(trigger.right - 8, 0.01));
        } else {
          expect(view.left, closeTo(trigger.left + 8, 0.01));
        }
        await tester.tapAt(const Offset(2, 2));
        await tester.pumpAndSettle();
      }
    });
  }

  testWidgets('opens above a trigger at the foot of the window', (
    tester,
  ) async {
    await open(
      tester,
      options: many(),
      alignment: AlignmentDirectional.bottomStart,
    );
    expect(
      tester.getRect(panel).bottom,
      closeTo(
        tester.getRect(find.byType(TextButton)).top - SprintSpacing.space1,
        0.01,
      ),
    );
  });
}
