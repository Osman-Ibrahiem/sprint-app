import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sprint/core/adaptive/adaptive_traits.dart';
import 'package:sprint/core/adaptive/platform.dart';
import 'package:sprint/core/widgets/app_navigation/nav_destination.dart';
import 'package:sprint/core/widgets/app_navigation/sprint_tab_bar.dart';
import 'package:sprint/core/widgets/app_navigation/sprint_top_bar.dart';
import 'package:sprint/core/window/window_size.dart';

/// One navigation component, two forms, the same destinations in the same
/// order in both: a floating tab bar on phones and tablets, and a fixed top bar
/// on the web from the expanded class (AppNavigation README). The form follows
/// the available width, so a hinge pane gets the form for its own width.
class AppNavigation extends StatelessWidget {
  const AppNavigation({
    required this.destinations,
    required this.selected,
    required this.onSelected,
    this.form,
    this.trailing,
    super.key,
  }) : assert(destinations.length >= 2, 'navigation needs two destinations');

  final List<NavDestination> destinations;
  final int selected;
  final ValueChanged<int> onSelected;

  /// Forces a form for the gallery and the shell; null follows the window.
  final NavigationForm? form;

  /// The end of the top bar: the notification bell. The floating bar has no
  /// room for it, there it sits in the screen's own header.
  final Widget? trailing;

  static NavigationForm formFor(WindowSize size, {required bool topBar}) =>
      topBar && size.isWide ? NavigationForm.topBar : NavigationForm.tabBar;

  /// The form of the window (or hinge pane) around [context].
  static NavigationForm formOf(BuildContext context) =>
      formFor(WindowSize.of(context), topBar: usesTopBar(context));

  @override
  Widget build(BuildContext context) {
    final data = NavData(
      destinations: destinations,
      selectedIndex: selected,
      onSelect: onSelected,
    );
    final navigation = switch (form ?? formOf(context)) {
      NavigationForm.tabBar => SprintTabBar(data: data),
      NavigationForm.topBar => SprintTopBar(data: data, trailing: trailing),
    };

    final traits = AdaptiveTraits.of(context);
    if (!traits.numberShortcuts) return navigation;

    final bindings = <SingleActivator, VoidCallback>{};
    for (var i = 0; i < destinations.length && i < _numberKeys.length; i++) {
      bindings[SingleActivator(_numberKeys[i])] = () => onSelected(i);
    }
    return CallbackShortcuts(bindings: bindings, child: navigation);
  }

  static const _numberKeys = <LogicalKeyboardKey>[
    LogicalKeyboardKey.digit1,
    LogicalKeyboardKey.digit2,
    LogicalKeyboardKey.digit3,
    LogicalKeyboardKey.digit4,
    LogicalKeyboardKey.digit5,
  ];
}
