import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

class LocationService {
  static final LocationService _instance = LocationService._internal();
  factory LocationService() => _instance;
  LocationService._internal();

  Future<bool> checkPermission() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return false;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return false;
    }

    return true;
  }

  Future<Position?> getCurrentPosition() async {
    try {
      final hasPermission = await checkPermission();
      if (!hasPermission) {
        return null;
      }

      return await Geolocator.getCurrentPosition(
        locationSettings: _settings(),
      );
    } catch (e) {
      return _getRecentPosition();
    }
  }

  LocationSettings _settings() {
    const accuracy = LocationAccuracy.high;
    const timeLimit = Duration(seconds: 10);
    if (defaultTargetPlatform == TargetPlatform.android) {
      // The phone's own GPS works without internet. Google's location service
      // would first ask the user to turn on Location Accuracy.
      return AndroidSettings(
        accuracy: accuracy,
        timeLimit: timeLimit,
        forceLocationManager: true,
      );
    }
    return const LocationSettings(accuracy: accuracy, timeLimit: timeLimit);
  }

  /// GPS can time out indoors. A position from the last 30 minutes is still
  /// close enough to tag a scan or look up weather.
  Future<Position?> _getRecentPosition() async {
    try {
      final position = await Geolocator.getLastKnownPosition(
        forceAndroidLocationManager: true,
      );
      if (position == null) return null;
      final age = DateTime.now().difference(position.timestamp);
      return age <= const Duration(minutes: 30) ? position : null;
    } catch (e) {
      return null;
    }
  }

  Future<Map<String, double>?> getCoordinates() async {
    final position = await getCurrentPosition();
    if (position != null) {
      return {
        'latitude': position.latitude,
        'longitude': position.longitude,
      };
    }
    return null;
  }
}
