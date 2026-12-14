import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sprint/core/theme/sprint_theme.dart';
import 'package:sprint/core/tokens/sprint_colors.g.dart';
import 'package:sprint/core/tokens/sprint_extras.dart';
import 'package:sprint/core/tokens/sprint_motion.g.dart';
import 'package:sprint/core/widgets/toast/sprint_toast.dart';
import 'package:sprint/core/widgets/toast/sticky_bottom_bar.dart';
import 'package:sprint/l10n/gen/app_localizations.dart';

import '../../helpers/pump_app.dart' show setWindow;

/// Decision X4: the toast has a tone icon and a statement, enters with
/// duration-base, leaves with duration-fast, stays 4 seconds, sits above the
/// bars on compact and is a polite live region.
void main() {
  Future<BuildContext> open(
    WidgetTester tester, {
    Locale locale = const Locale('ar'),
    Size size = const Size(400, 800),
    bool reduceMotion = false,
    bool dark = false,
  }) async {
    setWindow(tester, size: size, reduceMotion: reduceMotion);
    late BuildContext ctx;
    await tester.pumpWidget(
      MaterialApp(
        theme: dark ? SprintTheme.dark : SprintTheme.light,
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: Builder(
            builder: (c) {
              ctx = c;
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    return ctx;
  }

  testWidgets('shows the statement and the tone icon, then goes after 4 s', (
    tester,
  ) async {
    final ctx = await open(tester);
    showSprintToast(ctx, message: 'اتنسخ الكود', tone: SprintToastTone.success);
    await tester.pump();
    await tester.pump(SprintMotion.durationBase);
    expect(find.text('اتنسخ الكود'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle_outline), findsNothing);
    expect(find.byType(Icon), findsWidgets);
    await tester.pump(SprintExtras.toastDuration - SprintMotion.durationBase);
    await tester.pump(SprintMotion.durationFast);
    await tester.pumpAndSettle();
    expect(find.text('اتنسخ الكود'), findsNothing);
  });

  testWidgets('the surface follows the tokens in Light and Dark', (
    tester,
  ) async {
    for (final dark in [false, true]) {
      final colors = dark ? SprintColors.dark : SprintColors.light;
      final ctx = await open(tester, dark: dark);
      showSprintToast(ctx, message: 'تم');
      await tester.pumpAndSettle(const Duration(milliseconds: 100));
      final box = tester.widget<Container>(find.byKey(SprintToast.toastKey));
      final deco = box.decoration! as BoxDecoration;
      expect(deco.color, colors.surfaceRaised);
      expect(deco.boxShadow, colors.shadowPopover);
      await tester.pumpAndSettle(SprintExtras.toastDuration);
    }
  });

  testWidgets('it sits above a sticky bottom bar of any height', (
    tester,
  ) async {
    for (final barHeight in [64.0, 120.0]) {
      setWindow(tester, size: const Size(400, 800), reduceMotion: true);
      late BuildContext ctx;
      await tester.pumpWidget(
        MaterialApp(
          theme: SprintTheme.light,
          locale: const Locale('ar'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Scaffold(
            body: Column(
              children: [
                Expanded(
                  child: Builder(
                    builder: (c) {
                      ctx = c;
                      return const SizedBox();
                    },
                  ),
                ),
                StickyBottomBar(child: SizedBox(height: barHeight)),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      showSprintToast(ctx, message: 'تم');
      await tester.pumpAndSettle(const Duration(milliseconds: 100));
      final rect = tester.getRect(find.byKey(SprintToast.toastKey));
      expect(rect.bottom, lessThanOrEqualTo(800 - barHeight));
      await tester.pumpAndSettle(SprintExtras.toastDuration);
    }
  });

  testWidgets('a polite live region, RTL, and reduced motion still shows it', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final ctx = await open(tester, reduceMotion: true);
    showSprintToast(ctx, message: 'اتنسخ الكود');
    await tester.pump();
    await tester.pump(SprintMotion.durationFast);
    expect(find.bySemanticsLabel('اتنسخ الكود'), findsOneWidget);
    expect(
      tester
          .getSemantics(find.bySemanticsLabel('اتنسخ الكود'))
          .flagsCollection
          .isLiveRegion,
      isTrue,
    );
    await tester.pumpAndSettle(SprintExtras.toastDuration);
    handle.dispose();
  });

  testWidgets('an action button runs and dismisses', (tester) async {
    final ctx = await open(tester);
    var undone = 0;
    showSprintToast(
      ctx,
      message: 'اتلغى',
      actionLabel: 'تراجع',
      onAction: () => undone++,
    );
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    await tester.tap(find.text('تراجع'));
    await tester.pumpAndSettle();
    expect(undone, 1);
    expect(find.text('اتلغى'), findsNothing);
  });
}
