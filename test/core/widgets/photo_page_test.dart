import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sprint/core/theme/sprint_theme.dart';
import 'package:sprint/core/tokens/sprint_colors.g.dart';
import 'package:sprint/core/tokens/sprint_radius.g.dart';
import 'package:sprint/core/widgets/photo_page/photo_page.dart';
import 'package:sprint/core/widgets/place/place_look.dart';
import 'package:sprint/l10n/gen/app_localizations.dart';

import '../../helpers/pump_app.dart' show setWindow;

/// PhotoHeader README of design system v2.
void main() {
  const foot = ValueKey('foot');
  const shot = ValueKey('shot');

  Future<void> pumpPage(
    WidgetTester tester, {
    PlaceLook place = PlaceLook.pool,
    String title = 'حجزك الجاي',
    String subtitle = 'الدخول متاح من 4:45 م',
    Size size = const Size(400, 800),
    Locale locale = const Locale('ar'),
    double textScale = 1,
    double footHeight = 300,
    bool panel = false,
    VoidCallback? onBack,
    TargetPlatform platform = TargetPlatform.android,
  }) async {
    setWindow(tester, size: size, textScale: textScale);
    await tester.pumpWidget(
      MaterialApp(
        theme: SprintTheme.light.copyWith(platform: platform),
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: RepaintBoundary(
            key: shot,
            child: PhotoPage(
              place: place,
              title: title,
              subtitle: subtitle,
              panel: panel,
              onBack: onBack,
              child: SizedBox(key: foot, height: footHeight),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the title is at the top after the back button, the ticket at '
      'the foot', (tester) async {
    var back = 0;
    for (final locale in const [Locale('ar'), Locale('en')]) {
      await pumpPage(tester, locale: locale, onBack: () => back++);
      final button = tester.getRect(find.byKey(PhotoPage.backKey));
      final title = tester.getRect(find.byKey(PhotoPage.titleKey));
      expect(button.size, const Size.square(48));
      expect(button.top, 16);
      if (locale.languageCode == 'ar') {
        expect(button.right, 400 - 16);
        expect(title.right, lessThan(button.left));
      } else {
        expect(button.left, 16);
        expect(title.left, greaterThan(button.right));
      }
      expect(tester.getRect(find.byKey(foot)).bottom, 800 - 24);
      await tester.tap(find.byKey(PhotoPage.backKey));
    }
    expect(back, 2);
  });

  testWidgets('a page taller than the window scrolls, the title never under '
      'the ticket', (tester) async {
    await pumpPage(
      tester,
      footHeight: 900,
      textScale: 3,
      onBack: () {},
    );
    expect(tester.takeException(), isNull);
    expect(
      tester.getRect(find.byKey(foot)).top,
      greaterThanOrEqualTo(
        tester.getRect(find.byKey(PhotoPage.subtitleKey)).bottom,
      ),
    );
    await tester.drag(
      find.byKey(PhotoPage.titleKey),
      const Offset(0, -2000),
    );
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byKey(foot)).bottom, 800 - 24);
  });

  testWidgets('wide web: no back button, the title right over the ticket', (
    tester,
  ) async {
    // The top bar goes with the platform: the web, and desktop apps.
    await pumpPage(
      tester,
      size: const Size(1280, 800),
      platform: TargetPlatform.macOS,
      onBack: () {},
    );
    expect(find.byKey(PhotoPage.backKey), findsNothing);
    final line = tester.getRect(find.byKey(PhotoPage.subtitleKey));
    final ticket = tester.getRect(find.byKey(foot));
    expect(ticket.top - line.bottom, 16);
    expect(ticket.bottom, 800 - 24);
  });

  testWidgets('a panel has round corners and its title at the top', (
    tester,
  ) async {
    await pumpPage(tester, panel: true, size: const Size(700, 800));
    final clip = tester.widget<ClipRRect>(
      find.descendant(
        of: find.byType(PhotoPage),
        matching: find.byType(ClipRRect),
      ).first,
    );
    expect(clip.borderRadius, SprintRadius.xlBorder);
    expect(tester.getRect(find.byKey(PhotoPage.titleKey)).top, lessThan(100));
  });

  // The rule of the README: the title is 4.5:1 on the real photo. Measured on
  // blocks of 12, so a thin line of the court does not count as the ground.
  for (final place in PlaceLook.values) {
    for (final (name, size, panel, platform) in [
      ('phone', const Size(375, 812), false, TargetPlatform.android),
      ('small phone', const Size(360, 640), false, TargetPlatform.android),
      ('panel of a tablet', const Size(420, 900), true, TargetPlatform.android),
      ('tablet', const Size(820, 1180), false, TargetPlatform.android),
      ('panel of the web', const Size(800, 790), true, TargetPlatform.android),
      ('wide web', const Size(1440, 836), false, TargetPlatform.macOS),
      ('tablet on its side', const Size(1180, 820), false, TargetPlatform.android),
    ]) {
      testWidgets('contrast of the title on ${place.name}, $name', (
        tester,
      ) async {
        await pumpPage(
          tester,
          place: place,
          size: size,
          panel: panel,
          platform: platform,
          // Blank: the photo under them is measured.
          title: '\u00a0',
          subtitle: '\u00a0',
        );
        await tester.runAsync(
          () => precacheImage(
            AssetImage(place.photo),
            tester.element(find.byType(PhotoPage)),
          ),
        );
        await tester.pumpAndSettle();
        final title = tester.getRect(find.byKey(PhotoPage.titleKey));
        final line = tester.getRect(find.byKey(PhotoPage.subtitleKey));
        // As wide as the longest line, the refund's.
        final box = Rect.fromLTRB(
          title.right - 230,
          title.top,
          title.right,
          line.bottom,
        );
        final boundary = tester.renderObject<RenderRepaintBoundary>(
          find.byKey(shot),
        );
        late ByteData data;
        late int width;
        await tester.runAsync(() async {
          final image = await boundary.toImage();
          width = image.width;
          data = (await image.toByteData(
            format: ui.ImageByteFormat.rawRgba,
          ))!;
        });

        const colors = SprintColors.light;
        final ink = place.onPhoto(colors).computeLuminance();
        var worst = double.infinity;
        var photo = 0;
        const block = 12;
        for (var y = box.top.ceil(); y + block <= box.bottom; y += block) {
          for (var x = box.left.ceil(); x + block <= box.right; x += block) {
            var r = 0, g = 0, b = 0;
            for (var dy = 0; dy < block; dy++) {
              for (var dx = 0; dx < block; dx++) {
                final at = ((y + dy) * width + x + dx) * 4;
                r += data.getUint8(at);
                g += data.getUint8(at + 1);
                b += data.getUint8(at + 2);
              }
            }
            const n = block * block;
            final ground = Color.fromARGB(255, r ~/ n, g ~/ n, b ~/ n);
            final l = ground.computeLuminance();
            final ratio =
                (math.max(l, ink) + 0.05) / (math.min(l, ink) + 0.05);
            worst = math.min(worst, ratio);
            photo++;
          }
        }
        expect(photo, greaterThan(10));
        expect(worst, greaterThanOrEqualTo(4.5));
      });
    }
  }
}
