import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sprint/core/tokens/sprint_extras.dart';
import 'package:sprint/core/tokens/sprint_size.g.dart';
import 'package:sprint/core/widgets/ticket/ticket.dart';
import 'package:sprint/core/widgets/ticket/ticket_path.dart';

import '../../helpers/widget_harness.dart';

/// The cut ticket: one outline with real holes, and the layout of its two
/// parts.
void main() {
  const body = ValueKey<String>('body');
  const stub = ValueKey<String>('stub');
  Widget part(Key key, double height) => SizedBox(key: key, height: height);

  group('the outline', () {
    const size = Size(340, 400);
    Path path({TicketCut? cut, TicketTear? tear}) => ticketPath(
      size,
      radius: 34,
      notch: SprintSize.notch,
      cut: cut,
      tear: tear,
    );

    test('an upright cut leaves a hole on each side and none in the middle', () {
      final p = path(cut: const TicketCutAcross(250));
      expect(p.contains(const Offset(2, 250)), isFalse);
      expect(p.contains(const Offset(338, 250)), isFalse);
      expect(p.contains(const Offset(170, 250)), isTrue);
      expect(p.contains(const Offset(2, 230)), isTrue);
      expect(p.contains(const Offset(14, 250)), isTrue);
    });

    test('a cut down leaves a hole at the top and the bottom', () {
      final p = path(cut: const TicketCutDown(200));
      expect(p.contains(const Offset(200, 2)), isFalse);
      expect(p.contains(const Offset(200, 398)), isFalse);
      expect(p.contains(const Offset(200, 200)), isTrue);
      expect(p.contains(const Offset(180, 2)), isTrue);
    });

    test('a torn side has square corners and holes down it', () {
      for (final (tear, edge, inward) in const [
        (TicketTear.left, 0.0, 1),
        (TicketTear.right, 340.0, -1),
      ]) {
        final torn = path(tear: tear);
        // The square corners of the torn side, and round ones across.
        expect(torn.contains(Offset(edge + inward, 1)), isTrue);
        expect(torn.contains(Offset(edge + inward, 399)), isTrue);
        expect(torn.contains(Offset(340 - edge - inward, 1)), isFalse);
        // 400 is 25 steps of 16.
        for (var i = 0; i < 25; i++) {
          final center = 16.0 * i + 8;
          expect(torn.contains(Offset(edge + inward * 2, center)), isFalse);
          expect(torn.contains(Offset(edge + inward * 10, center)), isTrue);
        }
      }
    });

    test('the corners are round; a torn edge has holes along the bottom and '
        'square ends', () {
      expect(path().contains(const Offset(2, 2)), isFalse);
      expect(path().contains(const Offset(2, 398)), isFalse);
      final torn = path(tear: TicketTear.foot);
      expect(torn.contains(const Offset(2, 2)), isFalse);
      expect(torn.contains(const Offset(1, 399)), isTrue);
      const step = SprintExtras.ticketTearStep;
      final count = (size.width / step).floor();
      final margin = (size.width - count * step) / 2;
      for (var i = 0; i < count; i++) {
        final center = margin + step * i + step / 2;
        expect(torn.contains(Offset(center, 398)), isFalse, reason: '$i');
        expect(torn.contains(Offset(center, 390)), isTrue, reason: '$i');
      }
    });
  });

  testWidgets('upright: the stub under the body, both the full width', (
    tester,
  ) async {
    await pumpWidgetUnderAndSettle(
      tester,
      SizedBox(
        width: 340,
        child: Ticket(body: part(body, 200), stub: part(stub, 90)),
      ),
    );
    final paper = tester.getRect(find.byType(Ticket));
    expect(paper.size, const Size(340, 290));
    expect(tester.getRect(find.byKey(body)).bottom, paper.top + 200);
    expect(tester.getRect(find.byKey(stub)).top, paper.top + 200);
    expect(tester.getSize(find.byKey(stub)).width, 340);
  });

  testWidgets('with a bounded height the stub stays and the body scrolls', (
    tester,
  ) async {
    await pumpWidgetUnderAndSettle(
      tester,
      SizedBox(
        width: 340,
        height: 300,
        child: Ticket(
          body: SingleChildScrollView(child: part(body, 900)),
          stub: part(stub, 90),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    final paper = tester.getRect(find.byType(Ticket));
    expect(paper.height, 300);
    expect(tester.getRect(find.byKey(stub)).bottom, paper.bottom);
    await tester.dragFrom(
      paper.topCenter + const Offset(0, 100),
      const Offset(0, -200),
    );
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byKey(body)).top, lessThan(paper.top - 100));
  });

  testWidgets('on its side: the stub at the end, both as tall as the taller', (
    tester,
  ) async {
    for (final locale in const [Locale('ar'), Locale('en')]) {
      await pumpWidgetUnderAndSettle(
        tester,
        SizedBox(
          width: 700,
          child: Ticket(
            axis: Axis.horizontal,
            body: part(body, 150),
            stub: part(stub, 220),
          ),
        ),
        size: const Size(800, 800),
        locale: locale,
      );
      final paper = tester.getRect(find.byType(Ticket));
      final end = tester.getRect(find.byKey(stub));
      expect(paper.height, 220);
      expect(end.width, SprintExtras.ticketStubWidth);
      expect(tester.getSize(find.byKey(body)).height, 220);
      if (locale.languageCode == 'ar') {
        expect(end.left, paper.left);
      } else {
        expect(end.right, paper.right);
      }
    }
  });

  testWidgets('on its side it grows with a side that grows later', (
    tester,
  ) async {
    final tall = ValueNotifier<double>(150);
    addTearDown(tall.dispose);
    await pumpWidgetUnderAndSettle(
      tester,
      SizedBox(
        width: 700,
        child: Ticket(
          axis: Axis.horizontal,
          // Only the side itself is rebuilt, as when a line is added to it.
          body: ValueListenableBuilder<double>(
            valueListenable: tall,
            builder: (_, height, _) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [SizedBox(height: height)],
            ),
          ),
          stub: part(stub, 200),
        ),
      ),
      size: const Size(800, 800),
    );
    expect(tester.getSize(find.byType(Ticket)).height, 200);
    tall.value = 320;
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(Ticket)).height, 320);
  });

  testWidgets('a button on the stub can be pressed', (tester) async {
    var taps = 0;
    await pumpWidgetUnderAndSettle(
      tester,
      SizedBox(
        width: 340,
        child: Ticket(
          body: part(body, 100),
          stub: TextButton(onPressed: () => taps++, child: const Text('x')),
        ),
      ),
    );
    await tester.tap(find.text('x'));
    expect(taps, 1);
  });

  testWidgets('one paper painted once: shadow, fill, then the clip', (
    tester,
  ) async {
    await pumpWidgetUnderAndSettle(
      tester,
      SizedBox(
        width: 340,
        child: Ticket(
          overPhoto: true,
          body: part(body, 200),
          stub: part(stub, 90),
        ),
      ),
    );
    expect(
      find.byType(Ticket),
      paints
        ..path()
        ..path()
        ..clipPath()
        ..line(),
    );
  });
}
