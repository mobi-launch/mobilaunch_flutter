import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../models/auth_user.dart';
import '../models/user_model.dart';

/// Reads and writes profiles in Firestore.
///
/// To use another backend, write a class that implements this one and return it
/// from `userRepositoryProvider`.
class UserRepository {
  /// The collections you store under `users/{uid}`. Add yours here, so they are
  /// deleted together with the account.
  static const _collections = ['plants'];

  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      FirebaseFirestore.instance.collection('users').doc(uid);

  Stream<UserModel?> watch(String uid) {
    return _doc(uid).snapshots().map((doc) {
      final data = doc.data();
      return data == null ? null : UserModel.fromMap(uid, data);
    });
  }

  /// Saves a profile the first time somebody signs in.
  Future<void> createIfMissing(AuthUser user) {
    final doc = _doc(user.uid);
    return FirebaseFirestore.instance.runTransaction((transaction) async {
      if ((await transaction.get(doc)).exists) return;
      transaction.set(doc, {
        'uid': user.uid,
        'email': user.email,
        'displayName': user.displayName,
        'photoUrl': user.photoUrl,
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
  }

  /// Changes the values you pass and leaves the others as they are.
  Future<void> update(String uid, {String? displayName, String? photoUrl}) {
    return _doc(uid)
        .update({'displayName': ?displayName, 'photoUrl': ?photoUrl});
  }

  /// Deletes everything that is stored about a person.
  Future<void> delete(String uid) async {
    await _deleteFiles(uid);
    for (final name in _collections) {
      await _deleteCollection(_doc(uid).collection(name));
    }
    await _doc(uid).delete();
  }

  Future<void> _deleteCollection(CollectionReference collection) async {
    while (true) {
      final page = await collection.limit(100).get();
      if (page.docs.isEmpty) return;
      for (final doc in page.docs) {
        await doc.reference.delete();
      }
    }
  }

  /// Deletes the files in `users/{uid}` in Firebase Storage.
  Future<void> _deleteFiles(String uid) async {
    try {
      final files = await FirebaseStorage.instance.ref('users/$uid').listAll();
      for (final file in files.items) {
        await file.delete();
      }
    } on FirebaseException catch (error) {
      // There are no files if the project doesn't use Storage.
      const missing = ['no-bucket', 'bucket-not-found', 'object-not-found'];
      if (!missing.contains(error.code)) rethrow;
    }
  }
}
