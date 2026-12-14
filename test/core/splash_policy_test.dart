import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sprint/core/splash/splash_policy.dart';
import 'package:sprint/core/splash/sprint_splash.dart';
import 'package:sprint/core/theme/sprint_theme.dart';
import 'package:sprint/l10n/gen/app_localizations.dart';

/// Decision H3: the splash shows on the first launch and after sign-out, ends
/// when the data is ready (after its short minimum), and a demo switch shows
/// it every launch.
void main() {
  Future<SharedPreferences> prefs([Map<String, Object> v = const {}]) async {
    SharedPreferences.setMockInitialValues(v);
    return SharedPreferences.getInstance();
  }

  test(
    'first launch shows it, the second does not, sign-out brings it back',
    () async {
      final p = await prefs();
      expect(SplashPolicy.shouldShow(p), isTrue);
      await SplashPolicy.markSeen(p);
      expect(SplashPolicy.shouldShow(p), isFalse);
      await SplashPolicy.clearSeen(p);
      expect(SplashPolicy.shouldShow(p), isTrue);
    },
  );

  test('the demo switch shows it on every launch', () async {
    final p = await prefs();
    await SplashPolicy.markSeen(p);
    expect(SplashPolicy.shouldShow(p), isFalse);
    await SplashPolicy.setAlways(p, true);
    expect(SplashPolicy.shouldShow(p), isTrue);
    await SplashPolicy.setAlways(p, false);
    expect(SplashPolicy.shouldShow(p), isFalse);
  });

  test('without storage it shows every time and nothing throws', () async {
    expect(SplashPolicy.shouldShow(null), isTrue);
    await SplashPolicy.markSeen(null);
    await SplashPolicy.clearSeen(null);
  });

  Widget app({
    required bool enabled,
    Future<void>? ready,
    bool reduced = true,
  }) => MaterialApp(
    theme: SprintTheme.light,
    locale: const Locale('ar'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: reduced),
      child: SprintSplashGate(
        enabled: enabled,
        ready: ready,
        hold: const Duration(milliseconds: 100),
        child: child!,
      ),
    ),
    home: const Scaffold(body: Text('app')),
  );

  testWidgets('disabled: no splash at all (second launch)', (tester) async {
    await tester.pumpWidget(app(enabled: false));
    expect(find.byType(SprintSplash), findsNothing);
    expect(find.text('app'), findsOneWidget);
  });

  testWidgets('the splash waits for the data, then leaves; reduced motion '
      'too', (tester) async {
    final ready = Completer<void>();
    await tester.pumpWidget(app(enabled: true, ready: ready.future));
    await tester.pump(const Duration(seconds: 3));
    // The sequence is long done, but the data is not ready: still there.
    expect(find.byType(SprintSplash), findsOneWidget);
    ready.complete();
    await tester.pumpAndSettle();
    expect(find.byType(SprintSplash), findsNothing);
  });

  testWidgets('a data failure does not trap the splash', (tester) async {
    await tester.pumpWidget(
      app(
        enabled: true,
        ready: Future<void>.delayed(
          const Duration(milliseconds: 10),
          () => throw StateError('x'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(SprintSplash), findsNothing);
  });

  testWidgets('with the data ready it still shows its minimum, not a flash', (
    tester,
  ) async {
    await tester.pumpWidget(app(enabled: true, ready: Future<void>.value()));
    await tester.pump();
    expect(find.byType(SprintSplash), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.byType(SprintSplash), findsNothing);
  });
}
