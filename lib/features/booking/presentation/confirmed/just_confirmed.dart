/// Bookings that became confirmed in this session (a paid booking's payment
/// succeeded, or a free booking was created), so the confirmed screen plays
/// its success haptic then and only then (decision H7). Opening the screen
/// again, from "حجوزاتي" or a deep link, plays nothing.
abstract final class JustConfirmed {
  static final Set<String> _ids = <String>{};

  /// Called right before the app moves to the confirmed screen.
  static void mark(String bookingId) => _ids.add(bookingId);

  /// True once for a booking that was marked; false for every later open.
  static bool take(String bookingId) => _ids.remove(bookingId);
}
