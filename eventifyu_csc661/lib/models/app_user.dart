import '../core/constants/app_constants.dart';
import '../core/utils/firestore_converters.dart';
import 'availability_slot.dart';

/// A signed-in person (student or organizer). Document: users/{uid}.
class AppUser {
  const AppUser({
    required this.uid,
    required this.email,
    this.name = '',
    this.role = UserRole.student,
    this.studentId = '',
    this.phone = '',
    this.faculty = '',
    this.interests = const [],
    this.preferredCategories = const [],
    this.availability = const [],
    this.profileSetupDone = false,
  });

  final String uid;
  final String email;
  final String name;
  final UserRole role;
  final String studentId;
  final String phone;
  final String faculty;

  /// Used by the Weighted Scoring Algorithm.
  final List<String> interests;
  final List<String> preferredCategories;

  /// Used by the Smart Timetable.
  final List<AvailabilitySlot> availability;

  final bool profileSetupDone;

  bool get isStudent => role == UserRole.student;
  bool get isOrganizer => role == UserRole.organizer;

  /// Validation gate carried over from CSC660: students cannot register for
  /// an event until these fields are filled in.
  bool get hasRegistrationDetails =>
      name.trim().isNotEmpty &&
      studentId.trim().isNotEmpty &&
      phone.trim().isNotEmpty &&
      faculty.trim().isNotEmpty;

  String get displayName => name.trim().isEmpty ? email : name;

  AppUser copyWith({
    String? name,
    String? studentId,
    String? phone,
    String? faculty,
    List<String>? interests,
    List<String>? preferredCategories,
    List<AvailabilitySlot>? availability,
    bool? profileSetupDone,
  }) =>
      AppUser(
        uid: uid,
        email: email,
        role: role,
        name: name ?? this.name,
        studentId: studentId ?? this.studentId,
        phone: phone ?? this.phone,
        faculty: faculty ?? this.faculty,
        interests: interests ?? this.interests,
        preferredCategories: preferredCategories ?? this.preferredCategories,
        availability: availability ?? this.availability,
        profileSetupDone: profileSetupDone ?? this.profileSetupDone,
      );

  Map<String, dynamic> toMap() => {
        'email': email,
        'name': name,
        'role': role.name,
        'studentId': studentId,
        'phone': phone,
        'faculty': faculty,
        'interests': interests,
        'preferredCategories': preferredCategories,
        'availability': availability.map((s) => s.toMap()).toList(),
        'profileSetupDone': profileSetupDone,
      };

  /// Tolerant reader: missing fields fall back to defaults, so accounts created
  /// in CSC660 (older schema) still load.
  factory AppUser.fromMap(String uid, Map<String, dynamic> m) => AppUser(
        uid: uid,
        email: FS.string(m['email']),
        name: FS.string(m['name']),
        role: UserRole.fromString(m['role'] as String?),
        studentId: FS.string(m['studentId']),
        phone: FS.string(m['phone']),
        faculty: FS.string(m['faculty']),
        interests: FS.strings(m['interests']),
        preferredCategories: FS.strings(m['preferredCategories']),
        availability: (m['availability'] is Iterable)
            ? (m['availability'] as Iterable)
                .whereType<Map>()
                .map((e) => AvailabilitySlot.fromMap(Map<String, dynamic>.from(e)))
                .toList()
            : const [],
        // Old accounts: treat as done so they are not forced through setup.
        profileSetupDone: m['profileSetupDone'] as bool? ?? true,
      );
}
