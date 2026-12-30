import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sprint/app/router/routes.dart';
import 'package:sprint/app/shell/root_header.dart';
import 'package:sprint/app/shell/shell_keys.dart';
import 'package:sprint/core/providers/session_provider.dart';
import 'package:sprint/core/tokens/sprint_size.g.dart';
import 'package:sprint/core/widgets/app_navigation/app_navigation.dart';
import 'package:sprint/core/widgets/app_navigation/nav_destination.dart';
import 'package:sprint/core/window/display_feature_layout.dart';
import 'package:sprint/core/window/window_size.dart';
import 'package:sprint/l10n/gen/app_localizations.dart';

/// The app shell: the floating tab bar, or the fixed top bar of a wide web
/// window, around one shared [StatefulNavigationShell] (FR-002 – FR-006).
///
/// The shell body lives under a [GlobalKey], so a change of form (resize, fold,
/// unfold) re-parents it instead of rebuilding it. The selected branch, typed
/// text and scroll positions therefore survive (FR-005).
class AdaptiveShell extends ConsumerStatefulWidget {
  const AdaptiveShell({
    required this.navigationShell,
    required this.destinations,
    super.key,
  });

  final StatefulNavigationShell navigationShell;
  final List<ShellDestination> destinations;

  @override
  ConsumerState<AdaptiveShell> createState() => _AdaptiveShellState();
}

class _AdaptiveShellState extends ConsumerState<AdaptiveShell> {
  final _bodyKey = GlobalKey(debugLabel: 'shell-body');

  /// The last branch that is a tab. Notifications is never one, the bell opens
  /// it, so while it is open the tab the person came from stays highlighted.
  /// A direct load of `/notifications` has no earlier tab, so "الرئيسية" (the
  /// first branch) is the documented default.
  int _lastVisibleBranch = 0;

  void _rememberBranch() {
    final current = widget.navigationShell.currentIndex;
    if (widget.destinations[current].name != AppRouteNames.notifications) {
      _lastVisibleBranch = current;
    }
  }

  @override
  void initState() {
    super.initState();
    _rememberBranch();
  }

  @override
  void didUpdateWidget(AdaptiveShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    _rememberBranch();
  }

  void _select(int branch) {
    widget.navigationShell.goBranch(
      branch,
      initialLocation: branch == widget.navigationShell.currentIndex,
    );
  }

  /// The address on screen, a pushed one too.
  static String _pathOf(BuildContext context) {
    final config = GoRouter.of(context).routerDelegate.currentConfiguration;
    if (config.isEmpty) return config.uri.path;
    return switch (config.last) {
      final ImperativeRouteMatch pushed => pushed.matches.uri.path,
      _ => config.uri.path,
    };
  }

  @override
  Widget build(BuildContext context) {
    // The shell UI is built inside the layout's pane, so its size class
    // follows the pane's width when a hinge splits the screen.
    return DisplayFeatureLayout(start: Builder(builder: _buildUi));
  }

  Widget _buildUi(BuildContext context) {
    final size = WindowSize.of(context);
    final l10n = AppLocalizations.of(context);
    final signedIn = !ref.watch(currentSessionProvider).isGuest;
    final branches = [
      for (var i = 0; i < widget.destinations.length; i++)
        if (widget.destinations[i].name != AppRouteNames.notifications) i,
    ];
    final current = widget.navigationShell.currentIndex;
    final shown = branches.contains(current) ? current : _lastVisibleBranch;
    final selected = branches.indexOf(shown).clamp(0, branches.length - 1);
    final destinations = [
      for (final i in branches)
        NavDestination(
          label: widget.destinations[i].label(l10n),
          icon: widget.destinations[i].icon,
          selectedIcon: widget.destinations[i].selectedIcon,
          mirrorInRtl: widget.destinations[i].mirrorInRtl,
        ),
    ];
    final form = AppNavigation.formOf(context);
    final navigation = AppNavigation(
      destinations: destinations,
      selected: selected,
      onSelected: (v) => _select(branches[v]),
      form: form,
      trailing: signedIn ? const ShellBell() : null,
    );

    final body = KeyedSubtree(key: _bodyKey, child: widget.navigationShell);
    final Widget content = size == WindowSize.large
        ? Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: AppPaths.fillsWindow(_pathOf(context))
                    ? double.infinity
                    : SprintSize.contentMax,
              ),
              child: SizedBox.expand(key: shellContentKey, child: body),
            ),
          )
        : SizedBox.expand(key: shellContentKey, child: body);

    return switch (form) {
      // The page goes on under the floating bar. Its lists end with
      // `bottomClearance`, so the last item can be scrolled above the bar.
      NavigationForm.tabBar => Scaffold(
        extendBody: true,
        body: content,
        bottomNavigationBar:
            AppPaths.showsTabBar(_pathOf(context), compact: size.isCompact)
            ? navigation
            : null,
      ),
      NavigationForm.topBar => Scaffold(
        body: Column(
          children: [
            navigation,
            Expanded(
              child: MediaQuery.removePadding(
                context: context,
                removeTop: true,
                child: content,
              ),
            ),
          ],
        ),
      ),
    };
  }
}
