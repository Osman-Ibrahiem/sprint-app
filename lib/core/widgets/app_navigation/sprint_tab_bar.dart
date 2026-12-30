import 'package:flutter/material.dart';
import 'package:sprint/core/adaptive/adaptive_bar_surface.dart';
import 'package:sprint/core/adaptive/adaptive_haptics.dart';
import 'package:sprint/core/adaptive/adaptive_pressable.dart';
import 'package:sprint/core/adaptive/adaptive_sheet.dart';
import 'package:sprint/core/adaptive/adaptive_traits.dart';
import 'package:sprint/core/l10n/directional_icon.dart';
import 'package:sprint/core/tokens/context_extensions.dart';
import 'package:sprint/core/tokens/sprint_extras.dart';
import 'package:sprint/core/tokens/sprint_radius.g.dart';
import 'package:sprint/core/tokens/sprint_size.g.dart';
import 'package:sprint/core/tokens/sprint_spacing.g.dart';
import 'package:sprint/core/widgets/app_navigation/nav_destination.dart';
import 'package:sprint/core/widgets/toast/sticky_bottom_bar.dart';
import 'package:sprint/l10n/gen/app_localizations.dart';
import 'package:sprint/core/l10n/sprint_icon.dart';

/// Bottom tab bar for compact windows. Solid `surface` on Android and the web,
/// translucent with a blur on Apple platforms (adaptive.md). It extends behind
/// the bottom safe area while its items stay inside it.
class SprintTabBar extends StatelessWidget {
  const SprintTabBar({required this.data, super.key});

  final NavData data;

  /// At most five items; a sixth onward becomes four plus "المزيد".
  static const maxVisible = 5;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final overflow = data.destinations.length > maxVisible;

    final bar = AdaptiveBarSurface(
      border: BorderDirectional(top: BorderSide(color: colors.line)),
      child: SafeArea(
        top: false,
        // Labels stay visible at every text size; their scale stops at
        // `navLabelMaxTextScale` and the icons keep their size, so the bar
        // grows a little at most (decision T2 of refactor 000).
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: SprintExtras.navLabelMaxTextScale,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: SprintSize.tabbarHeight,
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
                    child: _MoreItem(onTap: () => _openMore(context, l10n)),
                  ),
              ],
            ),
          ),
        ),
      ),
    );

    return StickyBottomBar(
      child: Semantics(container: true, label: l10n.navMainLabel, child: bar),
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
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final traits = AdaptiveTraits.of(context);
    final color = selected ? colors.primaryInk : colors.inkMuted;

    return AdaptivePressable(
      label: SprintTabBar.spokenLabel(destination, l10n),
      selected: selected,
      liveRegion: destination.hasBadge,
      onTap: () {
        AdaptiveHaptics.selection(context);
        onTap();
      },
      restingColor: Colors.transparent,
      hoverColor: colors.surfaceSunken,
      borderRadius: SprintRadius.mdBorder,
      builder: (context, state) => Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          vertical: SprintSpacing.space2,
          horizontal: SprintSpacing.space1,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: SprintSpacing.space3,
              ),
              decoration: BoxDecoration(
                color: selected && traits.tabBarPill
                    ? colors.primarySoft
                    : Colors.transparent,
                borderRadius: SprintRadius.fullBorder,
              ),
              child: NavIconWithBadge(
                icon: DirectionalIcon(
                  selected ? destination.selectedIcon : destination.icon,
                  mirror: destination.mirrorInRtl,
                  size: SprintSize.iconLg,
                  color: color,
                ),
                count: destination.badgeCount,
              ),
            ),
            const SizedBox(height: SprintSpacing.space1),
            Text(
              destination.label,
              style: context.text.micro.copyWith(color: color),
              textAlign: TextAlign.center,
              // A long label ("My bookings" in a narrow item) takes a second
              // line instead of an ellipsis (decision T1 of refactor 000).
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _MoreItem extends StatelessWidget {
  const _MoreItem({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    return AdaptivePressable(
      label: l10n.navMore,
      onTap: onTap,
      restingColor: Colors.transparent,
      hoverColor: colors.surfaceSunken,
      borderRadius: SprintRadius.mdBorder,
      builder: (context, state) => Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          vertical: SprintSpacing.space2,
          horizontal: SprintSpacing.space1,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            SprintIcon(
              Icons.more_horiz,
              size: SprintSize.iconLg,
              color: colors.inkMuted,
            ),
            const SizedBox(height: SprintSpacing.space1),
            Text(
              l10n.navMore,
              style: context.text.micro.copyWith(color: colors.inkMuted),
              // A long label ("My bookings" in a narrow item) takes a second
              // line instead of an ellipsis (decision T1 of refactor 000).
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
