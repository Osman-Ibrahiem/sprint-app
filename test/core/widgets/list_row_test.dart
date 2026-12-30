import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:sprint/core/adaptive/adaptive_pressable.dart';
import 'package:sprint/core/tokens/sprint_colors.g.dart';
import 'package:sprint/core/tokens/sprint_radius.g.dart';
import 'package:sprint/core/tokens/sprint_size.g.dart';
import 'package:sprint/core/widgets/list_row/list_row.dart';
import 'package:sprint/core/widgets/list_row/row_card.dart';
import 'package:sprint/core/widgets/list_row/settings_row.dart';

import '../../helpers/widget_harness.dart';

/// ListRow README of design system v2.
void main() {
  const colors = SprintColors.light;

  BoxDecoration fillOf(WidgetTester tester, Finder row) =>
      tester
              .widget<DecoratedBox>(
                find.descendant(
                  of: row,
                  matching: find.byKey(AdaptivePressable.surfaceKey),
                ),
              )
              .decoration
          as BoxDecoration;

  group('settings', () {
    Future<void> pumpRows(
      WidgetTester tester, {
      Locale locale = const Locale('ar'),
      double textScale = 1,
      VoidCallback? onTap,
    }) => pumpWidgetUnderAndSettle(
      tester,
      RowCard.settings(
        children: [
          SettingsRow(
            icon: PhosphorIconsRegular.user,
            label: 'البيانات',
            selected: true,
            onTap: onTap ?? () {},
          ),
          SettingsRow(
            icon: PhosphorIconsRegular.globe,
            label: 'اللغة',
            value: 'العربية',
            opensMenu: true,
            onTap: () {},
          ),
          SettingsRow(
            icon: PhosphorIconsRegular.trash,
            label: 'حذف الحساب',
            danger: true,
            onTap: () {},
          ),
        ],
      ),
      locale: locale,
      textScale: textScale,
    );

    testWidgets('60 from one row to the next, a 38 tile 14 from the edge, and '
        'the arrows on one line', (tester) async {
      for (final locale in const [Locale('ar'), Locale('en')]) {
        await pumpRows(tester, locale: locale);
        final card = tester.getRect(find.byType(RowCard));
        final tiles = [
          for (var i = 0; i < 3; i++)
            tester.getRect(find.byKey(SettingsRow.tileKey).at(i)),
        ];
        expect(tiles[1].top - tiles[0].top, SprintSize.rowHeight);
        expect(tiles.first.size, const Size.square(SprintSize.iconTile));
        final rtl = locale.languageCode == 'ar';
        expect(
          rtl ? card.right - tiles[0].right : tiles[0].left - card.left,
          14,
        );
        final side = tester.getCenter(
          find.byIcon(PhosphorIconsBold.caretRight).first,
        );
        final down = tester.getCenter(find.byIcon(PhosphorIconsBold.caretDown));
        expect(side.dx, down.dx);
      }
    });

    testWidgets('the open one is row-selected, and only deleting is red', (
      tester,
    ) async {
      await pumpRows(tester);
      final rows = find.byType(SettingsRow);
      expect(fillOf(tester, rows.at(0)).color, colors.rowSelected);
      expect(fillOf(tester, rows.at(1)).color, isNull);
      expect(
        tester.widget<Text>(find.text('حذف الحساب')).style!.color,
        colors.danger,
      );
      expect(
        tester.widget<Text>(find.text('اللغة')).style!.color,
        colors.ink,
      );
    });

    testWidgets('large text puts the value under the name', (tester) async {
      await pumpRows(tester);
      expect(
        tester.getCenter(find.text('العربية')).dy,
        moreOrLessEquals(tester.getCenter(find.text('اللغة')).dy, epsilon: 1),
      );
      await pumpRows(tester, textScale: 2);
      expect(
        tester.getRect(find.text('العربية')).top,
        greaterThanOrEqualTo(tester.getRect(find.text('اللغة')).bottom),
      );
    });

    testWidgets('a tap anywhere on the row counts', (tester) async {
      var taps = 0;
      await pumpRows(tester, onTap: () => taps++);
      await tester.tap(find.text('البيانات'));
      await tester.tap(find.byKey(SettingsRow.tileKey).first);
      expect(taps, 2);
    });
  });

  group('list', () {
    Future<void> pumpList(WidgetTester tester, {double textScale = 1}) =>
        pumpWidgetUnderAndSettle(
          tester,
          RowCard.list(
            children: [
              for (final (i, name) in ['مريم', 'يوسف', 'نهى'].indexed)
                ListRow(
                  title: name,
                  subtitle: 'طالب',
                  note: '10:2$i ص',
                  selected: i == 0,
                  onTap: () {},
                ),
            ],
          ),
          textScale: textScale,
        );

    testWidgets('70 high, the width of the card, a line between two', (
      tester,
    ) async {
      await pumpList(tester);
      final card = tester.getRect(find.byType(RowCard));
      for (var i = 0; i < 3; i++) {
        final row = tester.getSize(find.byType(ListRow).at(i));
        expect(row.height, greaterThanOrEqualTo(70));
        expect(row.width, card.width);
      }
      expect(find.byType(Divider), findsNWidgets(2));
    });

    testWidgets('a fill follows the corners of the card', (tester) async {
      await pumpList(tester);
      final rows = find.byType(ListRow);
      expect(fillOf(tester, rows.at(0)).color, colors.rowSelected);
      expect(
        fillOf(tester, rows.at(0)).borderRadius,
        const BorderRadius.vertical(top: SprintRadius.lgRadius),
      );
      expect(fillOf(tester, rows.at(1)).borderRadius, BorderRadius.zero);
      expect(
        fillOf(tester, rows.at(2)).borderRadius,
        const BorderRadius.vertical(bottom: SprintRadius.lgRadius),
      );
    });

    testWidgets('one node per row that says all of it; large text puts the '
        'note under the rest', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpList(tester);
      expect(find.bySemanticsLabel('مريم، طالب، 10:20 ص'), findsOneWidget);
      handle.dispose();
      await pumpList(tester, textScale: 2);
      expect(
        tester.getRect(find.text('10:20 ص')).top,
        greaterThanOrEqualTo(tester.getRect(find.text('طالب').first).bottom),
      );
    });
  });
}
