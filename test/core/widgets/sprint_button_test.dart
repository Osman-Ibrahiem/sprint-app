import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sprint/core/adaptive/adaptive_loader.dart';
import 'package:sprint/core/adaptive/adaptive_pressable.dart';
import 'package:sprint/core/adaptive/platform.dart';
import 'package:sprint/core/tokens/sprint_colors.g.dart';
import 'package:sprint/core/tokens/sprint_radius.g.dart';
import 'package:sprint/core/tokens/sprint_size.g.dart';
import 'package:sprint/core/tokens/sprint_spacing.g.dart';
import 'package:sprint/core/widgets/sprint_button/sprint_button.dart';

import '../../helpers/widget_harness.dart';

void main() {
  final colors = SprintColors.light;
  var presses = 0;

  setUp(() => presses = 0);

  Future<void> pump(
    WidgetTester tester,
    SprintButton button, {
    AdaptiveStyle? style,
    Locale locale = const Locale('ar'),
    double textScale = 1,
  }) async {
    await pumpWidgetUnderAndSettle(
      tester,
      button,
      style: style,
      locale: locale,
      textScale: textScale,
    );
  }

  BoxDecoration surfaceOf(WidgetTester tester) =>
      tester
              .widget<DecoratedBox>(find.byKey(AdaptivePressable.surfaceKey))
              .decoration
          as BoxDecoration;

  testWidgets('no variant has an outline, and only the white one has a shadow, '
      'because it stands on the page', (tester) async {
    for (final variant in SprintButtonVariant.values) {
      await pump(
        tester,
        SprintButton(label: 'x', variant: variant, onPressed: () {}),
      );
      final decoration = surfaceOf(tester);
      expect(decoration.border, isNull, reason: variant.name);
      expect(
        decoration.boxShadow,
        variant == SprintButtonVariant.surface ? colors.shadowCard : isNull,
        reason: variant.name,
      );
    }
  });

  testWidgets('the loader takes the label colour, so it shows on the fill', (
    tester,
  ) async {
    await pump(
      tester,
      SprintButton(label: 'x', loading: true, onPressed: () {}),
    );
    expect(
      tester.widget<AdaptiveLoader>(find.byType(AdaptiveLoader)).color,
      colors.onPrimary,
    );
  });

  testWidgets('the five variants use the Button README token colours', (
    tester,
  ) async {
    final expected = {
      SprintButtonVariant.primary: colors.primary,
      SprintButtonVariant.soft: colors.primarySoft,
      SprintButtonVariant.surface: colors.surface,
      SprintButtonVariant.danger: colors.dangerSoft,
      SprintButtonVariant.text: null,
    };
    for (final entry in expected.entries) {
      await pump(
        tester,
        SprintButton(
          label: 'تأكيد الحجز',
          variant: entry.key,
          onPressed: () {},
        ),
      );
      final surface = tester.widget<DecoratedBox>(
        find.byKey(AdaptivePressable.surfaceKey),
      );
      expect((surface.decoration as BoxDecoration).color, entry.value);
    }
  });

  Color? surfaceColor(WidgetTester tester) =>
      (tester
                  .widget<DecoratedBox>(
                    find.byKey(AdaptivePressable.surfaceKey),
                  )
                  .decoration
              as BoxDecoration)
          .color;

  testWidgets('every variant changes on hover and on press, in its own colour '
      'family (decision U1)', (tester) async {
    final expected = {
      SprintButtonVariant.primary: (colors.primaryHover, colors.primaryPressed),
      SprintButtonVariant.soft: (
        colors.primarySoftHover,
        colors.primarySoftPressed,
      ),
      SprintButtonVariant.surface: (
        colors.primarySoftHover,
        colors.primarySoftPressed,
      ),
      SprintButtonVariant.danger: (
        colors.dangerSoftHover,
        colors.dangerSoftPressed,
      ),
      // No fill to darken: the press fades it.
      SprintButtonVariant.text: (colors.surfaceSunken, null),
    };
    expect(expected.keys.toSet(), SprintButtonVariant.values.toSet());
    // Hover highlights show in the traditional (mouse and keyboard) mode.
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    addTearDown(
      () => FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic,
    );
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    for (final MapEntry(key: variant, value: (hover, pressed))
        in expected.entries) {
      await pump(
        tester,
        SprintButton(label: 'تأكيد', variant: variant, onPressed: () {}),
        style: AdaptiveStyle.desktop,
      );
      final resting = surfaceColor(tester);

      await mouse.moveTo(tester.getCenter(find.byType(SprintButton)));
      await tester.pumpAndSettle();
      expect(surfaceColor(tester), hover, reason: '$variant hover');
      expect(surfaceColor(tester), isNot(resting), reason: '$variant hover');

      await mouse.down(tester.getCenter(find.byType(SprintButton)));
      await tester.pump();
      if (pressed == null) {
        expect(find.byKey(AdaptivePressable.fadeKey), findsOneWidget);
      } else {
        expect(surfaceColor(tester), pressed, reason: '$variant pressed');
        expect(
          surfaceColor(tester),
          isNot(resting),
          reason: '$variant pressed',
        );
      }
      await mouse.up();
      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle();
    }
  });

  testWidgets('both sizes are capsules; md has space-5 sides and sm space-4', (tester) async {
    for (final (size, radius, side) in [
      (SprintButtonSize.md, SprintRadius.fullBorder, SprintSpacing.space5),
      (SprintButtonSize.sm, SprintRadius.fullBorder, SprintSpacing.space4),
    ]) {
      await pump(
        tester,
        SprintButton(label: 'تأكيد', size: size, onPressed: () {}),
      );
      final surface = tester.widget<DecoratedBox>(
        find.byKey(AdaptivePressable.surfaceKey),
      );
      expect((surface.decoration as BoxDecoration).borderRadius, radius);
      final padding = tester.widget<Padding>(
        find
            .descendant(
              of: find.byKey(SprintButton.visualKey),
              matching: find.byType(Padding),
            )
            .first,
      );
      final insets = padding.padding as EdgeInsetsDirectional;
      expect(insets.start, side, reason: '$size');
      expect(insets.end, side, reason: '$size');
    }
  });

  testWidgets('labels stay whole on a 320 window at 200% text', (tester) async {
    for (final size in SprintButtonSize.values) {
      await pumpWidgetUnderAndSettle(
        tester,
        SprintButton(label: 'متابعة للدفع', size: size, onPressed: () {}),
        textScale: 2,
        size: const Size(320, 800),
      );
      expect(tester.takeException(), isNull);
      final paragraph = tester.renderObject<RenderParagraph>(
        find.text('متابعة للدفع'),
      );
      expect(paragraph.didExceedMaxLines, isFalse);
    }
  });

  testWidgets('md is control-height and sm is control-height-sm with a 48 hit '
      'area', (tester) async {
    await pump(
      tester,
      SprintButton(
        label: 'تأكيد',
        variant: SprintButtonVariant.soft,
        onPressed: () {},
      ),
    );
    expect(
      tester.getSize(find.byKey(SprintButton.visualKey)).height,
      SprintSize.controlHeight,
    );

    await pump(
      tester,
      SprintButton(label: 'تأكيد', size: SprintButtonSize.sm, onPressed: () {}),
    );
    expect(
      tester.getSize(find.byKey(SprintButton.visualKey)).height,
      SprintSize.controlHeightSm,
    );
    expect(
      tester.getSize(find.byType(SprintButton)).height,
      greaterThanOrEqualTo(SprintSize.controlHeight),
    );
  });

  testWidgets('on a phone the main button and full-width buttons are 56; from '
      'the medium class they are 48', (tester) async {
    for (final (width, main, stacked, side) in [
      (390.0, SprintSize.controlHeightLg, SprintSize.controlHeightLg, 48.0),
      (800.0, SprintSize.controlHeight, SprintSize.controlHeight, 48.0),
    ]) {
      Future<double> height(SprintButton button) async {
        await pumpWidgetUnderAndSettle(tester, button, size: Size(width, 800));
        return tester.getSize(find.byKey(SprintButton.visualKey)).height;
      }

      expect(await height(SprintButton(label: 'متابعة', onPressed: () {})), main);
      expect(
        await height(
          SprintButton(
            label: 'رجوع',
            variant: SprintButtonVariant.soft,
            expand: true,
            onPressed: () {},
          ),
        ),
        stacked,
      );
      expect(
        await height(
          SprintButton(
            label: 'رجوع',
            variant: SprintButtonVariant.soft,
            onPressed: () {},
          ),
        ),
        side,
      );
    }
  });

  testWidgets('start and end icons show, and directional icons mirror in RTL', (
    tester,
  ) async {
    await pump(
      tester,
      SprintButton(
        label: 'التالي',
        icon: const SprintButtonIcon(
          Icons.arrow_forward,
          position: SprintButtonIconPosition.end,
          mirrorInRtl: true,
        ),
        onPressed: () {},
      ),
    );
    expect(find.byIcon(Icons.arrow_forward), findsOneWidget);
    expect(find.byType(Transform), findsWidgets); // mirrored in Arabic
  });

  testWidgets('loading keeps its own label, the loader takes the icon\'s '
      'place, taps do nothing, the width does not change (X13)', (
    tester,
  ) async {
    for (final locale in const [Locale('ar'), Locale('en')]) {
      for (final scale in [1.0, 2.0, 3.0]) {
        for (final withIcon in [false, true]) {
          SprintButton button({required bool loading}) => SprintButton(
            label: locale.languageCode == 'ar' ? 'متابعة للدفع' : 'Pay now',
            loading: loading,
            icon: withIcon
                ? const SprintButtonIcon(
                    Icons.lock_outline,
                    position: SprintButtonIconPosition.start,
                  )
                : null,
            onPressed: () => presses++,
          );
          await pump(
            tester,
            button(loading: false),
            locale: locale,
            textScale: scale,
          );
          final idle = tester.getSize(find.byKey(SprintButton.visualKey));
          await pump(
            tester,
            button(loading: true),
            locale: locale,
            textScale: scale,
          );
          expect(find.byType(AdaptiveLoader), findsOneWidget);
          expect(
            find.text(locale.languageCode == 'ar' ? 'متابعة للدفع' : 'Pay now'),
            findsOneWidget,
          );
          expect(
            tester.getSize(find.byKey(SprintButton.visualKey)),
            idle,
            reason: '${locale.languageCode} x$scale icon=$withIcon',
          );
        }
      }
    }
    await pump(
      tester,
      SprintButton(
        label: 'تأكيد الحجز',
        loading: true,
        onPressed: () => presses++,
      ),
    );
    await tester.tap(find.byType(SprintButton), warnIfMissed: false);
    expect(presses, 0);
    final handle = tester.ensureSemantics();
    expect(find.bySemanticsLabel('جاري التحميل'), findsWidgets);
    handle.dispose();
  });

  testWidgets('the loader stands beside the label, inside the button', (
    tester,
  ) async {
    for (final locale in const [Locale('ar'), Locale('en')]) {
      for (final size in SprintButtonSize.values) {
        await pump(
          tester,
          SprintButton(
            label: 'سبرنت',
            size: size,
            loading: true,
            onPressed: () {},
          ),
          locale: locale,
        );
        final loader = tester.getRect(find.byType(AdaptiveLoader));
        final button = tester.getRect(find.byKey(SprintButton.visualKey));
        expect(loader.overlaps(tester.getRect(find.text('سبرنت'))), isFalse);
        expect(button.left, lessThan(loader.left));
        expect(button.right, greaterThan(loader.right));
      }
    }
  });

  testWidgets('disabled keeps the label and announces it unavailable', (
    tester,
  ) async {
    await pump(tester, const SprintButton(label: 'إلغاء الحجز'));
    expect(find.text('إلغاء الحجز'), findsOneWidget);
    final semantics = tester.getSemantics(find.byType(SprintButton));
    expect(semantics.label, contains('إلغاء الحجز'));
    expect(semantics.label, contains('غير متاح'));
  });

  testWidgets('a label with a price renders in full with Western digits', (
    tester,
  ) async {
    await pump(
      tester,
      SprintButton(label: 'تأكيد الحجز · 120 ج.م', onPressed: () {}),
    );
    expect(find.text('تأكيد الحجز · 120 ج.م'), findsOneWidget);
  });

  testWidgets('press feedback follows the platform', (tester) async {
    for (final style in AdaptiveStyle.values) {
      await pump(
        tester,
        SprintButton(label: 'تأكيد', onPressed: () => presses++),
        style: style,
      );
      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(SprintButton)),
      );
      await tester.pumpAndSettle();
      if (style == AdaptiveStyle.android) {
        expect(find.byKey(AdaptivePressable.rippleKey), findsOneWidget);
      } else {
        expect(surfaceColor(tester), colors.primaryPressed);
        expect(find.byKey(AdaptivePressable.fadeKey), findsNothing);
      }
      await gesture.up();
    }
  });

  testWidgets('the focus ring shows on keyboard focus', (tester) async {
    await pump(tester, SprintButton(label: 'تأكيد', onPressed: () {}));
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    addTearDown(
      () => FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic,
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('focus-ring-visible')), findsOneWidget);
  });

  testWidgets('no variant fills with selected, the colour of a choice', (tester) async {
    for (final variant in SprintButtonVariant.values) {
      await pump(
        tester,
        SprintButton(label: 'زر', variant: variant, onPressed: () {}),
      );
      final surface = tester.widget<DecoratedBox>(
        find.byKey(AdaptivePressable.surfaceKey),
      );
      expect(
        (surface.decoration as BoxDecoration).color,
        isNot(colors.selected),
        reason: variant.name,
      );
    }
  });

  testWidgets('at 200% text the button grows instead of clipping', (
    tester,
  ) async {
    await pump(
      tester,
      SprintButton(label: 'تأكيد الحجز · 120 ج.م', onPressed: () {}),
      textScale: 2,
    );
    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byKey(SprintButton.visualKey)).height,
      greaterThan(SprintSize.controlHeight),
    );
  });

  testWidgets('English label renders and the button stays pressable', (
    tester,
  ) async {
    await pump(
      tester,
      SprintButton(label: 'Confirm booking', onPressed: () => presses++),
      locale: const Locale('en'),
    );
    await tester.tap(find.byType(SprintButton));
    expect(presses, 1);
  });
}
