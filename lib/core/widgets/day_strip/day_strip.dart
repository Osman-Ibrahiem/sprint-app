import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:sprint/core/adaptive/adaptive_haptics.dart';
import 'package:sprint/core/adaptive/adaptive_pressable.dart';
import 'package:sprint/core/adaptive/adaptive_traits.dart';
import 'package:sprint/core/l10n/sprint_format.dart';
import 'package:sprint/core/l10n/sprint_icon.dart';
import 'package:sprint/core/tokens/context_extensions.dart';
import 'package:sprint/core/tokens/sprint_extras.dart';
import 'package:sprint/core/tokens/sprint_radius.g.dart';
import 'package:sprint/core/tokens/sprint_size.g.dart';
import 'package:sprint/core/tokens/sprint_spacing.g.dart';
import 'package:sprint/core/tokens/sprint_text.g.dart';
import 'package:sprint/core/widgets/day_strip/day_strip_day.dart';
import 'package:sprint/l10n/gen/app_localizations.dart';

/// The booking window as a strip of days (DayStrip README, FR-028 – FR-031).
class DayStrip extends StatefulWidget {
  const DayStrip({
    required this.days,
    required this.today,
    required this.onSelected,
    this.selected,
    this.lockedDays = 0,
    super.key,
  }) : assert(days.length > 0),
       assert(lockedDays >= 0);

  final List<DayStripDay> days;
  final DateTime today;
  final DateTime? selected;
  final ValueChanged<DayStripDay> onSelected;

  /// How many of the days after the window to show, not open yet, under a line
  /// that says how far ahead booking goes.
  final int lockedDays;

  static const lockedKey = ValueKey<String>('day-strip-locked');

  /// One day's whole item (its tail when selected), its circle and its name.
  static ValueKey<String> itemKey(DateTime d) =>
      ValueKey<String>('day-item-${d.year}-${d.month}-${d.day}');
  static ValueKey<String> circleKey(DateTime d) =>
      ValueKey<String>('day-circle-${d.year}-${d.month}-${d.day}');
  static ValueKey<String> nameKey(DateTime d) =>
      ValueKey<String>('day-name-${d.year}-${d.month}-${d.day}');

  /// The full name when it fits on one line in the slot, minus `space-1` on
  /// each side (the capsule's padding, always kept so the name does not
  /// change when the day is selected); else the short name (decision 18 day
  /// names; compact week).
  static String fittingName({
    required String full,
    required String short,
    required double slotWidth,
    required TextStyle style,
    required TextScaler scaler,
    required TextDirection direction,
  }) {
    final painter = TextPainter(
      text: TextSpan(text: full, style: style),
      textDirection: direction,
      textScaler: scaler,
      maxLines: 1,
    )..layout();
    final fits =
        painter.width <= slotWidth - SprintSpacing.space1 * 2 &&
        !painter.didExceedMaxLines;
    painter.dispose();
    return fits ? full : short;
  }

  /// The day's circle: `day-circle` at least, growing with the date number so it stays a
  /// circle at large text.
  static double circleDiameter(TextScaler scaler) {
    final number = SprintText.number;
    final line = scaler.scale(number.fontSize!) * number.height!;
    // The number's line plus space-1 each side at large text (52 at 200%).
    return math.max(SprintSize.dayCircle, line + SprintSpacing.space1 * 2);
  }

  /// The narrowest a day may be: a 48 target, or its circle plus `space-1`
  /// each side when large text makes the circle bigger.
  static double minItemWidth(TextScaler scaler) => math.max(
    SprintExtras.dayItemMinWidth,
    circleDiameter(scaler) + SprintSpacing.space1 * 2,
  );

  /// The width the longest short name needs on one line, with the capsule's
  /// padding: "الخميس" has no shorter form, so a narrower day would break it.
  static double shortNameWidth({
    required Iterable<String> names,
    required TextStyle style,
    required TextScaler scaler,
    required TextDirection direction,
  }) {
    var widest = 0.0;
    for (final name in names) {
      final painter = TextPainter(
        text: TextSpan(text: name, style: style),
        textDirection: direction,
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      widest = math.max(widest, painter.width);
      painter.dispose();
    }
    return widest.ceilToDouble() + SprintSpacing.space1 * 2;
  }

  /// Each day's width. When all [count] days fit at [minWidth] they share the
  /// width, up to `dayItemMaxWidth` each, so they stay together on a wide
  /// window; otherwise the widest that shows k whole days and half of the
  /// next, for the largest k with (width - k·gap) / (k + 0.5) >= [minWidth].
  /// The half day says the strip scrolls (decision "18 scroll cue").
  static double itemWidthFor({
    required double availableWidth,
    required int count,
    required double minWidth,
    double gap = SprintExtras.dayStripGap,
  }) {
    if (count * minWidth + (count - 1) * gap <= availableWidth) {
      return math.min(
        (availableWidth - (count - 1) * gap) / count,
        math.max(minWidth, SprintExtras.dayItemMaxWidth),
      );
    }
    final k = ((availableWidth - minWidth / 2) / (minWidth + gap)).floor();
    if (k < 1) return minWidth;
    return (availableWidth - k * gap) / (k + 0.5);
  }

  /// One day's slot in the strip (its computed width).
  static ValueKey<String> slotKey(DateTime d) =>
      ValueKey<String>('day-slot-${d.year}-${d.month}-${d.day}');

  /// The first day with room, else the first open day, else null.
  static DayStripDay? defaultSelection(List<DayStripDay> days) {
    for (final day in days) {
      if (!day.isClosed && day.hasAvailability) return day;
    }
    for (final day in days) {
      if (!day.isClosed) return day;
    }
    return null;
  }

  @override
  State<DayStrip> createState() => _DayStripState();
}

class _DayStripState extends State<DayStrip> {
  final List<FocusNode> _nodes = [];
  final GlobalKey _selectedKey = GlobalKey();
  int _focused = 0;

  @override
  void initState() {
    super.initState();
    _syncNodes();
    WidgetsBinding.instance.addPostFrameCallback((_) => _revealSelected());
  }

  @override
  void didUpdateWidget(DayStrip oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncNodes();
    if (oldWidget.selected != widget.selected) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _revealSelected());
    }
  }

  void _syncNodes() {
    while (_nodes.length < widget.days.length) {
      final index = _nodes.length;
      _nodes.add(
        FocusNode(debugLabel: 'day-$index')..addListener(() {
          if (_nodes[index].hasFocus) setState(() => _focused = index);
        }),
      );
    }
    assert(
      widget.days.isEmpty ||
          _asDate(widget.days.first.date) == _asDate(widget.today),
      'the first day must be today',
    );
    for (var i = 1; i < widget.days.length; i++) {
      assert(
        _asDate(widget.days[i].date)
                .difference(_asDate(widget.days[i - 1].date))
                .inDays ==
            1,
        'days must be consecutive',
      );
    }
    for (final day in widget.days) {
      assert(
        !_asDate(day.date).isBefore(_asDate(widget.today)),
        'no day before today',
      );
    }
  }

  DateTime _asDate(DateTime d) => DateTime(d.year, d.month, d.day);

  void _revealSelected() {
    final target = _selectedKey.currentContext;
    if (target == null || !mounted) return;
    final item = target.findRenderObject() as RenderBox?;
    final strip = context.findRenderObject() as RenderBox?;
    if (item == null || strip == null || !item.attached) return;
    // Only scroll when the selected day is not already whole in view, so
    // today stays at the start when it can.
    final rect = item.localToGlobal(Offset.zero) & item.size;
    final view = strip.localToGlobal(Offset.zero) & strip.size;
    final whole =
        rect.left >= view.left - 0.5 && rect.right <= view.right + 0.5;
    if (!whole) Scrollable.ensureVisible(target, alignment: 0.5);
  }

  void _moveFocus(int delta) {
    if (_nodes.isEmpty) return;
    final next = (_focused + delta) % _nodes.length;
    _nodes[(next + _nodes.length) % _nodes.length].requestFocus();
  }

  @override
  void dispose() {
    for (final n in _nodes) {
      n.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final traits = AdaptiveTraits.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final l10n = AppLocalizations.of(context);
    final format = SprintFormat.of(context);
    final chosen =
        widget.selected ?? DayStrip.defaultSelection(widget.days)?.date;

    return LayoutBuilder(
      builder: (context, constraints) {
        // Recomputed on every width change (resize, fold, unfold); the
        // selection comes from the parent, so it survives.
        final count = widget.days.length;
        final scaler = MediaQuery.textScalerOf(context);
        final minWidth = math.max(
          DayStrip.minItemWidth(scaler),
          DayStrip.shortNameWidth(
            names: [
              for (final day in widget.days)
                _isSameDay(day.date, widget.today)
                    ? l10n.dayTodayShort
                    : format.dayName(day.date, short: true),
              for (var i = 1; i <= widget.lockedDays; i++)
                format.dayName(_lockedDay(widget.days.last.date, i), short: true),
            ],
            style: _drawn(context, context.text.dayName),
            scaler: scaler.clamp(
              maxScaleFactor: SprintExtras.navLabelMaxTextScale,
            ),
            direction: Directionality.of(context),
          ),
        );
        // With a locked week: both weeks when they fit; else the open days,
        // and a sliver of the locked ones to say that the strip scrolls.
        final locked = widget.lockedDays;
        final width = constraints.maxWidth;
        final lockedGap = locked > 0 ? SprintExtras.dayLockedGap : 0.0;
        final allFit = (count + locked) * minWidth + lockedGap <= width;
        final openFit = count * minWidth <= width;
        final itemWidth = allFit
            ? DayStrip.itemWidthFor(
                availableWidth: width - lockedGap,
                count: count + locked,
                minWidth: minWidth,
              )
            : DayStrip.itemWidthFor(
                availableWidth: openFit && locked > 0
                    ? math.max(
                        count * minWidth,
                        width - SprintExtras.dayLockedPeek,
                      )
                    : width,
                count: count,
                minWidth: minWidth,
              );
        Widget item(int i) => _DayItem(
          key: _isSameDay(widget.days[i].date, chosen) ? _selectedKey : null,
          slotWidth: itemWidth,
          day: widget.days[i],
          today: widget.today,
          selected: _isSameDay(widget.days[i].date, chosen),
          focusNode: _nodes[i],
          onTap: widget.days[i].isClosed
              ? null
              : () {
                  AdaptiveHaptics.selection(context);
                  widget.onSelected(widget.days[i]);
                },
        );
        final row = Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < count; i++)
              SizedBox(
                key: DayStrip.slotKey(widget.days[i].date),
                width: itemWidth,
                child: item(i),
              ),
            if (locked > 0) ...[
              SizedBox(width: lockedGap),
              _LockedDays(
                key: DayStrip.lockedKey,
                last: widget.days.last.date,
                count: locked,
                windowDays: count,
                itemWidth: itemWidth,
              ),
            ],
          ],
        );
        final strip = allFit || (openFit && locked == 0)
            ? Align(
                alignment: AlignmentDirectional.topStart,
                heightFactor: 1,
                child: row,
              )
            : SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: row,
              );

        return CallbackShortcuts(
          bindings: traits.keyboardFocusRing
              ? {
                  const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
                      _moveFocus(rtl ? -1 : 1),
                  const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
                      _moveFocus(rtl ? 1 : -1),
                }
              : const {},
          child: strip,
        );
      },
    );
  }

  bool _isSameDay(DateTime a, DateTime? b) =>
      b != null && a.year == b.year && a.month == b.month && a.day == b.day;
}

/// [style] as a [Text] draws it: the inherited style adds letter spacing, and
/// a name measured without it is a little too narrow and breaks.
TextStyle _drawn(BuildContext context, TextStyle style) =>
    DefaultTextStyle.of(context).style.merge(style);

/// The [i]th day after the [last] open one.
DateTime _lockedDay(DateTime last, int i) =>
    DateTime(last.year, last.month, last.day + i);

/// The days after the booking window: numbers and names on one grey panel,
/// under a lock and how far ahead booking goes. Nothing in it is pressed.
class _LockedDays extends StatelessWidget {
  const _LockedDays({
    required this.last,
    required this.count,
    required this.windowDays,
    required this.itemWidth,
    super.key,
  });

  /// The last open day; the panel starts the day after it.
  final DateTime last;
  final int count;
  final int windowDays;
  final double itemWidth;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final format = SprintFormat.of(context);
    final nameScaler = MediaQuery.textScalerOf(
      context,
    ).clamp(maxScaleFactor: SprintExtras.navLabelMaxTextScale);
    final nameStyle = context.text.dayName;

    Widget day(DateTime date) {
      final full = format.dayStripName(date);
      return SizedBox(
        width: itemWidth,
        child: Semantics(
          container: true,
          label: l10n.dayLockedSpoken(full, format.number(date.day)),
          child: ExcludeSemantics(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  format.number(date.day),
                  style: context.text.number.copyWith(color: colors.inkMuted),
                ),
                MediaQuery.withClampedTextScaling(
                  maxScaleFactor: SprintExtras.navLabelMaxTextScale,
                  child: Text(
                    DayStrip.fittingName(
                      full: full,
                      short: format.dayName(date, short: true),
                      slotWidth: itemWidth,
                      style: _drawn(context, nameStyle),
                      scaler: nameScaler,
                      direction: Directionality.of(context),
                    ),
                    textAlign: TextAlign.center,
                    style: nameStyle.copyWith(color: colors.inkMuted),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      width: itemWidth * count,
      constraints: const BoxConstraints(minHeight: SprintSize.dayHeight),
      padding: const EdgeInsetsDirectional.symmetric(
        vertical: SprintSpacing.space1,
      ),
      decoration: BoxDecoration(
        color: colors.surfaceTrack,
        borderRadius: SprintRadius.smBorder,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: SprintSpacing.space2,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SprintIcon(
                  PhosphorIconsRegular.lock,
                  size: SprintSize.iconSm,
                  color: colors.inkMuted,
                ),
                const SizedBox(width: SprintSpacing.space1),
                Flexible(
                  child: Text(
                    l10n.dayWindowLimit(windowDays),
                    style: context.text.micro.copyWith(color: colors.inkMuted),
                  ),
                ),
              ],
            ),
          ),
          Row(
            children: [
              for (var i = 1; i <= count; i++)
                day(_lockedDay(last, i)),
            ],
          ),
        ],
      ),
    );
  }
}

/// One day of the strip: a capsule with the date in a circle and the day name
/// under it (DayStrip README).
///
/// - Selected: the capsule is `selected`, the circle `on-selected` with the
///   number in `selected`.
/// - Closed: a dashed `day-ring` circle and ink-muted text; not pressed.
/// - Whether a day has places is spoken, and shown by its hours.
///
/// Large text: the number scales fully (the circle grows with it); the name's
/// scale stops at `navLabelMaxTextScale` (1.3) so the longest name
/// ("الأربعاء", "النهارده") fits whole inside the capsule.
class _DayItem extends StatelessWidget {
  const _DayItem({
    required this.slotWidth,
    required this.day,
    required this.today,
    required this.selected,
    required this.focusNode,
    required this.onTap,
    super.key,
  });

  /// The width this day gets in the strip; the name is measured against it.
  final double slotWidth;
  final DayStripDay day;
  final DateTime today;
  final bool selected;
  final FocusNode focusNode;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final format = SprintFormat.of(context);
    final isToday =
        day.date.year == today.year &&
        day.date.month == today.month &&
        day.date.day == today.day;

    final nameStyle = context.text.dayName;
    final nameScaler = MediaQuery.textScalerOf(context)
        .clamp(maxScaleFactor: SprintExtras.navLabelMaxTextScale);
    // Today: "النهارده" when it fits, else "اليوم" (compact week).
    final dayName = DayStrip.fittingName(
      full: isToday ? l10n.dayToday : format.dayStripName(day.date),
      short: isToday
          ? l10n.dayTodayShort
          : format.dayName(day.date, short: true),
      slotWidth: slotWidth,
      style: _drawn(context, nameStyle),
      scaler: nameScaler,
      direction: Directionality.of(context),
    );
    final state = day.isClosed
        ? l10n.dayClosed
        : day.hasAvailability
        ? l10n.dayHasRoom
        : l10n.dayNoRoom;
    // Screen readers always hear the full name, whatever fits on screen.
    final spoken = l10n.daySpoken(
      isToday ? l10n.dayToday : format.dayStripName(day.date),
      state,
    );

    final closed = day.isClosed;
    // A closed day is information: ink-muted, never ink-disabled (X5); the
    // dashed circle is the cue.
    final nameColor = selected ? colors.onSelected : colors.inkMuted;
    final numberColor = closed
        ? colors.inkMuted
        : selected
        ? colors.selected
        : colors.ink;

    // The circle grows with the number so it stays a circle at 200%.
    final number = context.text.number;
    final diameter = DayStrip.circleDiameter(MediaQuery.textScalerOf(context));

    final Widget circle = SizedBox.square(
      key: DayStrip.circleKey(day.date),
      dimension: diameter,
      child: CustomPaint(
        foregroundPainter: closed
            ? _DashedCirclePainter(
                color: colors.dayRing,
                width: SprintExtras.dayRingWidth,
              )
            : null,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: selected ? colors.onSelected : null,
            border: closed
                ? null
                : Border.all(
                    color: selected ? colors.onSelected : colors.dayRing,
                    width: SprintExtras.dayRingWidth,
                  ),
          ),
          child: Center(
            child: Text(
              format.number(day.date.day),
              style: number.copyWith(color: numberColor),
            ),
          ),
        ),
      ),
    );

    return AdaptivePressable(
      label: spoken,
      selected: selected,
      liveRegion: true,
      focusNode: focusNode,
      onTap: onTap,
      restingColor: selected ? colors.selected : null,
      pressedColor: selected ? colors.selectedPressed : colors.surfaceSunken,
      hoverColor: selected ? colors.selectedHover : colors.surfaceSunken,
      borderRadius: SprintRadius.fullBorder,
      builder: (context, _) => Container(
        key: DayStrip.itemKey(day.date),
        constraints: const BoxConstraints(
          minWidth: SprintSize.dayWidth,
          minHeight: SprintSize.dayHeight,
        ),
        padding: const EdgeInsetsDirectional.only(
          start: SprintSpacing.space1,
          end: SprintSpacing.space1,
          top: SprintSpacing.space1,
          bottom: SprintSpacing.space2,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            circle,
            const SizedBox(height: SprintSpacing.space1),
            MediaQuery.withClampedTextScaling(
              maxScaleFactor: SprintExtras.navLabelMaxTextScale,
              child: Text(
                dayName,
                key: DayStrip.nameKey(day.date),
                textAlign: TextAlign.center,
                style: nameStyle.copyWith(color: nameColor),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The closed day's circle: a dashed `day-ring` outline.
class _DashedCirclePainter extends CustomPainter {
  const _DashedCirclePainter({required this.color, required this.width});

  final Color color;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = (size.shortestSide - width) / 2;
    final center = size.center(Offset.zero);
    final circumference = 2 * math.pi * radius;
    const dash = SprintSpacing.space1;
    const gap = SprintSpacing.space1;
    final count = (circumference / (dash + gap)).floor();
    final step = 2 * math.pi / count;
    final sweep = step * dash / (dash + gap);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;
    final rect = Rect.fromCircle(center: center, radius: radius);
    for (var i = 0; i < count; i++) {
      canvas.drawArc(rect, i * step, sweep, false, paint);
    }
  }

  @override
  bool shouldRepaint(_DashedCirclePainter old) =>
      old.color != color || old.width != width;
}
