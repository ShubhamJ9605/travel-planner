import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../shared/providers/shared_providers.dart';
import '../../../auth/data/datasources/auth_remote_data_source.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../../../auth/domain/repositories/auth_repository.dart';

/// Concrete implementation of [AuthRepository].
/// Bridges the data layer (Firebase) to the domain layer.
class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._dataSource);

  final AuthRemoteDataSource _dataSource;

  @override
  Stream<AppUser?> get authStateChanges =>
      _dataSource.authStateChanges.asyncMap((user) async {
        if (user == null) return null;
        try {
          final model = await _dataSource.fetchUserProfile(user.uid);
          return model.toEntity();
        } catch (_) {
          // Fallback to minimal entity from Firebase Auth object.
          return AppUser(id: user.uid, email: user.email ?? '');
        }
      });

  @override
  Future<AppUser> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async {
    try {
      final model = await _dataSource.signUp(
        email: email,
        password: password,
        displayName: displayName,
      );
      return model.toEntity();
    } on AppException {
      rethrow;
    } catch (e) {
      throw UnknownException(e.toString());
    }
  }

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final model = await _dataSource.signIn(email: email, password: password);
      return model.toEntity();
    } on AppException {
      rethrow;
    } catch (e) {
      throw UnknownException(e.toString());
    }
  }

  @override
  Future<void> signOut() => _dataSource.signOut();

  @override
  Future<void> updateDisplayName(String displayName) => _dataSource.updateDisplayName(displayName);

  @override
  Future<void> toggleSavedDestination(String destinationId, bool isSaved) => 
      _dataSource.toggleSavedDestination(destinationId, isSaved);
}

/// Riverpod provider for [AuthRepository].
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
    AuthRemoteDataSource(
      auth: ref.watch(firebaseAuthProvider),
      firestore: ref.watch(firestoreProvider),
    ),
  );
});
