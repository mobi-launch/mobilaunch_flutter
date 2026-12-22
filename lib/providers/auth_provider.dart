import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/auth_user.dart';
import '../services/auth_service.dart';
import 'user_provider.dart';

final authServiceProvider = Provider((ref) => AuthService());

/// Who is signed in, or null when nobody is.
final authProvider = StreamNotifierProvider<AuthNotifier, AuthUser?>(
  AuthNotifier.new,
);

/// Everything a person can do with their account.
///
/// The methods throw an error when something goes wrong. `authErrorMessage`
/// turns it into a text for the screen.
class AuthNotifier extends StreamNotifier<AuthUser?> {
  AuthService get _service => ref.read(authServiceProvider);

  @override
  Stream<AuthUser?> build() {
    final service = ref.watch(authServiceProvider);
    // Somebody was signed in when the app started. Make sure that they have a
    // profile, in case it could not be saved the last time.
    if (service.currentUser case final user?) _createProfile(user);
    return service.userChanges;
  }

  Future<void> signIn(String email, String password) async =>
      _createProfile(await _service.signIn(email, password));

  Future<void> signInWithGoogle() async =>
      _createProfile(await _service.signInWithGoogle());

  Future<void> signInWithApple() async =>
      _createProfile(await _service.signInWithApple());

  Future<void> register(
    String email,
    String password,
    String displayName,
  ) async =>
      _createProfile(await _service.register(email, password, displayName));

  Future<void> resetPassword(String email) => _service.resetPassword(email);

  Future<void> signOut() => _service.signOut();

  /// Deletes the account and everything stored about the person.
  ///
  /// The order matters. The person signs in again first, because Firebase
  /// refuses otherwise. The data goes before the account, because the security
  /// rules keep the app out once the account is gone.
  Future<void> deleteAccount({String? password}) async {
    final uid = _service.currentUser!.uid;
    final appleCode = await _service.reauthenticate(password: password);
    await ref.read(userRepositoryProvider).delete(uid);
    await _service.deleteAccount(appleCode: appleCode);
  }

  Future<void> _createProfile(AuthUser user) async {
    try {
      await ref.read(userRepositoryProvider).createIfMissing(user);
    } catch (error) {
      // They are signed in, so this is not a reason to stop them.
      debugPrint('Could not save the profile: $error');
    }
  }
}
