import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sprint/core/adaptive/adaptive_haptics.dart';
import 'package:sprint/core/theme/sprint_theme.dart';
import 'package:sprint/features/booking/presentation/checkout/failed_header.dart';
import 'package:sprint/features/booking/presentation/checkout/moment_placeholder.dart';
import 'package:sprint/l10n/gen/app_localizations.dart';

/// Decision H7: success and failure haptics on the platforms that have a
/// haptic engine, none on desktop and the web, one per moment, never replacing
/// the visible state.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  List<String> record(WidgetTester tester) {
    final types = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') {
          types.add(call.arguments as String);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    return types;
  }

  Future<void> pump(
    WidgetTester tester,
    TargetPlatform platform,
    Widget Function(BuildContext) build,
  ) => tester.pumpWidget(
    MaterialApp(
      theme: SprintTheme.light.copyWith(platform: platform),
      locale: const Locale('ar'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Scaffold(body: Builder(builder: build)),
    ),
  );

  for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
    testWidgets('success is one medium tap, failure two heavy taps: '
        '$platform', (tester) async {
      final types = record(tester);
      await pump(
        tester,
        platform,
        (context) => Row(
          children: [
            TextButton(
              onPressed: () => AdaptiveHaptics.success(context),
              child: const Text('ok'),
            ),
            TextButton(
              onPressed: () => AdaptiveHaptics.failure(context),
              child: const Text('no'),
            ),
          ],
        ),
      );
      await tester.tap(find.text('ok'));
      await tester.pump();
      expect(types, ['HapticFeedbackType.mediumImpact']);
      types.clear();
      await tester.tap(find.text('no'));
      await tester.pump(AdaptiveHaptics.failureGap * 2);
      expect(types, [
        'HapticFeedbackType.heavyImpact',
        'HapticFeedbackType.heavyImpact',
      ]);
    });
  }

  testWidgets('desktop plays nothing', (tester) async {
    final types = record(tester);
    await pump(
      tester,
      TargetPlatform.windows,
      (context) => TextButton(
        onPressed: () {
          AdaptiveHaptics.success(context);
          AdaptiveHaptics.failure(context);
        },
        child: const Text('x'),
      ),
    );
    await tester.tap(find.text('x'));
    await tester.pump(AdaptiveHaptics.failureGap * 2);
    expect(types, isEmpty);
  });

  testWidgets('a payment failure moment plays the failure haptic once, with '
      'its visible state', (tester) async {
    final types = record(tester);
    await pump(tester, TargetPlatform.iOS, (_) => const FailedHeader());
    await tester.pump();
    await tester.pump(AdaptiveHaptics.failureGap * 2);
    expect(find.byKey(MomentPlaceholder.titleKey), findsOneWidget);
    expect(types, [
      'HapticFeedbackType.heavyImpact',
      'HapticFeedbackType.heavyImpact',
    ]);
  });

  testWidgets('a confirmed booking plays the success haptic once', (
    tester,
  ) async {
    final types = record(tester);
    await pump(
      tester,
      TargetPlatform.android,
      (_) => const MomentPlaceholder(
        kind: MomentKind.success,
        title: 'حجزك اتأكد',
        announce: true,
        haptic: true,
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(find.text('حجزك اتأكد'), findsOneWidget);
    expect(types, ['HapticFeedbackType.mediumImpact']);
  });

  testWidgets('a moment that is not fresh plays nothing', (tester) async {
    final types = record(tester);
    await pump(
      tester,
      TargetPlatform.iOS,
      (_) => const MomentPlaceholder(
        kind: MomentKind.success,
        title: 'حجزك اتأكد',
      ),
    );
    await tester.pump();
    expect(types, isEmpty);
  });
}
