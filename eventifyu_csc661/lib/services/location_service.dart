import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/errors/app_exception.dart';
import '../core/utils/geo_utils.dart';

/// Device sensor: GPS (CSC661 "Mobile Device Sensors").
/// Used for: nearby filter, distance on cards, "open venue in Google Maps".
///
/// Q&A: "How do you handle privacy?" -> location is requested only when the
/// student taps "Nearby", is used on the phone to compute distance, and is
/// never written to Firestore.
class LocationService {
  Future<Coordinates> getCurrent() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const AppException(
          'Location is turned off. Turn on GPS to find nearby events.');
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      throw const AppException('Location permission was denied.');
    }
    if (permission == LocationPermission.deniedForever) {
      throw const AppException(
          'Location permission is blocked. Enable it in phone Settings.');
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 10),
      ),
    );
    return Coordinates(position.latitude, position.longitude);
  }

  Future<void> openAppSettings() => Geolocator.openAppSettings();

  /// Opens the venue in Google Maps (or the browser as a fallback).
  Future<void> openInMaps(Coordinates venue) async {
    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=${venue.lat},${venue.lng}',
    );
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok) throw const AppException('Could not open Google Maps.');
  }
}
