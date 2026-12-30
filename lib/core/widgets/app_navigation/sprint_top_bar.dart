import 'package:flutter/material.dart';
import 'package:sprint/core/adaptive/adaptive_pressable.dart';
import 'package:sprint/core/tokens/context_extensions.dart';
import 'package:sprint/core/tokens/sprint_extras.dart';
import 'package:sprint/core/tokens/sprint_radius.g.dart';
import 'package:sprint/core/tokens/sprint_size.g.dart';
import 'package:sprint/core/tokens/sprint_spacing.g.dart';
import 'package:sprint/core/tokens/sprint_stroke.g.dart';
import 'package:sprint/core/widgets/app_navigation/nav_destination.dart';
import 'package:sprint/core/widgets/app_navigation/sprint_tab_bar.dart';
import 'package:sprint/core/widgets/sprint_logo/sprint_logo.dart';
import 'package:sprint/l10n/gen/app_localizations.dart';

/// The fixed bar at the top of a wide web window: the logo, the destinations
/// as words, and the bell at the end. It spans the window, and what is in it
/// lines up with the content under it.
class SprintTopBar extends StatelessWidget {
  const SprintTopBar({required this.data, this.trailing, super.key});

  final NavData data;
  final Widget? trailing;

  static const logoKey = ValueKey<String>('top-bar-logo');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;

    final logo = AdaptivePressable(
      key: logoKey,
      label: [
        l10n.logoLabel,
        data.destinations.first.label,
      ].join(l10n.catalogueListSeparator),
      onTap: () => data.onSelect(0),
      hoverColor: colors.navActive,
      pressedColor: colors.navActive,
      borderRadius: SprintRadius.smBorder,
      builder: (context, _) => Row(
        mainAxisSize: MainAxisSize.min,
        spacing: SprintSpacing.space2,
        children: [
          const SprintLogo(
            variant: LogoVariant.tilePrimary,
            size: SprintSize.iconTile,
          ),
          Text(l10n.logoLabel, style: context.text.headline),
        ],
      ),
    );

    return Semantics(
      container: true,
      label: l10n.navMainLabel,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: MediaQuery.highContrastOf(context)
              ? colors.surfaceRaised
              : colors.headerSurface,
          border: Border(
            bottom: BorderSide(color: colors.line, width: SprintStroke.hairline),
          ),
        ),
        child: SafeArea(
          bottom: false,
          // The words stop growing with the tab bar's.
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: SprintExtras.navLabelMaxTextScale,
            child: SizedBox(
              height: SprintSize.headerHeight,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: SprintSize.contentMax,
                  ),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: SprintSpacing.space4,
                    ),
                    child: Row(
                      children: [
                        logo,
                        const SizedBox(width: SprintSpacing.space6),
                        Expanded(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            // The focus ring stands outside the item.
                            clipBehavior: Clip.none,
                            child: Row(
                              children: [
                                for (
                                  var i = 0;
                                  i < data.destinations.length;
                                  i++
                                )
                                  _TopItem(
                                    destination: data.destinations[i],
                                    selected: i == data.selectedIndex,
                                    onTap: () => data.onSelect(i),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        ?trailing,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TopItem extends StatelessWidget {
  const _TopItem({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final NavDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AdaptivePressable(
      label: SprintTabBar.spokenLabel(destination, AppLocalizations.of(context)),
      selected: selected,
      liveRegion: destination.hasBadge,
      onTap: onTap,
      hoverColor: colors.navActive,
      pressedColor: colors.navActive,
      borderRadius: SprintRadius.fullBorder,
      builder: (context, _) => Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: SprintSpacing.space4,
          vertical: SprintSpacing.space2,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: SprintSpacing.space1,
          children: [
            // Heavier as well as orange: the open one is not colour alone.
            Text(
              destination.label,
              style: selected
                  ? context.text.headline.copyWith(color: colors.primaryInk)
                  : context.text.number.copyWith(color: colors.ink),
            ),
            if (destination.hasBadge)
              NavigationBadge(count: destination.badgeCount!),
          ],
        ),
      ),
    );
  }
}
