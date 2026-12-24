import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:sprint/core/adaptive/adaptive_pressable.dart';
import 'package:sprint/core/adaptive/adaptive_traits.dart';
import 'package:sprint/core/l10n/sprint_icon.dart';
import 'package:sprint/core/tokens/context_extensions.dart';
import 'package:sprint/core/tokens/sprint_extras.dart';
import 'package:sprint/core/tokens/sprint_radius.g.dart';
import 'package:sprint/core/tokens/sprint_size.g.dart';
import 'package:sprint/core/tokens/sprint_spacing.g.dart';
import 'package:sprint/l10n/gen/app_localizations.dart';

/// A content sheet (Figma `Sheet` 460:38190, decision X16): a `surface-raised`
/// panel with `radius-xl` top corners and `shadow-sheet`, a grabber (36 by 5
/// on iOS, 32 by 4 on Android), a header with the title and a 48 close
/// button. Opened by [showSprintPanel] at the medium detent, draggable to the
/// large one. The platform action sheet stays `AdaptiveSheet`.
class SprintSheet extends StatelessWidget {
  const SprintSheet({
    required this.title,
    required this.child,
    this.scrollController,
    super.key,
  });

  final String title;
  final Widget child;

  /// The detent sheet's controller, so the content drags with the panel.
  final ScrollController? scrollController;

  static const panelKey = ValueKey<String>('sprint-sheet');
  static const grabberKey = ValueKey<String>('sprint-sheet-grabber');
  static const closeKey = ValueKey<String>('sprint-sheet-close');

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context);
    final apple = AdaptiveTraits.of(context).appleGrabber;
    return Container(
      key: panelKey,
      decoration: BoxDecoration(
        color: colors.surfaceRaised,
        borderRadius: const BorderRadius.vertical(top: SprintRadius.xlRadius),
        boxShadow: colors.shadowSheet,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              const SizedBox(height: SprintSpacing.space2),
              Container(
                key: grabberKey,
                width: apple
                    ? SprintExtras.sheetGrabberAppleWidth
                    : SprintExtras.sheetGrabberAndroidWidth,
                height: apple
                    ? SprintExtras.sheetGrabberAppleHeight
                    : SprintExtras.sheetGrabberAndroidHeight,
                decoration: BoxDecoration(
                  color: colors.controlBorder,
                  borderRadius: SprintRadius.fullBorder,
                ),
              ),
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: SprintSpacing.space5,
                  end: SprintSpacing.space2,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          title,
                          style: context.text.title.copyWith(color: colors.ink),
                        ),
                      ),
                    ),
                    AdaptivePressable(
                      key: closeKey,
                      label: l10n.commonClose,
                      onTap: () => Navigator.of(context).maybePop(),
                      hoverColor: colors.surfaceSunken,
                      pressedColor: colors.surfaceSunken,
                      borderRadius: SprintRadius.fullBorder,
                      builder: (context, _) => SizedBox.square(
                        dimension: SprintSize.controlHeight,
                        child: Center(
                          child: SprintIcon(
                            PhosphorIconsRegular.x,
                            size: SprintSize.iconLg,
                            color: colors.ink,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: PrimaryScrollController(
                  controller: scrollController ?? ScrollController(),
                  child: child,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Opens a [SprintSheet] at the medium detent; dragging up reaches the large
/// one, dragging down or Esc, the close button or a tap outside closes it.
/// [builder] gets the scroll controller to give its list.
Future<T?> showSprintPanel<T>({
  required BuildContext context,
  required String title,
  required Widget Function(BuildContext context, ScrollController controller)
  builder,
}) {
  return showModalBottomSheet<T>(
    context: context,
    // Over the tab bar too: a tab must not work under a sheet.
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    elevation: 0,
    useSafeArea: true,
    builder: (ctx) => CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            Navigator.of(ctx).maybePop(),
      },
      child: Focus(
        autofocus: true,
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: SprintExtras.sheetMediumDetent,
          minChildSize: SprintExtras.sheetMinDetent,
          maxChildSize: SprintExtras.sheetLargeDetent,
          snap: true,
          snapSizes: const [SprintExtras.sheetMediumDetent],
          builder: (context, controller) => SprintSheet(
            title: title,
            scrollController: controller,
            child: builder(context, controller),
          ),
        ),
      ),
    ),
  );
}
