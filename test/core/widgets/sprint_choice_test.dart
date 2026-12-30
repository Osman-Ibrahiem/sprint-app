import 'dart:ui' show CheckedState;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sprint/core/tokens/sprint_colors.g.dart';
import 'package:sprint/core/tokens/sprint_extras.dart';
import 'package:sprint/core/widgets/choice/sprint_choice.dart';

import '../../helpers/widget_harness.dart';

/// Decision X16: SprintRadio and SprintCheckbox, a 22 mark in a 48 target,
/// five states, shape cues, one semantics node.
void main() {
  Container container(WidgetTester tester, Key mark) =>
      tester.widget<Container>(
        find
            .descendant(of: find.byKey(mark), matching: find.byType(Container))
            .first,
      );

  for (final dark in [false, true]) {
    final c = dark ? SprintColors.dark : SprintColors.light;
    testWidgets('radio states (${dark ? 'dark' : 'light'})', (tester) async {
      Future<BoxDecoration> state({
        required bool selected,
        VoidCallback? onChanged,
        bool error = false,
      }) async {
        await pumpWidgetUnderAndSettle(
          tester,
          SprintRadio(
            selected: selected,
            label: 'خيار',
            onChanged: onChanged,
            error: error,
          ),
          dark: dark,
        );
        return container(tester, SprintRadio.markKey).decoration!
            as BoxDecoration;
      }

      Color edge(BoxDecoration d) => (d.border! as Border).top.color;
      void noop() {}
      expect(
        edge(await state(selected: false, onChanged: noop)),
        c.controlBorder,
      );
      expect(edge(await state(selected: true, onChanged: noop)), c.selected);
      expect(edge(await state(selected: false, onChanged: null)), c.line);
      expect(
        edge(await state(selected: false, onChanged: noop, error: true)),
        c.danger,
      );
      // Shape cue: the selected ring is thicker than the unselected one.
      final sel =
          (await state(selected: true, onChanged: noop)).border! as Border;
      final un =
          (await state(selected: false, onChanged: noop)).border! as Border;
      expect(sel.top.width, greaterThan(un.top.width));
    });

    testWidgets(
      'checkbox states and a check when selected (${dark ? 'dark' : 'light'})',
      (tester) async {
        await pumpWidgetUnderAndSettle(
          tester,
          SprintCheckbox(selected: true, label: 'خيار', onChanged: (_) {}),
          dark: dark,
        );
        final d =
            container(tester, SprintCheckbox.markKey).decoration!
                as BoxDecoration;
        expect(d.color, c.selected);
        expect(find.byType(Icon), findsOneWidget);
        await pumpWidgetUnderAndSettle(
          tester,
          SprintCheckbox(selected: false, label: 'خيار', onChanged: (_) {}),
          dark: dark,
        );
        expect(find.byType(Icon), findsNothing);
        final u =
            container(tester, SprintCheckbox.markKey).decoration!
                as BoxDecoration;
        expect((u.border! as Border).top.color, c.controlBorder);
      },
    );
  }

  testWidgets('22 mark inside a 48 target, one semantics node, taps toggle, '
      'RTL and 300% text', (tester) async {
    final handle = tester.ensureSemantics();
    var value = false;
    await pumpWidgetUnderAndSettle(
      tester,
      StatefulBuilder(
        builder: (context, set) => SprintCheckbox(
          selected: value,
          label: 'أوافق',
          onChanged: (v) => set(() => value = v),
        ),
      ),
      textScale: 3,
    );
    expect(
      tester.getSize(find.byKey(SprintCheckbox.markKey)),
      const Size.square(SprintExtras.choiceMarkSize),
    );
    final target = tester.getSize(find.byType(SprintCheckbox));
    expect(target.width, greaterThanOrEqualTo(48));
    expect(target.height, greaterThanOrEqualTo(48));
    final sem = tester.getSemantics(find.bySemanticsLabel('أوافق'));
    expect(sem.flagsCollection.isChecked, CheckedState.isFalse);
    await tester.tap(find.byType(SprintCheckbox));
    await tester.pump();
    expect(value, isTrue);
    expect(
      tester
          .getSemantics(find.bySemanticsLabel('أوافق'))
          .flagsCollection
          .isChecked,
      CheckedState.isTrue,
    );
    handle.dispose();
  });

  testWidgets('radio is a mutually exclusive radio button', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpWidgetUnderAndSettle(
      tester,
      SprintRadio(selected: true, label: 'العربية', onChanged: () {}),
    );
    final sem = tester.getSemantics(find.bySemanticsLabel('العربية'));
    expect(sem.flagsCollection.isInMutuallyExclusiveGroup, isTrue);
    expect(sem.flagsCollection.isChecked, CheckedState.isTrue);
    handle.dispose();
  });
}
