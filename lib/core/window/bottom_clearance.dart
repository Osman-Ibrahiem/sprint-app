import 'package:flutter/widgets.dart';
import 'package:sprint/core/tokens/sprint_spacing.g.dart';

/// The space a scrolling screen leaves under its last item, so that item can
/// be scrolled above whatever covers the foot of the window: the floating tab
/// bar or the home indicator.
double bottomClearance(BuildContext context) =>
    MediaQuery.paddingOf(context).bottom + SprintSpacing.space6;
