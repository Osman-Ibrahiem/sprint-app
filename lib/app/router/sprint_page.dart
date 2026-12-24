import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sprint/core/adaptive/platform.dart';
import 'package:sprint/core/window/window_size.dart';

/// The page of every route: the platform's own transition and back gesture on
/// iOS and Android, no transition on the web and desktop (`adaptive.md`).
///
/// go_router picks a page by looking for its own `MaterialApp`, which since
/// version 18 comes from another package than ours; it then finds none and
/// gives every route a page with no transition and no swipe back. So the
/// routes name their page themselves.
class SprintPage<T> extends Page<T> {
  const SprintPage({
    required this.child,
    this.besideList = false,
    super.key,
    super.name,
    super.arguments,
    super.restorationId,
  });

  /// The page of a route, with go_router's own key and name.
  factory SprintPage.of(
    GoRouterState state, {
    required Widget child,
    bool besideList = false,
  }) => SprintPage<T>(
    key: state.pageKey,
    name: state.name ?? state.path,
    arguments: <String, String>{
      ...state.pathParameters,
      ...state.uri.queryParameters,
    },
    restorationId: state.pageKey.value,
    besideList: besideList,
    child: child,
  );

  final Widget child;

  /// From the medium class up this page shows its list too, beside the
  /// details. Sliding it in would move the list that is already on screen, so
  /// it appears in place there and slides only on compact.
  final bool besideList;

  @override
  Route<T> createRoute(BuildContext context) => _SprintPageRoute<T>(page: this);
}

/// One route class for every case: a page that changed its type on a fold or a
/// rotation would be rebuilt and lose its state.
class _SprintPageRoute<T> extends PageRoute<T>
    with MaterialRouteTransitionMixin<T> {
  _SprintPageRoute({required SprintPage<T> page}) : super(settings: page);

  SprintPage<T> get _page => settings as SprintPage<T>;

  bool _animates(BuildContext context) =>
      hasPageTransitions(context) &&
      (!_page.besideList || WindowSize.of(context).isCompact);

  bool get _animatesNow => navigator != null && _animates(navigator!.context);

  @override
  Widget buildContent(BuildContext context) => _page.child;

  @override
  bool get maintainState => true;

  @override
  Duration get transitionDuration =>
      _animatesNow ? super.transitionDuration : Duration.zero;

  @override
  Duration get reverseTransitionDuration =>
      _animatesNow ? super.reverseTransitionDuration : Duration.zero;

  @override
  DelegatedTransitionBuilder? get delegatedTransition =>
      _animatesNow ? super.delegatedTransition : null;

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => _animates(context)
      ? super.buildTransitions(context, animation, secondaryAnimation, child)
      : child;

  @override
  String get debugLabel => '${super.debugLabel}(${_page.name})';
}

/// A [GoRoute] whose page is a [SprintPage].
class SprintRoute extends GoRoute {
  SprintRoute({
    required super.path,
    required Widget Function(BuildContext, GoRouterState) builder,
    super.name,
    super.routes,
    super.redirect,
    bool besideList = false,
  }) : super(
         pageBuilder: (context, state) => SprintPage<Object?>.of(
           state,
           besideList: besideList,
           // Built inside the page, so a resize or a fold rebuilds it.
           child: Builder(builder: (context) => builder(context, state)),
         ),
       );
}
