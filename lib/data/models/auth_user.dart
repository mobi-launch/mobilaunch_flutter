import 'package:firebase_auth/firebase_auth.dart';

/// The person who is signed in. Their profile is a [UserModel].
class AuthUser {
  const AuthUser({
    required this.uid,
    this.email,
    this.displayName,
    this.photoUrl,
    this.providers = const [],
  });

  AuthUser.fromFirebase(User user)
    : uid = user.uid,
      email = user.email,
      displayName = user.displayName,
      photoUrl = user.photoURL,
      providers = [for (final info in user.providerData) info.providerId];

  final String uid;

  /// Null if the person didn't share an email address.
  final String? email;
  final String? displayName;
  final String? photoUrl;

  /// How they can sign in, such as `password`, `google.com` and `apple.com`.
  final List<String> providers;

  bool get usesApple => providers.contains('apple.com');
  bool get usesGoogle => providers.contains('google.com');
  bool get usesPassword => !usesApple && !usesGoogle;
}
