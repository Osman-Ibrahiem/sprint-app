import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:sprint/core/adaptive/adaptive_back_button.dart';
import 'package:sprint/core/adaptive/platform.dart';
import 'package:sprint/core/tokens/context_extensions.dart';
import 'package:sprint/core/tokens/sprint_blur.g.dart';
import 'package:sprint/core/tokens/sprint_extras.dart';
import 'package:sprint/core/tokens/sprint_text.g.dart';

/// App bar that follows the platform (FR-019): centred title and chevron back
/// on Apple, start-aligned title and arrow back elsewhere. The back button
/// shows only when the route can pop.
///
/// For a large title on top-level screens use [AdaptiveSliverAppBar].
class AdaptiveAppBar extends StatelessWidget implements PreferredSizeWidget {
  const AdaptiveAppBar({
    required this.title,
    this.leading,
    this.actions = const [],
    super.key,
  });

  final String title;
  final Widget? leading;
  final List<Widget> actions;

  @override
  Size get preferredSize => Size.fromHeight(
    adaptiveStyleOfHost() == AdaptiveStyle.apple
        ? kMinInteractiveDimensionCupertino
        : kToolbarHeight,
  );

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final canPop = ModalRoute.of(context)?.canPop ?? false;

    if (adaptiveStyleOf(context) == AdaptiveStyle.apple) {
      // The same back button on every screen: the bar's own one is blue, sits
      // nearer the edge and adds a second, unnamed button for screen readers.
      final back =
          leading ??
          (canPop
              ? AdaptiveBackButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                )
              : null);
      return _AppleBar(
        bar: CupertinoNavigationBar(
          middle: Text(title),
          leading: back,
          automaticallyImplyLeading: false,
          // The bar moves with its page; two bars can share a wide window.
          transitionBetweenRoutes: false,
          // The bar would read its transparent colour as dark and turn the
          // clock and battery white on our white surface.
          brightness: Theme.of(context).brightness,
          trailing: actions.isEmpty
              ? null
              : Row(mainAxisSize: MainAxisSize.min, children: actions),
          // The surface and the blur are drawn by [_AppleBar].
          backgroundColor: Colors.transparent,
          enableBackgroundFilterBlur: false,
          border: null,
        ),
      );
    }
    return AppBar(
      title: Text(title, style: SprintText.dialogTitle.copyWith(color: colors.ink)),
      centerTitle: false,
      leading: leading,
      automaticallyImplyLeading: leading == null,
      actions: actions,
    );
  }
}

/// Sliver version: a large collapsing title on Apple platforms when
/// [largeTitle] is set, a plain pinned bar elsewhere.
class AdaptiveSliverAppBar extends StatelessWidget {
  const AdaptiveSliverAppBar({
    required this.title,
    this.largeTitle = false,
    this.leading,
    this.actions = const [],
    super.key,
  });

  final String title;
  final bool largeTitle;
  final Widget? leading;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final canPop = ModalRoute.of(context)?.canPop ?? false;

    if (adaptiveStyleOf(context) == AdaptiveStyle.apple) {
      final trailing = actions.isEmpty
          ? null
          : Row(mainAxisSize: MainAxisSize.min, children: actions);
      if (largeTitle) {
        return CupertinoSliverNavigationBar(
          largeTitle: Text(title),
          leading: leading,
          automaticallyImplyLeading: leading == null && canPop,
          trailing: trailing,
          backgroundColor: colors.surface,
          border: Border(bottom: BorderSide(color: colors.line)),
        );
      }
      return SliverPersistentHeader(
        pinned: true,
        delegate: _FixedBarDelegate(
          AdaptiveAppBar(title: title, leading: leading, actions: actions),
        ),
      );
    }
    return SliverAppBar(
      pinned: true,
      title: Text(title, style: SprintText.dialogTitle.copyWith(color: colors.ink)),
      centerTitle: false,
      leading: leading,
      automaticallyImplyLeading: leading == null,
      actions: actions,
    );
  }
}

class _FixedBarDelegate extends SliverPersistentHeaderDelegate {
  _FixedBarDelegate(this.bar);
  final AdaptiveAppBar bar;

  @override
  double get minExtent => bar.preferredSize.height;
  @override
  double get maxExtent => bar.preferredSize.height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) => bar;

  @override
  bool shouldRebuild(_FixedBarDelegate oldDelegate) => oldDelegate.bar != bar;
}

/// The iOS bar (decision H9): `surface` translucent over a `blur-bar` blur,
/// like the tab bar, with no hairline at rest and a hairline once content
/// scrolls under it. Opaque `surface` under Increase Contrast (H1).
class _AppleBar extends StatefulWidget {
  const _AppleBar({required this.bar});

  final Widget bar;

  @override
  State<_AppleBar> createState() => _AppleBarState();
}

class _AppleBarState extends State<_AppleBar> {
  bool _scrolled = false;
  ScrollNotificationObserverState? _observer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _observer?.removeListener(_onScroll);
    _observer = ScrollNotificationObserver.maybeOf(context)
      ?..addListener(_onScroll);
  }

  void _onScroll(ScrollNotification n) {
    if (n.metrics.axis != Axis.vertical) return;
    final scrolled = n.metrics.pixels > 0.5;
    if (scrolled != _scrolled) setState(() => _scrolled = scrolled);
  }

  @override
  void dispose() {
    _observer?.removeListener(_onScroll);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final opaque = MediaQuery.highContrastOf(context);
    final decorated = DecoratedBox(
      decoration: BoxDecoration(
        color: opaque
            ? colors.surface
            : colors.surface.withValues(
                alpha: SprintExtras.tabBarTranslucentAlpha,
              ),
        border: _scrolled || opaque
            ? Border(bottom: BorderSide(color: colors.line))
            : null,
      ),
      child: widget.bar,
    );
    if (opaque) return decorated;
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: SprintBlur.barSigma,
          sigmaY: SprintBlur.barSigma,
        ),
        child: decorated,
      ),
    );
  }
}
