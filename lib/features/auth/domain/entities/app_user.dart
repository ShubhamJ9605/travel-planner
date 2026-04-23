import 'package:equatable/equatable.dart';

/// Pure domain entity representing an authenticated user.
/// Has no dependencies on Firebase or any external libraries.
class AppUser extends Equatable {
  const AppUser({
    required this.id,
    required this.email,
    this.displayName,
    this.photoUrl,
    this.phoneNumber,
    this.bio,
    this.savedDestinationIds = const [],
    this.preferredCurrency = 'INR',
  });

  final String id;
  final String email;
  final String? displayName;
  final String? photoUrl;
  final String? phoneNumber;
  final String? bio;
  final List<String> savedDestinationIds;
  final String preferredCurrency;

  AppUser copyWith({
    String? id,
    String? email,
    String? displayName,
    String? photoUrl,
    String? phoneNumber,
    String? bio,
    List<String>? savedDestinationIds,
    String? preferredCurrency,
  }) {
    return AppUser(
      id: id ?? this.id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      bio: bio ?? this.bio,
      savedDestinationIds: savedDestinationIds ?? this.savedDestinationIds,
      preferredCurrency: preferredCurrency ?? this.preferredCurrency,
    );
  }

  @override
  List<Object?> get props => [id, email, displayName, photoUrl];
}
