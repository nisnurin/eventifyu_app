import 'dart:math' as math;

class Coordinates {
  const Coordinates(this.lat, this.lng);

  final double lat;
  final double lng;
}

/// Pure-Dart geo maths so the recommendation algorithm stays unit-testable
/// (no plugin / device needed in tests).
class GeoUtils {
  GeoUtils._();

  /// Haversine great-circle distance in kilometres.
  static double distanceKm(Coordinates a, Coordinates b) {
    const earthRadiusKm = 6371.0;
    final dLat = _rad(b.lat - a.lat);
    final dLng = _rad(b.lng - a.lng);
    final h = math.pow(math.sin(dLat / 2), 2) +
        math.cos(_rad(a.lat)) *
            math.cos(_rad(b.lat)) *
            math.pow(math.sin(dLng / 2), 2);
    return 2 * earthRadiusKm * math.asin(math.sqrt(h.toDouble()));
  }

  static double _rad(double deg) => deg * math.pi / 180;
}
