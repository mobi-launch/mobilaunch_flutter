import 'package:cloud_firestore/cloud_firestore.dart';

/// A person's profile, stored in `users/{uid}` in Firestore.
///
/// To store something new, add it here and in [UserRepository]. People can
/// change everything in their own document, so never keep something like an
/// admin role in it.
class UserModel {
  const UserModel({
    required this.uid,
    this.email,
    this.displayName,
    this.photoUrl,
    this.createdAt,
  });

  UserModel.fromMap(this.uid, Map<String, dynamic> data)
    : email = data['email'] as String?,
      displayName = data['displayName'] as String?,
      photoUrl = data['photoUrl'] as String?,
      createdAt = (data['createdAt'] as Timestamp?)?.toDate();

  final String uid;
  final String? email;
  final String? displayName;
  final String? photoUrl;

  /// Null for a moment after sign-up, until the server has set the time.
  final DateTime? createdAt;
}
