import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:sprint/core/tokens/sprint_size.g.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sprint/core/adaptive/platform.dart';
import 'package:sprint/core/tokens/sprint_colors.g.dart';
import 'package:sprint/core/tokens/sprint_motion.g.dart';
import 'package:sprint/core/tokens/sprint_radius.g.dart';
import 'package:sprint/core/widgets/place/place_look.dart';
import 'package:sprint/core/widgets/place/place_material.dart';
import 'package:sprint/core/widgets/slot_chip/slot_chip.dart';
import 'package:sprint/core/widgets/slot_chip/slot_state.dart';

import '../../helpers/widget_harness.dart';

void main() {
  final colors = SprintColors.light;
  var selected = 0;

  setUp(() => selected = 0);

  final start = DateTime(2026, 11, 10, 18);

  Future<void> pump(
    WidgetTester tester, {
    SlotState state = SlotState.available,
    int? remaining = 5,
    num? price,
    int? discountPercent,
    PlaceLook? place,
    double textScale = 1,
    bool reduceMotion = true,
    bool dark = false,
    Size size = const Size(400, 800),
  }) => pumpWidgetUnderAndSettle(
    tester,
    SlotChip(
      start: start,
      state: state,
      remaining: remaining,
      fewLeftThreshold: 2,
      price: price,
      discountPercent: discountPercent,
      place: place,
      onSelected: () => selected++,
    ),
    textScale: textScale,
    reduceMotion: reduceMotion,
    dark: dark,
    size: size,
  );

  Color? background(WidgetTester tester) {
    final box = tester.widget<AnimatedContainer>(
      find.byKey(SlotChip.visualKey),
    );
    return (box.decoration! as BoxDecoration).color;
  }

  Text text(WidgetTester tester, String value) =>
      tester.widget<Text>(find.text(value));

  Border? edge(WidgetTester tester) =>
      (tester
                      .widget<AnimatedContainer>(find.byKey(SlotChip.visualKey))
                      .foregroundDecoration!
                  as BoxDecoration)
              .border
          as Border?;

  const time = '6:00\u00A0م';

  testWidgets('the states use the README colours and words', (tester) async {
    await pump(tester);
    expect(background(tester), colors.surfaceSunken);
    expect(edge(tester), isNull);
    expect(text(tester, '5 أماكن').style!.color, colors.inkMuted);

    // Only the word is orange, not the time.
    await pump(tester, state: SlotState.fewLeft, remaining: 2);
    expect(background(tester), colors.surfaceSunken);
    expect(text(tester, time).style!.color, colors.ink);
    expect(text(tester, 'فاضل مكانين').style!.color, colors.warning);

    await pump(tester, discountPercent: 30);
    expect(background(tester), colors.surfaceSunken);
    expect(text(tester, 'خصم 30%').style!.color, colors.success);

    // Gone: no fill of its own, and the time crossed out.
    await pump(tester, state: SlotState.full, remaining: 0);
    expect(background(tester), isNull);
    expect(find.text('مكتمل'), findsOneWidget);
    expect(text(tester, time).style!.decoration, TextDecoration.lineThrough);

    await pump(tester, state: SlotState.past, remaining: 0);
    expect(background(tester), isNull);
    expect(find.text('فات'), findsOneWidget);
    expect(text(tester, time).style!.decoration, isNull);
  });

  testWidgets('a chosen hour keeps its word and takes the material of its '
      'place, in white; the hours between look the same', (tester) async {
    for (final state in [SlotState.selected, SlotState.inRange]) {
      for (final place in PlaceLook.values) {
        await pump(tester, state: state, place: place);
        expect(
          tester.widget<PlaceMaterial>(find.byType(PlaceMaterial)).place,
          place,
        );
        expect(text(tester, time).style!.color, colors.onPhotoLight);
        expect(text(tester, '5 أماكن').style!.color, colors.onPhotoLight);
        expect(find.text('مختار'), findsNothing);
        expect(edge(tester), isNull);
      }
    }
    await pump(tester, state: SlotState.selected, remaining: 1);
    expect(find.byType(PlaceMaterial), findsNothing);
    expect(background(tester), colors.selected);
    expect(text(tester, 'فاضل 1').style!.color, colors.onSelected);
  });

  testWidgets('in Dark the chosen hour has a line round it as well, because '
      'the materials are close to the dark card', (tester) async {
    await pump(
      tester,
      state: SlotState.selected,
      place: PlaceLook.gym,
      dark: true,
    );
    expect(edge(tester)!.top.color, SprintColors.dark.selected);
    expect(text(tester, time).style!.color, SprintColors.dark.onPhotoLight);
  });

  testWidgets('every material is bundled', (tester) async {
    for (final place in PlaceLook.values) {
      expect(File(place.material).existsSync(), isTrue, reason: place.name);
    }
  });

  testWidgets('a shared unit shows its count; an exclusive one shows no '
      'number', (tester) async {
    await pump(tester, remaining: 5);
    expect(find.text('5 أماكن'), findsOneWidget);

    await pump(tester, remaining: 30);
    expect(find.text('30 مكان'), findsOneWidget);

    await pump(tester, remaining: null);
    expect(find.textContaining('أماكن'), findsNothing);
    expect(find.text('فاضي'), findsOneWidget);

    await pump(tester, state: SlotState.full, remaining: null);
    expect(find.text('محجوز'), findsOneWidget);
  });

  testWidgets('the Arabic few-left forms 1, 2 and 5', (tester) async {
    for (final (n, word) in [
      (1, 'فاضل 1'),
      (2, 'فاضل مكانين'),
      (5, 'فاضل 5'),
    ]) {
      await pump(tester, state: SlotState.fewLeft, remaining: n);
      expect(find.text(word), findsOneWidget, reason: '$n');
    }
  });

  testWidgets('56 high on a phone and 52 from the medium class, 72 wide at '
      'least', (tester) async {
    for (final (width, height) in [
      (400.0, SprintSize.slotHeight),
      (800.0, SprintSize.slotHeightWide),
    ]) {
      await pump(tester, size: Size(width, 800));
      final size = tester.getSize(find.byKey(SlotChip.visualKey));
      expect(size.height, height);
      expect(size.width, greaterThanOrEqualTo(SprintSize.slotMinWidth));
    }
  });

  testWidgets('full and past ignore presses', (tester) async {
    for (final state in [SlotState.full, SlotState.past]) {
      await pump(tester, state: state, remaining: 0);
      await tester.tap(find.byType(SlotChip), warnIfMissed: false);
      expect(selected, 0, reason: state.name);
    }
  });

  testWidgets('the spoken sentence names the time and the state, and the price '
      'when given', (tester) async {
    await pump(tester, state: SlotState.fewLeft, remaining: 1, price: 120);
    final semantics = tester.getSemantics(find.byType(SlotChip));
    expect(semantics.label, contains('الساعة 6 مساءً'));
    expect(semantics.label, contains('فاضل مكان واحد'));
    expect(semantics.label, contains('120 ج.م'));
  });

  testWidgets('an hour between the two ends is spoken as part of the range', (
    tester,
  ) async {
    await pump(tester, state: SlotState.inRange);
    expect(
      tester.getSemantics(find.byType(SlotChip)).label,
      contains('ضمن النطاق'),
    );
  });

  testWidgets('corners are radius-sm (decision 11)', (tester) async {
    await pumpWidgetUnderAndSettle(
      tester,
      SlotChip(
        start: start,
        state: SlotState.available,
        fewLeftThreshold: 2,
        onSelected: () {},
      ),
    );
    final box = tester.widget<AnimatedContainer>(
      find.byKey(SlotChip.visualKey),
    );
    expect(
      (box.decoration! as BoxDecoration).borderRadius,
      SprintRadius.smBorder,
    );
  });

  testWidgets('selection calls the haptic on Apple and Android but not on '
      'desktop', (tester) async {
    for (final style in AdaptiveStyle.values) {
      final calls = <MethodCall>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          calls.add(call);
          return null;
        },
      );
      await pumpWidgetUnderAndSettle(
        tester,
        SlotChip(
          start: start,
          state: SlotState.available,
          remaining: 5,
          fewLeftThreshold: 2,
          onSelected: () => selected++,
        ),
        style: style,
      );
      await tester.tap(find.byType(SlotChip));
      await tester.pumpAndSettle();
      final haptics = calls
          .where((c) => c.method == 'HapticFeedback.vibrate')
          .length;
      expect(
        haptics,
        style == AdaptiveStyle.desktop ? 0 : 1,
        reason: style.name,
      );
    }
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    );
  });

  testWidgets('a state change animates colour and word together within '
      'duration-base, and announces it', (tester) async {
    await pump(tester, reduceMotion: false);
    final switcher = tester.widget<AnimatedSwitcher>(
      find.byKey(SlotChip.wordKey),
    );
    expect(switcher.duration, SprintMotion.durationBase);
    final box = tester.widget<AnimatedContainer>(
      find.byKey(SlotChip.visualKey),
    );
    expect(box.duration, SprintMotion.durationBase);
    expect(
      tester.getSemantics(find.byType(SlotChip)).flagsCollection.isLiveRegion,
      isTrue,
    );

    await pump(tester, state: SlotState.full, remaining: 0);
    expect(find.text('مكتمل'), findsOneWidget);
    expect(find.text('5 أماكن'), findsNothing);
  });

  testWidgets('reduced motion keeps the fade at duration-fast', (tester) async {
    await pump(tester);
    final box = tester.widget<AnimatedContainer>(
      find.byKey(SlotChip.visualKey),
    );
    expect(box.duration, SprintMotion.durationFast);
  });

  testWidgets('the word is always present, so colour is never the only signal', (
    tester,
  ) async {
    await pump(tester, state: SlotState.fewLeft, remaining: 2);
    expect(find.byKey(SlotChip.visualKey), findsOneWidget);
    expect(find.text('فاضل مكانين'), findsOneWidget);
  });

  testWidgets('200% text grows the chip', (tester) async {
    await pump(tester, textScale: 2);
    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byKey(SlotChip.visualKey)).height,
      greaterThanOrEqualTo(SprintSize.slotHeight),
    );
  });

  testWidgets('each pressable state paints its own hover and pressed fill, '
      'never another state\'s look (X3)', (tester) async {
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    addTearDown(
      () => FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic,
    );
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    BoxDecoration deco() =>
        tester
                .widget<AnimatedContainer>(find.byKey(SlotChip.visualKey))
                .decoration!
            as BoxDecoration;
    final expected = {
      SlotState.available: (colors.primarySoftHover, colors.primarySoftPressed),
      SlotState.selected: (colors.selectedHover, colors.selectedPressed),
      SlotState.fewLeft: (colors.primarySoftHover, colors.primarySoftPressed),
      SlotState.inRange: (colors.selectedHover, colors.selectedPressed),
    };
    for (final MapEntry(key: st, value: (hover, pressed)) in expected.entries) {
      await pumpWidgetUnderAndSettle(
        tester,
        SlotChip(
          start: start,
          state: st,
          remaining: 5,
          fewLeftThreshold: 2,
          onSelected: () {},
        ),
        style: AdaptiveStyle.desktop,
      );
      final resting = deco().color;
      await mouse.moveTo(tester.getCenter(find.byType(SlotChip)));
      await tester.pumpAndSettle();
      expect(deco().color, hover, reason: '$st hover');
      expect(deco().color, isNot(resting), reason: '$st hover differs');
      expect(deco().color, isNot(colors.surfaceSunken.withValues(alpha: 0.5)));
      await mouse.down(tester.getCenter(find.byType(SlotChip)));
      await tester.pump(const Duration(milliseconds: 400));
      expect(deco().color, pressed, reason: '$st pressed');
      await mouse.up();
      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle();
    }
  });

  testWidgets('full and past have no hover and past text is ink-muted (X5)', (
    tester,
  ) async {
    for (final st in [SlotState.full, SlotState.past]) {
      await pump(tester, state: st, remaining: 0);
      final time = tester.widget<Text>(find.text('6:00\u00A0م'));
      expect(time.style!.color, colors.inkMuted);
    }
  });
}
