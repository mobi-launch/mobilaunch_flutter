import 'package:firebase_core/firebase_core.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../services/firebase_service.dart';

/// True if the person closed the sign-in window themself. That is not an
/// error, so don't show a message.
bool isSignInCancelled(Object error) => switch (error) {
  GoogleSignInException(:final code) =>
    code == GoogleSignInExceptionCode.canceled,
  FirebaseException(:final code) =>
    code == 'canceled' || code == 'web-context-canceled',
  _ => false,
};

/// What to tell people when a call to `authProvider` fails.
String authErrorMessage(Object error) {
  if (isFirebaseMissing(error)) return firebaseMissingMessage;
  return switch (error is FirebaseException ? error.code : null) {
    'invalid-credential' ||
    'wrong-password' ||
    'user-not-found' => 'The email or the password is wrong.',
    'email-already-in-use' => 'There is already an account with this email.',
    'account-exists-with-different-credential' =>
      'You already have an account with this email. Sign in the way you did '
          'before.',
    'weak-password' => 'Choose a longer password.',
    'invalid-email' => 'Check the email address.',
    'user-disabled' => 'This account has been turned off.',
    'too-many-requests' => 'Wait a while and try again.',
    'network-request-failed' ||
    'unavailable' => 'Check your connection and try again.',
    'operation-not-allowed' =>
      'This way to sign in is not turned on in the Firebase console.',
    _ => 'Something went wrong. Try again.',
  };
}
