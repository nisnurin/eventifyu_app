import 'package:flutter/foundation.dart';

import '../core/errors/error_messages.dart';
import '../core/utils/geo_utils.dart';
import '../models/event_model.dart';
import '../services/location_service.dart';

enum LocationStatus { idle, loading, ready, error }

/// GPS state for "nearby events", distance labels and "open in Maps".
class LocationProvider extends ChangeNotifier {
  LocationProvider(this._service);

  final LocationService _service;

  Coordinates? _coords;
  LocationStatus _status = LocationStatus.idle;
  String? _message;

  Coordinates? get coordinates => _coords;
  LocationStatus get status => _status;
  String? get message => _message;
  bool get hasLocation => _coords != null;

  /// Throws on failure (after updating state) so callers can show feedback
  /// through `runGuarded`.
  Future<void> refresh() async {
    _status = LocationStatus.loading;
    notifyListeners();
    try {
      _coords = await _service.getCurrent();
      _status = LocationStatus.ready;
      _message = null;
      notifyListeners();
    } catch (e) {
      _status = LocationStatus.error;
      _message = ErrorMessages.from(e);
      notifyListeners();
      rethrow;
    }
  }

  /// Distance from the student to the event venue (null if unknown).
  double? distanceKmTo(EventModel event) {
    final venue = event.coordinates;
    if (_coords == null || venue == null) return null;
    return GeoUtils.distanceKm(_coords!, venue);
  }

  Future<void> openInMaps(EventModel event) {
    final venue = event.coordinates;
    if (venue == null) return Future.value();
    return _service.openInMaps(venue);
  }

  Future<void> openSettings() => _service.openAppSettings();
}
