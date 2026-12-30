import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sprint/app/router/routes.dart';
import 'package:sprint/core/providers/session_provider.dart';
import 'package:sprint/core/tokens/sprint_spacing.g.dart';
import 'package:sprint/core/widgets/app_navigation/app_navigation.dart';
import 'package:sprint/core/widgets/app_navigation/nav_destination.dart';
import 'package:sprint/core/widgets/notification_bell/notification_bell.dart';
import 'package:sprint/features/notifications/presentation/providers/notification_providers.dart';

/// The header of the four root screens: the title and, for a signed-in person,
/// the notification bell at the end (FR-NTF-02). On a wide web window the bell
/// is in the top bar instead, so it is never on the screen twice.
class RootHeader extends ConsumerWidget {
  const RootHeader({required this.title, super.key});

  /// Usually a `Text` in the screen's title style.
  final Widget title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final signedIn = !ref.watch(currentSessionProvider).isGuest;
    final showBell =
        signedIn && AppNavigation.formOf(context) == NavigationForm.tabBar;
    return Row(
      children: [
        Expanded(child: Semantics(header: true, child: title)),
        if (showBell) ...[
          const SizedBox(width: SprintSpacing.space3),
          const ShellBell(),
        ],
      ],
    );
  }
}

/// The bell with the unread count, which opens the notifications. While the
/// count loads it shows no badge.
class ShellBell extends ConsumerWidget {
  const ShellBell({super.key});

  static const bellKey = ValueKey<String>('root-header-bell');

  @override
  Widget build(BuildContext context, WidgetRef ref) => NotificationBell(
    key: bellKey,
    unread: ref.watch(unreadCountProvider),
    onTap: () => context.go(AppPaths.notifications),
  );
}
