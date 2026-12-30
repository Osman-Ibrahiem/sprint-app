import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sprint/core/tokens/sprint_colors.g.dart';
import 'package:sprint/core/tokens/sprint_extras.dart';
import 'package:sprint/core/widgets/facility_card/facility_card.dart';
import 'package:sprint/core/widgets/facility_card/facility_mosaic.dart';
import 'package:sprint/core/widgets/place/place_look.dart';
import 'package:sprint/core/widgets/place/place_photo.dart';

import '../../helpers/widget_harness.dart';

const _next = FacilityNext(time: '2:00 م', spots: '39 مكان');

FacilityCard card({
  FacilityKind kind = FacilityKind.paid,
  FacilityCardForm form = const FacilityCardForm.wide(),
  String name = 'حمام السباحة',
  FacilityNext? next = _next,
  FacilityPrice price = const FacilityPrice(amount: '120 ج.م'),
  VoidCallback? onTap,
}) => FacilityCard(
  kind: kind,
  place: PlaceLook.pool,
  form: form,
  name: name,
  owningUnit: 'كلية الهندسة',
  next: next,
  price: price,
  onTap: onTap ?? () {},
);

/// WCAG contrast of [text] on [scrim] at [alpha] over a white photo, the
/// worst one there can be.
double contrastOnWhite(Color text, Color scrim, double alpha) {
  final ground = Color.alphaBlend(
    scrim.withValues(alpha: alpha),
    const Color.from(alpha: 1, red: 1, green: 1, blue: 1),
  );
  final a = text.computeLuminance();
  final b = ground.computeLuminance();
  return ((a > b ? a : b) + 0.05) / ((a > b ? b : a) + 0.05);
}

void main() {
  testWidgets('the photo is the whole card', (tester) async {
    await pumpWidgetUnderAndSettle(tester, card());
    expect(
      tester.getRect(find.byType(PlacePhoto)),
      tester.getRect(find.byType(FacilityCard)),
    );
    expect(
      tester.getSize(find.byType(FacilityCard)).height,
      SprintExtras.facilityWideHeight,
    );
  });

  testWidgets('the wide form: name, owner, what is left, the hour, the price', (
    tester,
  ) async {
    await pumpWidgetUnderAndSettle(tester, card());
    expect(find.text('حمام السباحة'), findsOneWidget);
    expect(find.text('كلية الهندسة'), findsOneWidget);
    expect(find.text('39 مكان'), findsOneWidget);
    expect(find.text('أقرب ميعاد 2:00 م'), findsOneWidget);
    expect(find.text('120 ج.م'), findsOneWidget);
    // Arabic: the name starts on the right, the places stand on the left.
    expect(
      tester.getCenter(find.text('حمام السباحة')).dx,
      greaterThan(tester.getCenter(find.text('39 مكان')).dx),
    );
  });

  testWidgets('a small tile has the hour alone, a roomy one says what it is', (
    tester,
  ) async {
    await pumpWidgetUnderAndSettle(
      tester,
      card(form: const FacilityCardForm.tile()),
    );
    expect(find.text('2:00 م'), findsOneWidget);
    expect(find.text('كلية الهندسة'), findsNothing);
    await pumpWidgetUnderAndSettle(
      tester,
      card(form: const FacilityCardForm.tile(roomy: true)),
    );
    expect(find.text('أقرب ميعاد 2:00 م'), findsOneWidget);
  });

  testWidgets('the last places take their own colour, and their words', (
    tester,
  ) async {
    await pumpWidgetUnderAndSettle(
      tester,
      card(next: const FacilityNext(time: '2:00 م', spots: 'فاضل 4', few: true)),
    );
    expect(
      tester.widget<Text>(find.text('فاضل 4')).style!.color,
      SprintColors.light.onPhotoFew,
    );
  });

  testWidgets('a day with nothing left says so and has no count', (
    tester,
  ) async {
    await pumpWidgetUnderAndSettle(tester, card(next: null));
    expect(find.text('مفيش مواعيد النهارده'), findsOneWidget);
    expect(find.byKey(FacilityCard.spotsKey), findsNothing);
  });

  testWidgets('an offer strikes the old price beside the new one', (
    tester,
  ) async {
    await pumpWidgetUnderAndSettle(
      tester,
      card(
        price: const FacilityPrice(amount: '96 ج.م', oldAmount: '120 ج.م'),
      ),
    );
    final line = tester.widget<Text>(find.byKey(FacilityCard.oldPriceKey));
    final spans = (line.textSpan! as TextSpan).children!.cast<TextSpan>();
    expect(spans.first.text, '120 ج.م');
    expect(spans.first.style!.decoration, TextDecoration.lineThrough);
    expect(
      spans.first.style!.decorationColor,
      SprintColors.light.onPhotoLight,
    );
    expect(spans.last.text, '96 ج.م');
    expect(spans.last.style, isNull);
  });

  testWidgets('free says مجاني and shows no price', (tester) async {
    await pumpWidgetUnderAndSettle(
      tester,
      card(kind: FacilityKind.free, price: const FacilityPrice()),
    );
    expect(find.text('مجاني'), findsOneWidget);
    expect(find.textContaining('ج.م'), findsNothing);
  });

  testWidgets('one pressable target that shrinks a little while pressed', (
    tester,
  ) async {
    var taps = 0;
    await pumpWidgetUnderAndSettle(tester, card(onTap: () => taps++));
    double scale() =>
        tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale;
    expect(scale(), 1);
    final press = await tester.startGesture(
      tester.getCenter(find.byType(FacilityCard)),
    );
    await tester.pumpAndSettle();
    expect(scale(), SprintExtras.facilityPressedScale);
    await press.up();
    await tester.pumpAndSettle();
    expect(scale(), 1);
    expect(taps, 1);
  });

  testWidgets('a long name grows the card, in every form and at 300%', (
    tester,
  ) async {
    const name = 'صالة اللياقة البدنية المتعددة الأغراض بكلية التربية الرياضية';
    for (final form in const [
      FacilityCardForm.wide(),
      FacilityCardForm.tile(),
      FacilityCardForm.tile(
        minHeight: SprintExtras.facilityLeadHeight,
        isLead: true,
      ),
    ]) {
      for (final scale in [1.0, 2.0, 3.0]) {
        await pumpWidgetUnderAndSettle(
          tester,
          SizedBox(
            width: form.isTile ? 206 : 358,
            child: card(form: form, name: name),
          ),
          textScale: scale,
        );
        expect(tester.takeException(), isNull);
        final whole = tester.getRect(find.byType(FacilityCard));
        final words = tester.getRect(find.text(name));
        expect(whole.top, lessThan(words.top));
        expect(whole.bottom, greaterThan(words.bottom));
      }
    }
  });

  testWidgets('spoken as one sentence', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpWidgetUnderAndSettle(tester, card());
    expect(
      tester.getSemantics(find.byType(FacilityCard)).label,
      'منشأة حمام السباحة، كلية الهندسة، 39 مكان، '
      'أقرب ميعاد 2:00 م، 120 ج.م',
    );
    handle.dispose();
  });

  testWidgets('the loading form has the same size and is silent to readers', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpWidgetUnderAndSettle(tester, card());
    final size = tester.getSize(find.byType(FacilityCard));
    await pumpWidgetUnder(tester, const FacilityCard.loading());
    expect(tester.getSize(find.byType(FacilityCard)), size);
    expect(find.byKey(FacilityCard.loadingKey), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('.+')), findsNothing);
    handle.dispose();
  });

  test('white and the "few" colour read over a white photo of every place', () {
    for (final colors in [SprintColors.light, SprintColors.dark]) {
      for (final place in PlaceLook.values) {
        final scrim = place.color(colors);
        expect(
          contrastOnWhite(colors.onPhotoLight, scrim, SprintExtras.photoScrim),
          greaterThanOrEqualTo(4.5),
          reason: place.name,
        );
        expect(
          contrastOnWhite(colors.onPhotoFew, scrim, SprintExtras.photoScrimFew),
          greaterThanOrEqualTo(4.5),
          reason: place.name,
        );
      }
    }
  });

  group('the mosaic', () {
    Future<List<Rect>> mosaic(
      WidgetTester tester, {
      required double width,
      int count = 5,
      double textScale = 1,
    }) async {
      await pumpWidgetUnderAndSettle(
        tester,
        SizedBox(
          width: width,
          child: FacilityMosaic(
            count: count,
            builder: (_, index, form) => card(name: 'مكان $index', form: form),
          ),
        ),
        size: Size(width, 2000),
        textScale: textScale,
      );
      expect(tester.takeException(), isNull);
      return [
        for (var i = 0; i < count; i++)
          tester.getRect(
            find.ancestor(
              of: find.text('مكان $i'),
              matching: find.byType(FacilityCard),
            ),
          ),
      ];
    }

    testWidgets('phone: a big one with two beside it, then a pair', (
      tester,
    ) async {
      final r = await mosaic(tester, width: 358);
      expect(r[0].right, 358);
      expect(r[0].height, SprintExtras.facilityLeadHeight);
      expect(r[1].top, r[0].top);
      expect(r[2].bottom, moreOrLessEquals(r[0].bottom));
      expect(r[1].width, lessThan(r[0].width));
      expect(r[3].top, r[4].top);
      expect(r[4].width, greaterThan(r[3].width));
    });

    testWidgets('web: the big one beside two rows of two', (tester) async {
      final r = await mosaic(tester, width: 1240);
      expect(r[1].top, r[0].top);
      expect(r[2].top, r[0].top);
      expect(r[3].bottom, moreOrLessEquals(r[0].bottom));
      expect(r[4].bottom, moreOrLessEquals(r[0].bottom));
    });

    testWidgets('large text: one under the other, full width', (tester) async {
      final r = await mosaic(tester, width: 358, textScale: 2);
      for (final rect in r) {
        expect(rect.width, 358);
      }
    });

    testWidgets('any number of facilities fits', (tester) async {
      for (final width in [328.0, 700.0, 1240.0]) {
        for (final count in [1, 2, 3, 4, 6]) {
          final r = await mosaic(tester, width: width, count: count);
          expect(r, hasLength(count));
        }
      }
    });
  });
}
