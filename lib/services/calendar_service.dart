import 'package:extension_google_sign_in_as_googleapis_auth/extension_google_sign_in_as_googleapis_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/calendar/v3.dart' as cal;

import '../core/errors/app_exception.dart';
import '../models/event_model.dart';

class CalendarResult {
  const CalendarResult({required this.added, required this.alreadyThere});

  final int added;
  final int alreadyThere;
}

/// Google Calendar API integration (CSC661 proposal).
///
/// Q&A talking points
/// - Scope: only `calendar.events` (create/edit events), not the full calendar.
/// - Each Google event gets a deterministic ID built from our event ID, so
///   pressing "Add to calendar" twice never creates duplicates (HTTP 409 is
///   treated as "already added").
/// - A 60-minute popup reminder is attached to each event.
class CalendarService {
  CalendarService({GoogleSignIn? google})
      : _google = google ??
            GoogleSignIn(scopes: [cal.CalendarApi.calendarEventsScope]);

  final GoogleSignIn _google;

  Future<CalendarResult> addEvents(List<EventModel> events) async {
    if (events.isEmpty) {
      throw const AppException('No events selected.');
    }

    final account = await _google.signInSilently() ?? await _google.signIn();
    if (account == null) {
      throw const AppException('Google sign-in was cancelled.');
    }
    final client = await _google.authenticatedClient();
    if (client == null) {
      throw const AppException(
          'Calendar permission was not granted. Please try again.');
    }

    try {
      final api = cal.CalendarApi(client);
      var added = 0;
      var already = 0;
      for (final e in events) {
        try {
          await api.events.insert(_toGoogleEvent(e), 'primary');
          added++;
        } on cal.DetailedApiRequestError catch (err) {
          if (err.status == 409) {
            already++; // same ID exists -> already in the calendar
          } else {
            throw const AppException('Google Calendar rejected the request.');
          }
        }
      }
      return CalendarResult(added: added, alreadyThere: already);
    } finally {
      client.close();
    }
  }

  cal.Event _toGoogleEvent(EventModel e) => cal.Event(
        // IDs must be lowercase a-v and 0-9, 5+ chars.
        id: 'eventifyu${e.id.toLowerCase().replaceAll(RegExp(r'[^a-v0-9]'), '')}',
        summary: e.title,
        description: e.description,
        location: e.venueName,
        start: cal.EventDateTime(dateTime: e.startTime.toUtc()),
        end: cal.EventDateTime(dateTime: e.endTime.toUtc()),
        reminders: cal.EventReminders(
          useDefault: false,
          overrides: [cal.EventReminder(method: 'popup', minutes: 60)],
        ),
      );
}
