import '../entities/app_user.dart';

/// Abstract contract for authentication operations.
/// The presentation and domain layers depend ONLY on this interface,
/// never on the concrete Firebase implementation.
abstract class AuthRepository {
  /// Stream that emits a new [AppUser] whenever the auth state changes.
  /// Emits null when the user signs out.
  Stream<AppUser?> get authStateChanges;

  Future<AppUser> signUp({
    required String email,
    required String password,
    required String displayName,
  });

  Future<AppUser> signIn({
    required String email,
    required String password,
  });

  Future<void> signOut();

  Future<void> updateDisplayName(String displayName);
  Future<void> toggleSavedDestination(String destinationId, bool isSaved);
}
