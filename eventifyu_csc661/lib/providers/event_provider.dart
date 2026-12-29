import 'dart:async';

import '../core/constants/app_constants.dart';
import '../core/constants/scoring_config.dart';
import '../core/utils/geo_utils.dart';
import '../models/event_model.dart';
import '../services/event_service.dart';
import 'user_scoped_notifier.dart';

/// "Event selection" state (CSC661 Provider requirement): the live event list
/// plus the category / search / nearby filters on the home screen.
class EventProvider extends UserScopedNotifier {
  EventProvider(this._service);

  final EventService _service;
  StreamSubscription<List<EventModel>>? _sub;

  List<EventModel> _all = const [];
  bool _loading = true;
  Object? _error;

  String _category = EventCategories.all;
  String _query = '';
  bool _nearbyOnly = false;

  List<EventModel> get all => _all;
  bool get isLoading => _loading;
  Object? get error => _error;
  String get category => _category;
  String get query => _query;
  bool get nearbyOnly => _nearbyOnly;

  /// Events that have not finished yet.
  List<EventModel> get upcoming {
    final now = DateTime.now();
    return _all.where((e) => !e.hasEnded(now)).toList();
  }

  EventModel? byId(String id) {
    for (final e in _all) {
      if (e.id == id) return e;
    }
    return null;
  }

  List<EventModel> forOrganizer(String organizerId) =>
      _all.where((e) => e.organizerId == organizerId).toList();

  /// Home-screen list after applying category + search + nearby filters.
  List<EventModel> filtered({Coordinates? origin}) {
    final q = _query.trim().toLowerCase();
    return upcoming.where((e) {
      if (_category != EventCategories.all && e.category != _category) {
        return false;
      }
      if (q.isNotEmpty) {
        final haystack =
            '${e.title} ${e.venueName} ${e.organizerName} ${e.tags.join(' ')}'
                .toLowerCase();
        if (!haystack.contains(q)) return false;
      }
      if (_nearbyOnly) {
        final venue = e.coordinates;
        if (origin == null || venue == null) return false;
        if (GeoUtils.distanceKm(origin, venue) >
            ScoringConfig.nearbyRadiusKm) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  void setCategory(String value) {
    _category = value;
    notifyListeners();
  }

  void setQuery(String value) {
    _query = value;
    notifyListeners();
  }

  void setNearbyOnly(bool value) {
    _nearbyOnly = value;
    notifyListeners();
  }

  @override
  void onUserChanged(String? uid) {
    _sub?.cancel();
    _sub = null;
    _all = const [];
    _error = null;
    _loading = uid != null;
    if (uid == null) return;

    _sub = _service.watchAll().listen(
      (events) {
        _all = events;
        _loading = false;
        _error = null;
        notifyListeners();
      },
      onError: (Object e) {
        _error = e;
        _loading = false;
        notifyListeners();
      },
    );
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
