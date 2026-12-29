import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../core/constants/app_constants.dart';
import '../core/errors/app_exception.dart';
import 'user_service.dart';

/// Firebase Authentication (email/password + Google) - carried over from CSC660.
/// Also guarantees a users/{uid} profile exists after every sign-in.
class AuthService {
  AuthService({
    required UserService users,
    FirebaseAuth? auth,
    GoogleSignIn? google,
  })  : _users = users,
        _auth = auth ?? FirebaseAuth.instance,
        _google = google ?? GoogleSignIn(scopes: ['email']);

  final UserService _users;
  final FirebaseAuth _auth;
  final GoogleSignIn _google;

  Stream<User?> get authChanges => _auth.authStateChanges();

  Future<void> signInWithEmail(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    await _ensureProfile(cred.user!, UserRole.student);
  }

  Future<void> signUpWithEmail({
    required String email,
    required String password,
    required String name,
    required UserRole role,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    await cred.user!.updateDisplayName(name.trim());
    await _ensureProfile(cred.user!, role, name: name.trim());
  }

  /// [roleForNewUser] only applies if this Google account has no profile yet.
  Future<void> signInWithGoogle({
    UserRole roleForNewUser = UserRole.student,
  }) async {
    final account = await _google.signIn();
    if (account == null) {
      throw const AppException('Google sign-in was cancelled.');
    }
    final tokens = await account.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: tokens.accessToken,
      idToken: tokens.idToken,
    );
    final cred = await _auth.signInWithCredential(credential);
    await _ensureProfile(cred.user!, roleForNewUser);
  }

  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email.trim());

  Future<void> signOut() async {
    await _google.signOut();
    await _auth.signOut();
  }

  Future<void> _ensureProfile(User user, UserRole role, {String? name}) =>
      _users.createIfAbsent(
        uid: user.uid,
        email: user.email ?? '',
        name: name ?? user.displayName ?? '',
        role: role,
      );
}
