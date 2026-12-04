import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// The web client ID from your Firebase project (session 33's most common mistake).
/// The Auth emulator accepts fake Google accounts, so any value works locally.
const webClientId = String.fromEnvironment('WEB_CLIENT_ID', defaultValue: 'demo');

/// Google sign-in returns a Google ID token; we swap it for a Firebase credential.
Future<AuthCredential?> googleCredential() async {
  final google = GoogleSignIn.instance;
  await google.initialize(serverClientId: webClientId);
  try {
    final account = await google.authenticate();
    return GoogleAuthProvider.credential(idToken: account.authentication.idToken);
  } on GoogleSignInException catch (e) {
    if (e.code == GoogleSignInExceptionCode.canceled) return null; // not an error
    rethrow;
  }
}