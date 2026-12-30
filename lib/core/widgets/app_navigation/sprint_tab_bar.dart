import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:sprint/core/adaptive/adaptive_haptics.dart';
import 'package:sprint/core/adaptive/adaptive_pressable.dart';
import 'package:sprint/core/adaptive/adaptive_sheet.dart';
import 'package:sprint/core/l10n/directional_icon.dart';
import 'package:sprint/core/tokens/context_extensions.dart';
import 'package:sprint/core/tokens/sprint_blur.g.dart';
import 'package:sprint/core/tokens/sprint_extras.dart';
import 'package:sprint/core/tokens/sprint_radius.g.dart';
import 'package:sprint/core/tokens/sprint_size.g.dart';
import 'package:sprint/core/tokens/sprint_spacing.g.dart';
import 'package:sprint/core/widgets/app_navigation/nav_destination.dart';
import 'package:sprint/core/widgets/toast/sticky_bottom_bar.dart';
import 'package:sprint/core/window/window_size.dart';
import 'package:sprint/l10n/gen/app_localizations.dart';
import 'package:sprint/core/l10n/sprint_icon.dart';

/// The floating bar of phones and tablets: a capsule over the content, with
/// the page showing around it and blurred under it. On wider windows it stops
/// at `tabbar-width`, in the middle. Under Increase Contrast it is solid (H1).
class SprintTabBar extends StatelessWidget {
  const SprintTabBar({required this.data, super.key});

  final NavData data;

  /// At most five items; a sixth onward becomes four plus "المزيد".
  static const maxVisible = 5;

  static const capsuleKey = ValueKey<String>('tab-bar-capsule');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final overflow = data.destinations.length > maxVisible;
    final solid = MediaQuery.highContrastOf(context);
    final safe = MediaQuery.viewPaddingOf(context).bottom;
    final gap = WindowSize.of(context).isCompact
        ? SprintSize.tabbarBottom
        : SprintSpacing.space6;

    Widget capsule = DecoratedBox(
      key: capsuleKey,
      decoration: BoxDecoration(
        color: solid ? colors.surfaceRaised : colors.navSurface,
        borderRadius: SprintRadius.fullBorder,
        border: Border.all(color: solid ? colors.controlBorder : colors.line),
      ),
      // Labels stop growing at `tabLabelMaxTextScale` and the icons keep their
      // size, so the bar grows a little at most (decision T2).
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: SprintExtras.tabLabelMaxTextScale,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: SprintSize.tabbarHeight),
          child: Padding(
            padding: const EdgeInsetsDirectional.all(
              SprintExtras.tabBarPadding,
            ),
            child: Row(
              children: [
                for (
                  var i = 0;
                  i < (overflow ? maxVisible - 1 : data.destinations.length);
                  i++
                )
                  Expanded(
                    child: _TabItem(
                      destination: data.destinations[i],
                      selected: i == data.selectedIndex,
                      onTap: () => data.onSelect(i),
                    ),
                  ),
                if (overflow)
                  Expanded(
                    child: _MoreItem(
                      selected: data.selectedIndex >= maxVisible - 1,
                      onTap: () => _openMore(context, l10n),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );

    if (!solid) {
      capsule = ClipRRect(
        borderRadius: SprintRadius.fullBorder,
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: SprintBlur.barSigma,
            sigmaY: SprintBlur.barSigma,
          ),
          child: capsule,
        ),
      );
    }
    capsule = CustomPaint(
      painter: _CapsuleShadow(colors.shadowNav),
      child: capsule,
    );

    return StickyBottomBar(
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          start: SprintSize.tabbarInset,
          end: SprintSize.tabbarInset,
          bottom: math.max(gap, safe),
        ),
        child: Align(
          heightFactor: 1,
          alignment: Alignment.bottomCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: SprintSize.tabbarWidth),
            child: Semantics(
              container: true,
              label: l10n.navMainLabel,
              child: capsule,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openMore(BuildContext context, AppLocalizations l10n) async {
    final start = maxVisible - 1;
    final picked = await showSprintSheet<int>(
      context: context,
      title: l10n.navMore,
      cancelLabel: l10n.commonCancel,
      actions: [
        for (var i = start; i < data.destinations.length; i++)
          SprintSheetAction<int>(
            label: _spoken(data.destinations[i], l10n),
            value: i,
          ),
      ],
    );
    if (picked != null) data.onSelect(picked);
  }

  static String _spoken(NavDestination destination, AppLocalizations l10n) {
    if (!destination.hasBadge) return destination.label;
    final count = destination.badgeCount!;
    final capped = count > SprintExtras.navigationBadgeCap
        ? SprintExtras.navigationBadgeCap
        : count;
    return '${destination.label}، ${l10n.navBadgeSpoken(capped)}';
  }

  /// The title an item exposes to assistive technology and to the gallery.
  static String spokenLabel(
    NavDestination destination,
    AppLocalizations l10n,
  ) => _spoken(destination, l10n);
}

/// The bar's shadow, drawn only outside the capsule: the capsule is a little
/// transparent, so a whole shadow would show through it as grey. (A box
/// shadow with an outer blur cuts out its own offset shape instead, which
/// leaves a pale crescent under the bar.)
class _CapsuleShadow extends CustomPainter {
  const _CapsuleShadow(this.shadows);

  final List<BoxShadow> shadows;

  @override
  void paint(Canvas canvas, Size size) {
    final capsule = SprintRadius.fullBorder.toRRect(Offset.zero & size);
    for (final shadow in shadows) {
      final shape = capsule.inflate(shadow.spreadRadius).shift(shadow.offset);
      canvas
        ..save()
        ..clipPath(
          Path()
            ..fillType = PathFillType.evenOdd
            ..addRect(shape.outerRect.inflate(shadow.blurRadius * 2))
            ..addRRect(capsule),
        )
        ..drawRRect(shape, shadow.toPaint())
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_CapsuleShadow old) => old.shadows != shadows;
}

class _TabItem extends StatelessWidget {
  const _TabItem({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final NavDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => _Tab(
    label: destination.label,
    spoken: SprintTabBar.spokenLabel(
      destination,
      AppLocalizations.of(context),
    ),
    selected: selected,
    liveRegion: destination.hasBadge,
    onTap: onTap,
    icon: (color) => NavIconWithBadge(
      icon: DirectionalIcon(
        selected ? destination.selectedIcon : destination.icon,
        mirror: destination.mirrorInRtl,
        size: SprintSize.iconLg,
        color: color,
      ),
      count: destination.badgeCount,
    ),
  );
}

class _MoreItem extends StatelessWidget {
  const _MoreItem({required this.selected, required this.onTap});

  /// One of the sections behind it is open.
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label = AppLocalizations.of(context).navMore;
    return _Tab(
      label: label,
      spoken: label,
      selected: selected,
      onTap: onTap,
      icon: (color) =>
          SprintIcon(Icons.more_horiz, size: SprintSize.iconLg, color: color),
    );
  }
}

/// One item of the bar: the open one is a `nav-active` capsule.
class _Tab extends StatelessWidget {
  const _Tab({
    required this.label,
    required this.spoken,
    required this.selected,
    required this.onTap,
    required this.icon,
    this.liveRegion = false,
  });

  final String label;
  final String spoken;
  final bool selected;
  final bool liveRegion;
  final VoidCallback onTap;
  final Widget Function(Color color) icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = selected ? colors.primaryInk : colors.ink;
    return AdaptivePressable(
      label: spoken,
      selected: selected,
      liveRegion: liveRegion,
      onTap: () {
        AdaptiveHaptics.selection(context);
        onTap();
      },
      expand: true,
      restingColor: selected ? colors.navActive : Colors.transparent,
      hoverColor: colors.navActive,
      pressedColor: colors.navActive,
      borderRadius: SprintRadius.fullBorder,
      builder: (context, _) => Container(
        constraints: const BoxConstraints(
          minHeight: SprintSize.tabbarHeight - SprintExtras.tabBarPadding * 2,
        ),
        padding: const EdgeInsetsDirectional.all(SprintSpacing.space1),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            icon(color),
            Text(
              label,
              style: context.text.tabLabel.copyWith(color: color),
              textAlign: TextAlign.center,
              // A long label takes a second line instead of an ellipsis
              // (decision T1 of refactor 000).
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

/// An icon with its count badge on the icon's top end corner (decision H10:
/// the left in Arabic), so every item keeps the same width with or without a
/// badge. The badge keeps its number, never colour alone.
class NavIconWithBadge extends StatelessWidget {
  const NavIconWithBadge({required this.icon, this.count, super.key});

  final Widget icon;
  final int? count;

  static const badgeKey = ValueKey<String>('nav-icon-badge');

  @override
  Widget build(BuildContext context) {
    if (count == null || count == 0) return icon;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        icon,
        PositionedDirectional(
          key: badgeKey,
          top: -SprintSpacing.space1,
          end: -SprintSpacing.space2,
          child: NavigationBadge(count: count!),
        ),
      ],
    );
  }
}

/// The "99+" badge, in `danger` with `on-danger`.
class NavigationBadge extends StatelessWidget {
  const NavigationBadge({required this.count, super.key});

  final int count;

  static const textKey = ValueKey<String>('navigation-badge-text');

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final cap = SprintExtras.navigationBadgeCap;
    final text = count > cap ? '$cap+' : '$count';
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.badge,
        borderRadius: SprintRadius.fullBorder,
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: SprintSpacing.space1,
        ),
        child: Text(
          text,
          key: textKey,
          style: context.text.micro.copyWith(color: colors.onBadge),
        ),
      ),
    );
  }
}
