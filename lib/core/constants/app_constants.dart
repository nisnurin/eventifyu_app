import 'package:material_ui/material_ui.dart';

/// Firestore collection names in ONE place (DRY: no string typos across services).
class FirestorePaths {
  FirestorePaths._();

  static const String users = 'users';
  static const String events = 'events';
  static const String registrations = 'registrations';
}

enum UserRole {
  student,
  organizer;

  static UserRole fromString(String? v) =>
      v == 'organizer' || v == 'admin' ? UserRole.organizer : UserRole.student;

  String get label => this == student ? 'Student' : 'Organizer';
}

/// Event categories (the pills on the Figma home screen).
class EventCategories {
  EventCategories._();

  static const String all = 'All';

  static const List<String> list = [
    'Sports',
    'Music',
    'Festival',
    'Academic',
    'Volunteer',
    'Club',
    'Career',
    'Workshop',
  ];

  static IconData iconFor(String category) {
    switch (category) {
      case 'Sports':
        return Icons.sports_soccer_rounded;
      case 'Music':
        return Icons.music_note_rounded;
      case 'Festival':
        return Icons.celebration_rounded;
      case 'Academic':
        return Icons.school_rounded;
      case 'Volunteer':
        return Icons.volunteer_activism_rounded;
      case 'Club':
        return Icons.groups_rounded;
      case 'Career':
        return Icons.work_rounded;
      case 'Workshop':
        return Icons.build_rounded;
      default:
        return Icons.event_rounded;
    }
  }
}

/// Interest keywords. Students pick from this list and organizers tag events
/// with the SAME list, so matching is exact and easy to explain.
class Interests {
  Interests._();

  static const List<String> list = [
    'Football',
    'Futsal',
    'Badminton',
    'Running',
    'Music',
    'Concert',
    'Coding',
    'AI',
    'Robotics',
    'Entrepreneurship',
    'Volunteering',
    'Charity',
    'Leadership',
    'Photography',
    'Arts',
    'Culture',
    'Religious',
    'Career',
    'Public Speaking',
    'Gaming',
  ];
}

class Faculties {
  Faculties._();

  static const List<String> list = [
    'FSKM',
    'FSPU',
    'FPP',
    'FSG',
    'FKE',
    'FKA',
    'FKM',
    'FPA',
    'Other',
  ];
}

/// Operational rules (kept here so they are easy to quote in the viva).
class AppConfig {
  AppConfig._();

  /// QR check-in opens this long before the event starts (anti-proxy rule).
  static const Duration checkInOpensBefore = Duration(hours: 1);

  /// Local reminder fires this long before an event starts.
  static const Duration reminderBefore = Duration(hours: 1);

  static const String qrPrefix = 'eventifyu:v1';
}
