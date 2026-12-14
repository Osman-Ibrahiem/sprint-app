import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sprint/core/theme/sprint_theme.dart';
import 'package:sprint/core/tokens/sprint_colors.g.dart';
import 'package:sprint/core/tokens/sprint_extras.dart';
import 'package:sprint/core/tokens/sprint_radius.g.dart';
import 'package:sprint/core/widgets/sheet/sprint_sheet.dart';
import 'package:sprint/l10n/gen/app_localizations.dart';

import '../../helpers/pump_app.dart' show setWindow;

/// Decision X16: SprintSheet matches Figma's Sheet: surface-raised, radius-xl
/// top corners, shadow-sheet, a grabber per platform, a title with a 48 close
/// button, detents medium and large, Esc closes.
void main() {
  const height = 800.0;

  Future<void> open(
    WidgetTester tester, {
    TargetPlatform platform = TargetPlatform.iOS,
    Locale locale = const Locale('ar'),
    double scale = 1,
    bool dark = false,
  }) async {
    setWindow(tester, size: const Size(400, height), textScale: scale);
    await tester.pumpWidget(
      MaterialApp(
        theme: (dark ? SprintTheme.dark : SprintTheme.light).copyWith(
          platform: platform,
        ),
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showSprintPanel<String>(
                context: context,
                title: 'اللغة',
                builder: (context, controller) => ListView(
                  controller: controller,
                  children: [
                    for (var i = 0; i < 20; i++)
                      SizedBox(height: 48, child: Text('خيار $i')),
                  ],
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  for (final dark in [false, true]) {
    testWidgets('surface-raised, radius-xl top corners, shadow-sheet '
        '(${dark ? 'dark' : 'light'})', (tester) async {
      final colors = dark ? SprintColors.dark : SprintColors.light;
      await open(tester, dark: dark);
      final deco =
          tester.widget<Container>(find.byKey(SprintSheet.panelKey)).decoration!
              as BoxDecoration;
      expect(deco.color, colors.surfaceRaised);
      expect(
        deco.borderRadius,
        const BorderRadius.vertical(top: SprintRadius.xlRadius),
      );
      expect(deco.boxShadow, colors.shadowSheet);
    });
  }

  testWidgets('the grabber is 36 by 5 on iOS and 32 by 4 on Android', (
    tester,
  ) async {
    await open(tester, platform: TargetPlatform.iOS);
    expect(
      tester.getSize(find.byKey(SprintSheet.grabberKey)),
      const Size(
        SprintExtras.sheetGrabberAppleWidth,
        SprintExtras.sheetGrabberAppleHeight,
      ),
    );
    await tester.tap(find.byKey(SprintSheet.closeKey));
    await tester.pumpAndSettle();
    await open(tester, platform: TargetPlatform.android);
    expect(
      tester.getSize(find.byKey(SprintSheet.grabberKey)),
      const Size(
        SprintExtras.sheetGrabberAndroidWidth,
        SprintExtras.sheetGrabberAndroidHeight,
      ),
    );
  });

  testWidgets('opens at the medium detent and drags up to the large one', (
    tester,
  ) async {
    await open(tester);
    final medium = tester.getSize(find.byKey(SprintSheet.panelKey)).height;
    expect(medium, closeTo(height * SprintExtras.sheetMediumDetent, 1));
    await tester.drag(find.text('خيار 0'), const Offset(0, -400));
    await tester.pumpAndSettle();
    final large = tester.getSize(find.byKey(SprintSheet.panelKey)).height;
    expect(large, closeTo(height * SprintExtras.sheetLargeDetent, 1));
  });

  testWidgets('a 48 close button and Esc close it', (tester) async {
    await open(tester);
    expect(
      tester.getSize(find.byKey(SprintSheet.closeKey)),
      const Size.square(48),
    );
    await tester.tap(find.byKey(SprintSheet.closeKey));
    await tester.pumpAndSettle();
    expect(find.byKey(SprintSheet.panelKey), findsNothing);

    await open(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byKey(SprintSheet.panelKey), findsNothing);
  });

  testWidgets('RTL puts the close button at the end (left) and the title at '
      'the start (right)', (tester) async {
    await open(tester);
    final close = tester.getCenter(find.byKey(SprintSheet.closeKey)).dx;
    final title = tester.getCenter(find.text('اللغة')).dx;
    expect(close, lessThan(title));
    await tester.tap(find.byKey(SprintSheet.closeKey));
    await tester.pumpAndSettle();
    await open(tester, locale: const Locale('en'));
    expect(
      tester.getCenter(find.byKey(SprintSheet.closeKey)).dx,
      greaterThan(tester.getCenter(find.text('اللغة')).dx),
    );
  });

  testWidgets('300% text: no overflow, the close button stays 48', (
    tester,
  ) async {
    await open(tester, scale: 3);
    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byKey(SprintSheet.closeKey)).height,
      greaterThanOrEqualTo(48),
    );
  });
}
