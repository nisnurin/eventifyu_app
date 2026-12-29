import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/utils/firestore_converters.dart';
import '../core/utils/qr_payload.dart';
import 'app_user.dart';
import 'event_model.dart';

enum RegistrationStatus {
  registered,
  waitlisted,
  attended,
  cancelled;

  static RegistrationStatus fromString(String? v) =>
      RegistrationStatus.values.firstWhere(
        (s) => s.name == v,
        orElse: () => RegistrationStatus.registered,
      );

  String get label {
    switch (this) {
      case RegistrationStatus.registered:
        return 'Registered';
      case RegistrationStatus.waitlisted:
        return 'Waiting list';
      case RegistrationStatus.attended:
        return 'Attended';
      case RegistrationStatus.cancelled:
        return 'Cancelled';
    }
  }
}

/// One student's registration for one event.
/// Document ID = "<eventId>_<userId>" so a student can never register twice
/// (the ID itself enforces uniqueness).
///
/// Q&A: "Why copy event/user fields into the registration?"
/// Firestore has no JOIN. Storing a small snapshot lets "My Events", the
/// attendance list and CSV export load in ONE query (no N+1 reads) and keeps
/// the certificate correct even if the event is later edited.
class Registration {
  const Registration({
    required this.id,
    required this.eventId,
    required this.userId,
    required this.status,
    required this.qrToken,
    required this.createdAt,
    required this.userName,
    required this.studentId,
    required this.faculty,
    required this.eventTitle,
    required this.eventCategory,
    required this.eventStart,
    required this.eventEnd,
    required this.eventVenue,
    required this.organizerName,
    this.eventTags = const [],
    this.attendedAt,
    this.certificateIssued = false,
  });

  final String id;
  final String eventId;
  final String userId;
  final RegistrationStatus status;
  final String qrToken;
  final DateTime createdAt;
  final DateTime? attendedAt;
  final bool certificateIssued;

  // Snapshot of the student
  final String userName;
  final String studentId;
  final String faculty;

  // Snapshot of the event
  final String eventTitle;
  final String eventCategory;
  final List<String> eventTags;
  final DateTime eventStart;
  final DateTime eventEnd;
  final String eventVenue;
  final String organizerName;

  static String idFor(String eventId, String userId) => '${eventId}_$userId';

  bool get isActive =>
      status == RegistrationStatus.registered ||
      status == RegistrationStatus.waitlisted;

  /// Has a QR ticket (confirmed seat or already attended).
  bool get hasTicket =>
      status == RegistrationStatus.registered ||
      status == RegistrationStatus.attended;

  bool get certificateReady =>
      status == RegistrationStatus.attended && certificateIssued;

  bool isPast(DateTime now) => eventEnd.isBefore(now);

  String get qrData =>
      QrPayload(eventId: eventId, userId: userId, token: qrToken).encode();

  /// Event details rebuilt from the stored snapshot. Lets "My Events" reuse
  /// the same EventCard widget even if the event document was later deleted.
  EventModel get eventSnapshot => EventModel(
        id: eventId,
        title: eventTitle,
        category: eventCategory,
        tags: eventTags,
        organizerId: '',
        organizerName: organizerName,
        venueName: eventVenue,
        startTime: eventStart,
        endTime: eventEnd,
        capacity: 0,
      );

  factory Registration.create({
    required EventModel event,
    required AppUser user,
    required RegistrationStatus status,
  }) =>
      Registration(
        id: idFor(event.id, user.uid),
        eventId: event.id,
        userId: user.uid,
        status: status,
        qrToken: QrPayload.newToken(),
        createdAt: DateTime.now(),
        userName: user.displayName,
        studentId: user.studentId,
        faculty: user.faculty,
        eventTitle: event.title,
        eventCategory: event.category,
        eventTags: event.tags,
        eventStart: event.startTime,
        eventEnd: event.endTime,
        eventVenue: event.venueName,
        organizerName: event.organizerName,
      );

  Map<String, dynamic> toMap() => {
        'eventId': eventId,
        'userId': userId,
        'status': status.name,
        'qrToken': qrToken,
        'createdAt': Timestamp.fromDate(createdAt),
        'attendedAt': attendedAt == null ? null : Timestamp.fromDate(attendedAt!),
        'certificateIssued': certificateIssued,
        'userName': userName,
        'studentId': studentId,
        'faculty': faculty,
        'eventTitle': eventTitle,
        'eventCategory': eventCategory,
        'eventTags': eventTags,
        'eventStart': Timestamp.fromDate(eventStart),
        'eventEnd': Timestamp.fromDate(eventEnd),
        'eventVenue': eventVenue,
        'organizerName': organizerName,
      };

  factory Registration.fromMap(String id, Map<String, dynamic> m) =>
      Registration(
        id: id,
        eventId: FS.string(m['eventId']),
        userId: FS.string(m['userId']),
        status: RegistrationStatus.fromString(m['status'] as String?),
        qrToken: FS.string(m['qrToken']),
        createdAt: FS.date(m['createdAt']),
        attendedAt: FS.dateOrNull(m['attendedAt']),
        certificateIssued: m['certificateIssued'] as bool? ?? false,
        userName: FS.string(m['userName']),
        studentId: FS.string(m['studentId']),
        faculty: FS.string(m['faculty']),
        eventTitle: FS.string(m['eventTitle']),
        eventCategory: FS.string(m['eventCategory']),
        eventTags: FS.strings(m['eventTags']),
        eventStart: FS.date(m['eventStart']),
        eventEnd: FS.date(m['eventEnd']),
        eventVenue: FS.string(m['eventVenue']),
        organizerName: FS.string(m['organizerName']),
      );

  factory Registration.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) =>
      Registration.fromMap(doc.id, doc.data() ?? const {});
}
