import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// For a screen that is finished once the person leaves it for another tab.
///
/// Every tab keeps its own stack, so tapping the tab again would bring the
/// finished screen back. On compact the payment screens have no tab bar, so
/// that is a dead end: after [leaveTab] the tab starts again from a live
/// screen instead.
mixin TabReset<T extends StatefulWidget> on State<T> {
  String? _resetTo;
  bool _shown = true;

  /// Goes to [location] in another tab; when the person comes back to this
  /// one it opens [resetTo].
  void leaveTab(String location, {required String resetTo}) {
    _resetTo = resetTo;
    context.go(location);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The shell mutes the tickers of the tabs that are not on screen.
    final shown = TickerMode.valuesOf(context).enabled;
    final cameBack = shown && !_shown;
    _shown = shown;
    final to = _resetTo;
    if (!cameBack || to == null) return;
    _resetTo = null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // Opening another screen of this tab (a booking from Home) also brings
      // the tab back, while this screen is on its way out: leave that alone.
      if (ModalRoute.of(context)?.isCurrent ?? true) context.go(to);
    });
  }
}
