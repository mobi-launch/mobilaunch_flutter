import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/user_model.dart';
import '../data/repositories/user_repository.dart';
import 'auth_provider.dart';

final userRepositoryProvider = Provider((ref) => UserRepository());

/// The profile of the signed-in person, or null when nobody is signed in.
final userProvider = StreamNotifierProvider<UserNotifier, UserModel?>(
  UserNotifier.new,
);

class UserNotifier extends StreamNotifier<UserModel?> {
  @override
  Stream<UserModel?> build() {
    final uid = ref.watch(authProvider.select((user) => user.value?.uid));
    if (uid == null) return Stream.value(null);
    return ref.watch(userRepositoryProvider).watch(uid);
  }

  /// Changes the values you pass and leaves the others as they are.
  Future<void> updateProfile({String? displayName, String? photoUrl}) async {
    final user = ref.read(authServiceProvider).currentUser;
    if (user == null) throw StateError('Nobody is signed in.');
    final repository = ref.read(userRepositoryProvider);
    await repository.createIfMissing(user);
    await repository.update(
      user.uid,
      displayName: displayName,
      photoUrl: photoUrl,
    );
  }
}
