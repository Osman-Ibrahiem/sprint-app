import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sprint/core/adaptive/adaptive_switch.dart';
import 'package:sprint/core/splash/splash_policy.dart';
import 'package:sprint/core/storage/preferences_provider.dart';
import 'package:sprint/core/tokens/context_extensions.dart';
import 'package:sprint/l10n/gen/app_localizations.dart';

/// "إظهار السبلاتش دائمًا": the demo switch of decision H3. On, the full
/// splash shows on every launch, so the recorded defense video keeps it.
class SplashSwitch extends ConsumerStatefulWidget {
  const SplashSwitch({super.key});

  static const switchKey = ValueKey<String>('demo-splash-switch');

  @override
  ConsumerState<SplashSwitch> createState() => _SplashSwitchState();
}

class _SplashSwitchState extends ConsumerState<SplashSwitch> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final prefs = ref.watch(preferencesProvider);
    return Row(
      children: [
        Expanded(child: Text(l10n.demoAlwaysSplash, style: context.text.body)),
        AdaptiveSwitch(
          key: SplashSwitch.switchKey,
          value: SplashPolicy.always(prefs),
          semanticLabel: l10n.demoAlwaysSplash,
          // The build flag wins and cannot be switched off here.
          onChanged: SplashPolicy.buildAlways
              ? null
              : (v) async {
                  await SplashPolicy.setAlways(prefs, v);
                  if (mounted) setState(() {});
                },
        ),
      ],
    );
  }
}
