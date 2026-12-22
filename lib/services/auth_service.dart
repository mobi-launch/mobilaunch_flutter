import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../data/models/auth_user.dart';
import 'firebase_service.dart';

/// Makes the calls to Firebase Auth. Screens use `authProvider` instead.
class AuthService {
  FirebaseAuth get _auth => FirebaseAuth.instance;

  late final Future<void> _googleReady = GoogleSignIn.instance.initialize();

  /// The signed-in person, or null when nobody is.
  Stream<AuthUser?> get userChanges {
    if (!isFirebaseReady) return Stream.value(null);
    return _auth.authStateChanges().map(
      (user) => user == null ? null : AuthUser.fromFirebase(user),
    );
  }

  AuthUser? get currentUser {
    final user = isFirebaseReady ? _auth.currentUser : null;
    return user == null ? null : AuthUser.fromFirebase(user);
  }

  Future<AuthUser> signIn(String email, String password) async {
    return _user(
      await _auth.signInWithEmailAndPassword(email: email, password: password),
    );
  }

  Future<AuthUser> register(
    String email,
    String password,
    String displayName,
  ) async {
    final result = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    await result.user!.updateDisplayName(displayName);
    return currentUser!;
  }

  Future<AuthUser> signInWithGoogle() async {
    return _user(await _auth.signInWithCredential(await _googleCredential()));
  }

  Future<AuthUser> signInWithApple() async {
    return _user(await _auth.signInWithProvider(_appleProvider()));
  }

  Future<void> resetPassword(String email) =>
      _auth.sendPasswordResetEmail(email: email);

  Future<void> signOut() async {
    final usesGoogle = currentUser?.usesGoogle ?? false;
    await _auth.signOut();
    if (usesGoogle) {
      await _googleReady;
      await GoogleSignIn.instance.signOut();
    }
  }

  /// Lets the person sign in again. Firebase asks for it before it deletes an
  /// account.
  ///
  /// Returns the code that [deleteAccount] needs if they use Apple.
  Future<String?> reauthenticate({String? password}) async {
    final user = _auth.currentUser!;
    final account = currentUser!;
    if (account.usesApple) {
      final result = await user.reauthenticateWithProvider(_appleProvider());
      return result.additionalUserInfo?.authorizationCode;
    }
    await user.reauthenticateWithCredential(
      account.usesGoogle
          ? await _googleCredential()
          : EmailAuthProvider.credential(
              email: user.email!,
              password: password ?? '',
            ),
    );
    return null;
  }

  Future<void> deleteAccount({String? appleCode}) async {
    if (appleCode != null) {
      try {
        await _auth.revokeTokenWithAuthorizationCode(appleCode);
      } on FirebaseAuthException catch (error) {
        // It needs the Apple key in the Firebase console. The person should
        // still be able to delete their account without it.
        debugPrint('Could not revoke the Apple token: ${error.code}');
      }
    }
    await _auth.currentUser!.delete();
  }

  Future<OAuthCredential> _googleCredential() async {
    await _googleReady;
    final account = await GoogleSignIn.instance.authenticate();
    return GoogleAuthProvider.credential(
      idToken: account.authentication.idToken,
    );
  }

  AppleAuthProvider _appleProvider() => AppleAuthProvider()
    ..addScope('email')
    ..addScope('name');

  AuthUser _user(UserCredential result) => AuthUser.fromFirebase(result.user!);
}
