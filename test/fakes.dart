import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:mobilaunch/data/models/auth_user.dart';
import 'package:mobilaunch/data/models/user_model.dart';
import 'package:mobilaunch/data/repositories/user_repository.dart';
import 'package:mobilaunch/services/ai_service.dart';
import 'package:mobilaunch/services/auth_service.dart';
import 'package:mobilaunch/services/revenuecat_service.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

const ada = AuthUser(
  uid: 'ada',
  email: 'ada@example.com',
  displayName: 'Ada',
  providers: ['password'],
);

/// Signs in without Firebase. Everything it does ends up in [log].
class FakeAuthService implements AuthService {
  FakeAuthService(this.log, {this.currentUser});

  final List<String> log;
  final _changes = StreamController<AuthUser?>.broadcast();

  @override
  AuthUser? currentUser;

  /// Thrown by the next call, if it is set.
  Object? error;

  @override
  Stream<AuthUser?> get userChanges async* {
    yield currentUser;
    yield* _changes.stream;
  }

  AuthUser? _change(String action, AuthUser? user) {
    log.add(action);
    if (error case final error?) throw error;
    currentUser = user;
    _changes.add(user);
    return user;
  }

  @override
  Future<AuthUser> signIn(String email, String password) async =>
      _change('sign in', ada)!;

  @override
  Future<AuthUser> register(
    String email,
    String password,
    String displayName,
  ) async => _change(
    'register',
    AuthUser(uid: 'new', email: email, displayName: displayName),
  )!;

  @override
  Future<AuthUser> signInWithGoogle() async => _change('google', ada)!;

  @override
  Future<AuthUser> signInWithApple() async => _change('apple', ada)!;

  @override
  Future<void> resetPassword(String email) async => log.add('reset $email');

  @override
  Future<void> signOut() async => _change('sign out', null);

  @override
  Future<String?> reauthenticate({String? password}) async {
    log.add('sign in again');
    if (error case final error?) throw error;
    return 'apple-code';
  }

  @override
  Future<void> deleteAccount({String? appleCode}) async =>
      _change('delete account with $appleCode', null);
}

/// Keeps the profiles in memory instead of in Firestore.
class FakeUserRepository implements UserRepository {
  FakeUserRepository(this.log);

  final List<String> log;
  final profiles = <String, UserModel>{};

  /// Thrown when a profile is created, if it is set.
  Object? error;

  @override
  Stream<UserModel?> watch(String uid) => Stream.value(profiles[uid]);

  @override
  Future<void> createIfMissing(AuthUser user) async {
    if (error case final error?) throw error;
    profiles.putIfAbsent(
      user.uid,
      () => UserModel(
        uid: user.uid,
        email: user.email,
        displayName: user.displayName,
      ),
    );
  }

  @override
  Future<void> update(
    String uid, {
    String? displayName,
    String? photoUrl,
  }) async {
    profiles[uid] = UserModel(
      uid: uid,
      displayName: displayName ?? profiles[uid]?.displayName,
      photoUrl: photoUrl ?? profiles[uid]?.photoUrl,
    );
  }

  @override
  Future<void> delete(String uid) async {
    log.add('delete data');
    profiles.remove(uid);
  }
}

/// A store where nothing costs money.
class FakeRevenueCatService implements RevenueCatService {
  FakeRevenueCatService({this.hasKey = true, this.hasPaid = false});

  final bool hasKey;
  bool hasPaid;
  final log = <String>[];
  final _changes = StreamController<bool>.broadcast();

  /// Thrown by the next purchase, if it is set.
  Object? error;

  @override
  Stream<bool> get proChanges => _changes.stream;

  @override
  Future<bool> start() async => hasKey;

  @override
  Future<bool> isPro() async => hasPaid;

  @override
  Future<Offering?> currentOffering() async => null;

  @override
  Future<bool> purchase(Package package) async {
    if (error case final error?) throw error;
    return hasPaid = true;
  }

  @override
  Future<bool> restore() async => hasPaid;

  @override
  Future<void> showPaywall() async => log.add('paywall');

  @override
  Future<void> logIn(String uid) async => log.add('log in $uid');

  @override
  Future<void> logOut() async => log.add('log out');
}

/// Answers with [answer], or fails if it is null.
class FakeAiService implements AiService {
  String? answer = 'Hi!';
  List<ChatMessage> received = const [];
  String? instructions;

  @override
  Future<String> reply(
    List<ChatMessage> messages, {
    required String instructions,
  }) async {
    received = messages;
    this.instructions = instructions;
    return answer ?? (throw Exception('No answer'));
  }
}

FirebaseException firebaseError(String code) =>
    FirebaseException(plugin: 'firebase_auth', code: code);
