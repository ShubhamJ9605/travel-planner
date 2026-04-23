import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/app_user.dart';

/// Data Transfer Object for the Firestore `/users/{uid}` document.
/// Handles serialisation between Firestore maps and the [AppUser] domain entity.
class UserModel {
  const UserModel({
    required this.userId,
    required this.email,
    this.displayName,
    this.photoUrl,
    this.phoneNumber,
    this.bio,
    this.savedDestinationIds = const [],
    this.preferredCurrency = 'INR',
  });

  final String userId;
  final String email;
  final String? displayName;
  final String? photoUrl;
  final String? phoneNumber;
  final String? bio;
  final List<String> savedDestinationIds;
  final String preferredCurrency;

  // ── Firestore → Model ─────────────────────────────────────────────────────
  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel(
      userId: doc.id,
      email: data['email'] as String? ?? '',
      displayName: data['displayName'] as String?,
      photoUrl: data['photoUrl'] as String?,
      phoneNumber: data['phoneNumber'] as String?,
      bio: data['bio'] as String?,
      savedDestinationIds: List<String>.from(
        data['savedDestinationIds'] as List? ?? [],
      ),
      preferredCurrency: data['preferences']?['currency'] as String? ?? 'INR',
    );
  }

  // ── Model → Firestore ─────────────────────────────────────────────────────
  Map<String, dynamic> toFirestore() => {
        'userId': userId,
        'email': email,
        'displayName': displayName,
        'photoUrl': photoUrl,
        'phoneNumber': phoneNumber,
        'bio': bio,
        'savedDestinationIds': savedDestinationIds,
        'preferences': {
          'currency': preferredCurrency,
        },
        'accountStatus': 'active',
        'updatedAt': FieldValue.serverTimestamp(),
      };

  // ── Model → Domain Entity ─────────────────────────────────────────────────
  AppUser toEntity() => AppUser(
        id: userId,
        email: email,
        displayName: displayName,
        photoUrl: photoUrl,
        phoneNumber: phoneNumber,
        bio: bio,
        savedDestinationIds: savedDestinationIds,
        preferredCurrency: preferredCurrency,
      );

  // ── Domain Entity → Model ─────────────────────────────────────────────────
  factory UserModel.fromEntity(AppUser user) => UserModel(
        userId: user.id,
        email: user.email,
        displayName: user.displayName,
        photoUrl: user.photoUrl,
        phoneNumber: user.phoneNumber,
        bio: user.bio,
        savedDestinationIds: user.savedDestinationIds,
        preferredCurrency: user.preferredCurrency,
      );
}
