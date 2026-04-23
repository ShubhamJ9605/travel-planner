/// Centralised Firestore collection and document path constants.
/// Use these instead of raw strings to avoid typos and ease refactoring.
class FirestorePaths {
  FirestorePaths._();

  // ── Top-level Collections ─────────────────────────────────────────────────
  static const String users = 'users';
  static const String destinations = 'destinations';
  static const String packages = 'packages';
  static const String bookings = 'bookings';

  // ── Document Paths ────────────────────────────────────────────────────────
  static String userDoc(String userId) => '$users/$userId';
  static String destinationDoc(String id) => '$destinations/$id';
  static String packageDoc(String id) => '$packages/$id';
  static String bookingDoc(String id) => '$bookings/$id';

  // ── Sub-Collections ───────────────────────────────────────────────────────
  static String reviews(String destinationId) =>
      '$destinations/$destinationId/reviews';

  static String reviewDoc(String destinationId, String reviewId) =>
      '$destinations/$destinationId/reviews/$reviewId';

  static String notifications(String userId) =>
      '$users/$userId/notifications';
}
