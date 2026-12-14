import 'package:clock/clock.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/misc.dart' as rp;
import 'package:flutter_test/flutter_test.dart';
import 'package:sprint/app/router/routes.dart';
import 'package:sprint/core/data/in_memory_data_layer.dart';
import 'package:sprint/core/providers/data_providers.dart';
import 'package:sprint/core/providers/session_provider.dart';
import 'package:sprint/core/seed/seed_ids.dart';
import 'package:sprint/core/time/cairo_time.dart';
import 'package:sprint/core/time/clock_provider.dart';
import 'package:sprint/features/booking/domain/booking.dart';
import 'package:sprint/features/booking/presentation/checkout/moment_placeholder.dart';
import 'package:sprint/features/booking/presentation/confirmed/just_confirmed.dart';

import '../../../helpers/pump_app.dart';

/// Decision H7: the success haptic plays when the booking has just become
/// confirmed, not each time the confirmed screen opens.
void main() {
  CairoTime.ensureInitialized();
  const medium = 'HapticFeedbackType.mediumImpact';

  testWidgets('a booking confirmed now plays success once; opening it again, '
      'from "حجوزاتي" or a deep link, plays nothing', (tester) async {
    final seedNow = CairoTime.atWallClock(2026, 11, 14, 8);
    final layer = InMemoryDataLayer.create(
      clock: Clock(() => seedNow),
      paymentDelay: Duration.zero,
    );
    final mine = layer.bookings.allBookings
        .where(
          (b) =>
              b.userId == SeedIds.bookerInternal &&
              b.status == BookingStatus.confirmed,
        )
        .take(2)
        .toList();
    expect(mine, hasLength(2));
    final (a, b) = (mine[0], mine[1]);

    final haptics = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') {
          haptics.add(call.arguments as String);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await pumpSprintApp(
      tester,
      overrides: <rp.Override>[
        dataLayerProvider.overrideWithValue(layer),
        appClockProvider.overrideWithValue(Clock(() => seedNow)),
      ],
    );
    await containerOf(tester)
        .read(sessionProvider.notifier)
        .actAs(SeedIds.bookerInternal);
    await tester.pumpAndSettle();

    Future<void> open(Booking x) async {
      routerOf(tester).go(AppPaths.bookingConfirmed(x.id));
      await tester.pumpAndSettle();
      expect(find.byType(MomentPlaceholder), findsOneWidget);
    }

    int plays() => haptics.where((h) => h == medium).length;

    // Opened from the list or a deep link: nothing.
    await open(a);
    expect(plays(), 0);

    // Confirmed just now (the payment or a free booking succeeded): once.
    JustConfirmed.mark(b.id);
    await open(b);
    expect(plays(), 1);

    // Reopened, either one: nothing more.
    await open(a);
    await open(b);
    expect(plays(), 1);
  });
}
