import 'package:flutter/foundation.dart';

import '../models/event_model.dart';
import '../models/registration.dart';
import '../services/event_service.dart';
import '../services/registration_service.dart';
import '../services/report_export_service.dart';

/// Organizer actions: manage events, scan attendance, issue certificates,
/// export reports. (The organizer's event LIST comes from EventProvider.)
class OrganizerProvider extends ChangeNotifier {
  OrganizerProvider({
    required EventService events,
    required RegistrationService registrations,
    required ReportExportService reports,
  })  : _events = events,
        _registrations = registrations,
        _reports = reports;

  final EventService _events;
  final RegistrationService _registrations;
  final ReportExportService _reports;

  bool _busy = false;
  bool get isBusy => _busy;

  Stream<List<Registration>> watchAttendees(String eventId) =>
      _registrations.watchForEvent(eventId);

  /// Create when `event.id` is empty, otherwise update.
  Future<void> saveEvent(EventModel event) => _guard(
      () => event.id.isEmpty ? _events.create(event) : _events.update(event));

  Future<void> deleteEvent(String eventId) =>
      _guard(() => _events.delete(eventId));

  Future<Registration> checkIn(EventModel event, String rawQr) =>
      _guard(() => _registrations.checkIn(event: event, rawQr: rawQr));

  Future<int> issueCertificates(String eventId) =>
      _guard(() => _registrations.issueCertificates(eventId));

  Future<void> exportCsv(EventModel event, List<Registration> regs) =>
      _guard(() => _reports.shareCsv(event, regs));

  Future<void> exportPdf(EventModel event, List<Registration> regs) =>
      _guard(() => _reports.sharePdf(event, regs));

  Future<T> _guard<T>(Future<T> Function() action) async {
    _busy = true;
    notifyListeners();
    try {
      return await action();
    } finally {
      _busy = false;
      notifyListeners();
    }
  }
}
