import 'package:flutter/foundation.dart';

import '../models/event_model.dart';
import '../services/calendar_service.dart';

/// Busy-state wrapper around the Google Calendar API so the UI can show a
/// spinner while events are being added.
class CalendarProvider extends ChangeNotifier {
  CalendarProvider(this._service);

  final CalendarService _service;
  bool _busy = false;

  bool get isBusy => _busy;

  Future<CalendarResult> addEvents(List<EventModel> events) async {
    _busy = true;
    notifyListeners();
    try {
      return await _service.addEvents(events);
    } finally {
      _busy = false;
      notifyListeners();
    }
  }
}
