import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/app_constants.dart';
import '../models/app_user.dart';

/// All reads/writes of users/{uid}. Nothing else touches this collection.
class UserService {
  UserService({FirebaseFirestore? db}) : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      _db.collection(FirestorePaths.users).doc(uid);

  Stream<AppUser?> watch(String uid) => _doc(uid).snapshots().map(
        (snap) => snap.exists ? AppUser.fromMap(uid, snap.data()!) : null,
      );

  /// Creates the profile on first sign-in; leaves existing profiles untouched.
  Future<void> createIfAbsent({
    required String uid,
    required String email,
    required String name,
    required UserRole role,
  }) async {
    final ref = _doc(uid);
    final snap = await ref.get();
    if (snap.exists) return;
    await ref.set(
      AppUser(uid: uid, email: email, name: name, role: role).toMap(),
    );
  }

  Future<void> save(AppUser user) =>
      _doc(user.uid).set(user.toMap(), SetOptions(merge: true));

  Future<void> saveFcmToken(String uid, String token) =>
      _doc(uid).set({'fcmToken': token}, SetOptions(merge: true));
}
