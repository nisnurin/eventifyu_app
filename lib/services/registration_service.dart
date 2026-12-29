import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/app_constants.dart';
import '../core/errors/app_exception.dart';
import '../core/utils/formatters.dart';
import '../core/utils/qr_payload.dart';
import '../models/app_user.dart';
import '../models/event_model.dart';
import '../models/registration.dart';

/// Registration, waiting list, QR attendance and certificate flags.
///
/// Q&A talking points
/// - Why Firestore TRANSACTIONS? Two students may tap "Register" for the last
///   seat at the same time. A transaction re-reads the seat count and retries,
///   so capacity can never be exceeded.
/// - Why doc ID = eventId_userId? Duplicate registrations are impossible.
/// - Known limitation: promoting the next waiting-list student runs on the
///   cancelling student's phone. In production this belongs in a Cloud Function
///   (listed under Future Enhancements).
class RegistrationService {
  RegistrationService({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _regs =>
      _db.collection(FirestorePaths.registrations);
  CollectionReference<Map<String, dynamic>> get _events =>
      _db.collection(FirestorePaths.events);

  Stream<List<Registration>> watchForUser(String uid) =>
      _regs.where('userId', isEqualTo: uid).snapshots().map(
            (s) => s.docs.map(Registration.fromDoc).toList(),
          );

  Stream<List<Registration>> watchForEvent(String eventId) =>
      _regs.where('eventId', isEqualTo: eventId).snapshots().map(
            (s) => s.docs.map(Registration.fromDoc).toList(),
          );

  // Register

  /// Returns `registered`, or `waitlisted` when the event is full.
  Future<RegistrationStatus> register(EventModel event, AppUser user) {
    final eventRef = _events.doc(event.id);
    final regRef = _regs.doc(Registration.idFor(event.id, user.uid));

    return _db.runTransaction((tx) async {
      final eventSnap = await tx.get(eventRef);
      final regSnap = await tx.get(regRef);

      if (!eventSnap.exists) {
        throw const AppException('This event no longer exists.');
      }
      final current = EventModel.fromDoc(eventSnap);
      if (current.hasEnded(DateTime.now())) {
        throw const AppException('This event has already ended.');
      }
      if (regSnap.exists && Registration.fromDoc(regSnap).isActive) {
        throw const AppException('You are already registered for this event.');
      }

      final status = current.isFull
          ? RegistrationStatus.waitlisted
          : RegistrationStatus.registered;

      tx.set(
        regRef,
        Registration.create(event: current, user: user, status: status).toMap(),
      );
      tx.update(eventRef, {
        _counterField(status): FieldValue.increment(1),
      });
      return status;
    });
  }

  // Cancel

  Future<void> cancel(Registration reg) async {
    final eventRef = _events.doc(reg.eventId);
    final regRef = _regs.doc(reg.id);

    final previous = await _db.runTransaction((tx) async {
      final snap = await tx.get(regRef);
      if (!snap.exists) throw const AppException('Registration not found.');
      final current = Registration.fromDoc(snap);
      if (current.status == RegistrationStatus.attended) {
        throw const AppException('You already attended - cannot cancel.');
      }
      if (!current.isActive) return current.status;

      tx.update(regRef, {'status': RegistrationStatus.cancelled.name});
      tx.update(eventRef, {
        _counterField(current.status): FieldValue.increment(-1),
      });
      return current.status;
    });

    // A seat was freed -> move the first waiting student up.
    if (previous == RegistrationStatus.registered) {
      await _promoteNextWaitlisted(reg.eventId);
    }
  }

  Future<void> _promoteNextWaitlisted(String eventId) async {
    final waiting = await _regs
        .where('eventId', isEqualTo: eventId)
        .where('status', isEqualTo: RegistrationStatus.waitlisted.name)
        .get();
    if (waiting.docs.isEmpty) return;

    // First come, first served. Sorted here to avoid a composite index.
    final regs = waiting.docs.map(Registration.fromDoc).toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    final next = regs.first;

    final eventRef = _events.doc(eventId);
    final regRef = _regs.doc(next.id);
    await _db.runTransaction((tx) async {
      final regSnap = await tx.get(regRef);
      final eventSnap = await tx.get(eventRef);
      if (!regSnap.exists || !eventSnap.exists) return;
      final stillWaiting =
          Registration.fromDoc(regSnap).status == RegistrationStatus.waitlisted;
      if (!stillWaiting || EventModel.fromDoc(eventSnap).isFull) return;

      tx.update(regRef, {'status': RegistrationStatus.registered.name});
      tx.update(eventRef, {
        'registeredCount': FieldValue.increment(1),
        'waitlistCount': FieldValue.increment(-1),
      });
    });
  }

  // QR attendance

  /// Organizer scans a student QR. Returns the updated registration.
  /// Every failure throws an [AppException] with a plain-language reason.
  Future<Registration> checkIn({
    required EventModel event,
    required String rawQr,
  }) async {
    final payload = QrPayload.parse(rawQr);
    if (payload == null) {
      throw const AppException('This is not an EventifyU ticket.');
    }
    if (payload.eventId != event.id) {
      throw const AppException('This ticket is for a different event.');
    }

    final now = DateTime.now();
    if (now.isBefore(event.startTime.subtract(AppConfig.checkInOpensBefore))) {
      throw const AppException('Check-in opens 1 hour before the event.');
    }
    if (event.hasEnded(now)) {
      throw const AppException('This event has already ended.');
    }

    final regRef = _regs.doc(Registration.idFor(payload.eventId, payload.userId));
    return _db.runTransaction((tx) async {
      final snap = await tx.get(regRef);
      if (!snap.exists) {
        throw const AppException('No registration found for this ticket.');
      }
      final reg = Registration.fromDoc(snap);
      if (reg.qrToken != payload.token) {
        throw const AppException('Invalid ticket. Ask the student to reopen it.');
      }
      switch (reg.status) {
        case RegistrationStatus.attended:
          throw AppException(
            '${reg.userName} already checked in at '
            '${AppFormat.time(reg.attendedAt ?? now)}.',
          );
        case RegistrationStatus.waitlisted:
          throw AppException('${reg.userName} is still on the waiting list.');
        case RegistrationStatus.cancelled:
          throw AppException('${reg.userName} cancelled this registration.');
        case RegistrationStatus.registered:
          tx.update(regRef, {
            'status': RegistrationStatus.attended.name,
            'attendedAt': Timestamp.fromDate(now),
          });
          return Registration(
            id: reg.id,
            eventId: reg.eventId,
            userId: reg.userId,
            status: RegistrationStatus.attended,
            qrToken: reg.qrToken,
            createdAt: reg.createdAt,
            attendedAt: now,
            certificateIssued: reg.certificateIssued,
            userName: reg.userName,
            studentId: reg.studentId,
            faculty: reg.faculty,
            eventTitle: reg.eventTitle,
            eventCategory: reg.eventCategory,
            eventTags: reg.eventTags,
            eventStart: reg.eventStart,
            eventEnd: reg.eventEnd,
            eventVenue: reg.eventVenue,
            organizerName: reg.organizerName,
          );
      }
    });
  }

  // Certificates

  /// Marks every attended-but-not-yet-issued registration as certified.
  /// Returns how many students became eligible.
  Future<int> issueCertificates(String eventId) async {
    final snap = await _regs
        .where('eventId', isEqualTo: eventId)
        .where('status', isEqualTo: RegistrationStatus.attended.name)
        .get();
    final pending = snap.docs
        .where((d) => (d.data()['certificateIssued'] as bool?) != true)
        .toList();
    if (pending.isEmpty) return 0;

    final batch = _db.batch();
    for (final doc in pending) {
      batch.update(doc.reference, {'certificateIssued': true});
    }
    await batch.commit();
    return pending.length;
  }

  String _counterField(RegistrationStatus status) =>
      status == RegistrationStatus.waitlisted
          ? 'waitlistCount'
          : 'registeredCount';
}
