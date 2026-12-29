import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../core/constants/app_constants.dart';
import '../models/app_user.dart';
import '../services/auth_service.dart';
import '../services/notification_service.dart';
import '../services/user_service.dart';

enum AuthStatus { loading, signedOut, signedIn }

/// Who is signed in + their profile (users/{uid}).
///
/// Q&A: "How does navigation know where to go?" -> AppRoot watches
/// [status] and [user.role]. Signing in/out simply changes this state and the
/// right screen appears (declarative navigation, no manual push/pop bugs).
class AuthProvider extends ChangeNotifier {
  AuthProvider({
    required AuthService auth,
    required UserService users,
    required NotificationService notifications,
  })  : _auth = auth,
        _users = users,
        _notifications = notifications {
    _authSub = _auth.authChanges.listen(
      _onAuthChanged,
      onError: (Object e) => debugPrint('Auth stream failed: $e'),
    );
  }

  final AuthService _auth;
  final UserService _users;
  final NotificationService _notifications;

  StreamSubscription<User?>? _authSub;
  StreamSubscription<AppUser?>? _userSub;
  StreamSubscription<String>? _tokenSub;

  AuthStatus _status = AuthStatus.loading;
  AppUser? _user;
  String? _uid;
  bool _busy = false;

  AuthStatus get status => _status;
  AppUser? get user => _user;

  /// Firebase uid (available before the profile document has loaded).
  String? get uid => _uid;
  bool get isBusy => _busy;

  void _onAuthChanged(User? firebaseUser) {
    _userSub?.cancel();
    _tokenSub?.cancel();
    _uid = firebaseUser?.uid;

    if (firebaseUser == null) {
      _user = null;
      _status = AuthStatus.signedOut;
      notifyListeners();
      return;
    }

    _userSub = _users.watch(firebaseUser.uid).listen((profile) {
      _user = profile;
      // Stay in "loading" until the profile document exists.
      _status = profile == null ? AuthStatus.loading : AuthStatus.signedIn;
      notifyListeners();
    }, onError: (Object e) {
      // Without this the app would sit on the splash screen forever.
      debugPrint('Profile stream failed: $e');
      _status = AuthStatus.signedOut;
      notifyListeners();
    });
    _registerPushToken(firebaseUser.uid);
  }

  Future<void> _registerPushToken(String uid) async {
    try {
      final token = await _notifications.getFcmToken();
      if (token != null) await _users.saveFcmToken(uid, token);
      _tokenSub = _notifications.onTokenRefresh
          .listen((t) => _users.saveFcmToken(uid, t));
    } catch (e) {
      // Push is optional; never block sign-in because of it.
      debugPrint('Push token not registered: $e');
    }
  }

  // Actions

  Future<void> signIn(String email, String password) =>
      _run(() => _auth.signInWithEmail(email, password));

  Future<void> signUp({
    required String email,
    required String password,
    required String name,
    required UserRole role,
  }) =>
      _run(() => _auth.signUpWithEmail(
          email: email, password: password, name: name, role: role));

  Future<void> signInWithGoogle({UserRole role = UserRole.student}) =>
      _run(() => _auth.signInWithGoogle(roleForNewUser: role));

  Future<void> sendPasswordReset(String email) =>
      _run(() => _auth.sendPasswordReset(email));

  Future<void> signOut() => _run(_auth.signOut);

  Future<void> updateProfile(AppUser updated) =>
      _run(() => _users.save(updated));

  /// Wraps an action with a busy flag so buttons show a spinner (feedback).
  Future<void> _run(Future<void> Function() action) async {
    _busy = true;
    notifyListeners();
    try {
      await action();
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _userSub?.cancel();
    _tokenSub?.cancel();
    super.dispose();
  }
}
