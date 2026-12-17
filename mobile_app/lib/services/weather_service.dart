import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:geocoding/geocoding.dart';
import 'location_service.dart';

/// Service for weather data and disease risk prediction
class WeatherService {
  static final WeatherService _instance = WeatherService._internal();
  factory WeatherService() => _instance;
  WeatherService._internal()
      : _client = http.Client(),
        _getCoordinates = LocationService().getCoordinates,
        _getPlaceName = _lookUpPlaceName;

  WeatherService.custom({
    required http.Client client,
    required Future<Map<String, double>?> Function() getCoordinates,
    required Future<String> Function(double lat, double lon) getPlaceName,
  })  : _client = client,
        _getCoordinates = getCoordinates,
        _getPlaceName = getPlaceName;

  final http.Client _client;
  final Future<Map<String, double>?> Function() _getCoordinates;
  final Future<String> Function(double lat, double lon) _getPlaceName;

  // Open-Meteo API (Free, no API key needed)
  static const String _baseUrl = 'https://api.open-meteo.com/v1/forecast';

  WeatherData? _cachedWeather;
  DateTime? _lastFetch;
  String _currentLocationName = 'Getting location...';
  double? _currentLat;
  double? _currentLon;
  static const Duration _cacheValidity = Duration(hours: 1);

  /// Get current location name
  String get currentLocationName => _currentLocationName;
  double? get currentLatitude => _currentLat;
  double? get currentLongitude => _currentLon;

  /// Get current weather for location
  ///
  /// Reuses weather from the last hour unless [forceRefresh] is set.
  Future<WeatherData?> getCurrentWeather({
    double? lat,
    double? lon,
    bool forceRefresh = false,
  }) async {
    // Return cached data if still valid
    if (!forceRefresh && _cachedWeather != null && _lastFetch != null) {
      if (DateTime.now().difference(_lastFetch!) < _cacheValidity) {
        return _cachedWeather;
      }
    }

    try {
      bool usingGps = false;
      // Get location if not provided
      if (lat == null || lon == null) {
        final position = await _getCoordinates();
        if (position != null) {
          lat = position['latitude']!;
          lon = position['longitude']!;
          usingGps = true;
        } else {
          // Default to Kathmandu, Nepal when GPS unavailable
          lat = 27.7172;
          lon = 85.3240;
          _currentLocationName = 'Kathmandu (GPS unavailable)';
        }
      }

      _currentLat = lat;
      _currentLon = lon;

      // Get location name using reverse geocoding
      if (usingGps) {
        _currentLocationName = await _getPlaceName(lat, lon);
      }

      final url = Uri.parse('$_baseUrl?latitude=$lat&longitude=$lon'
          '&current=temperature_2m,relative_humidity_2m,precipitation,weather_code,wind_speed_10m'
          '&daily=temperature_2m_max,temperature_2m_min,precipitation_sum,precipitation_probability_max'
          '&timezone=auto&forecast_days=7');

      final response =
          await _client.get(url).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _cachedWeather = WeatherData.fromJson(data);
        _lastFetch = DateTime.now();

        // Cache to local storage
        await _cacheWeatherData(_cachedWeather!);

        return _cachedWeather;
      }
    } catch (e) {
      // Try to load from cache
      return await _loadCachedWeather();
    }

    return null;
  }

  /// Place name from reverse geocoding
  static Future<String> _lookUpPlaceName(double lat, double lon) async {
    const unknown = 'Current Location';
    try {
      final placemarks = await placemarkFromCoordinates(lat, lon);
      if (placemarks.isEmpty) return unknown;
      final place = placemarks.first;
      final parts = [
        if (place.locality?.isNotEmpty == true) place.locality!,
        if (place.administrativeArea?.isNotEmpty == true)
          place.administrativeArea!,
      ];
      if (parts.isNotEmpty) return parts.join(', ');
      return place.country?.isNotEmpty == true ? place.country! : unknown;
    } catch (e) {
      return unknown;
    }
  }

  /// Calculate disease risk based on weather conditions
  DiseaseRiskAssessment calculateDiseaseRisk(
      WeatherData weather, String cropType) {
    double riskScore = 0;
    List<String> riskFactors = [];
    List<String> recommendations = [];

    // Humidity risk (high humidity promotes fungal diseases)
    if (weather.humidity >= 80) {
      riskScore += 0.3;
      riskFactors
          .add('High humidity (${weather.humidity}%) promotes fungal growth');
      recommendations.add('Improve air circulation around plants');
    } else if (weather.humidity >= 60) {
      riskScore += 0.15;
    }

    // Temperature risk for specific diseases
    if (weather.temperature >= 15 && weather.temperature <= 25) {
      if (weather.humidity >= 75) {
        riskScore += 0.25;
        if (_getsLateBlight(cropType)) {
          riskFactors.add('Temperature and humidity favor Late Blight');
          recommendations.add('Apply preventive copper fungicide');
        } else {
          riskFactors.add('Mild, humid weather favors fungal diseases');
          recommendations.add('Check the leaves for spots every few days');
        }
      }
    }

    if (weather.temperature >= 20 && weather.temperature <= 30) {
      // Optimal for Powdery Mildew when dry
      if (weather.humidity < 60) {
        riskScore += 0.15;
        riskFactors.add('Conditions favor Powdery Mildew');
      }
    }

    // Precipitation risk
    if (weather.precipitation > 5) {
      riskScore += 0.2;
      riskFactors.add('Recent rainfall increases disease spread');
      recommendations.add('Inspect plants for water-splashed infections');
    }

    // Check forecast for prolonged wetness
    if (weather.dailyPrecipitationProbability.isNotEmpty) {
      final nextDays = weather.dailyPrecipitationProbability.take(3).toList();
      final avgPrecipProb = nextDays.reduce((a, b) => a + b) / nextDays.length;
      if (avgPrecipProb > 60) {
        riskScore += 0.1;
        riskFactors.add('High chance of rain in coming days');
        recommendations.add('Consider preventive treatment before rain');
      }
    }

    // Clamp risk score
    riskScore = riskScore.clamp(0.0, 1.0);

    // Determine risk level
    RiskLevel riskLevel;
    if (riskScore >= 0.7) {
      riskLevel = RiskLevel.high;
    } else if (riskScore >= 0.4) {
      riskLevel = RiskLevel.medium;
    } else {
      riskLevel = RiskLevel.low;
    }

    // Add crop-specific recommendations
    _addCropSpecificRecommendations(
        cropType, weather, riskLevel, recommendations);

    return DiseaseRiskAssessment(
      riskScore: riskScore,
      riskLevel: riskLevel,
      riskFactors: riskFactors,
      recommendations: recommendations,
      weather: weather,
    );
  }

  bool _getsLateBlight(String crop) =>
      const ['potato', 'tomato'].contains(crop.toLowerCase());

  void _addCropSpecificRecommendations(String crop, WeatherData weather,
      RiskLevel riskLevel, List<String> recommendations) {
    switch (crop.toLowerCase()) {
      case 'rice':
        if (weather.humidity > 85) {
          recommendations
              .add('Monitor for Rice Blast - conditions are favorable');
        }
        break;
      case 'potato':
      case 'tomato':
        if (weather.temperature < 20 && weather.humidity > 75) {
          recommendations.add(riskLevel == RiskLevel.low
              ? 'Check the leaves for Late Blight. Cool, humid air suits it'
              : 'High Late Blight risk - spray fungicide preventively');
        }
        break;
      case 'maize':
        if (weather.humidity > 70 && weather.temperature > 20) {
          recommendations.add('Watch for rust and leaf blight');
        }
        break;
    }
  }

  Future<void> _cacheWeatherData(WeatherData data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'cached_weather',
      json.encode({...data.toJson(), 'location_name': _currentLocationName}),
    );
    await prefs.setString(
        'weather_cache_time', DateTime.now().toIso8601String());
  }

  Future<WeatherData?> _loadCachedWeather() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cached = prefs.getString('cached_weather');
      if (cached != null) {
        final saved = json.decode(cached) as Map<String, dynamic>;
        _currentLocationName = saved['location_name'] ?? _currentLocationName;
        return WeatherData.fromJson(saved, isSaved: true);
      }
    } catch (e) {
      // Ignore cache errors
    }
    return null;
  }
}

/// Weather data model
class WeatherData {
  final double temperature;
  final int humidity;
  final double precipitation;
  final int weatherCode;
  final double windSpeed;
  final List<double> dailyMaxTemp;
  final List<double> dailyMinTemp;
  final List<double> dailyPrecipitation;
  final List<int> dailyPrecipitationProbability;
  final DateTime timestamp;

  /// True when this came from storage because the forecast was unreachable.
  final bool isSaved;

  WeatherData({
    required this.temperature,
    required this.humidity,
    required this.precipitation,
    required this.weatherCode,
    required this.windSpeed,
    required this.dailyMaxTemp,
    required this.dailyMinTemp,
    required this.dailyPrecipitation,
    required this.dailyPrecipitationProbability,
    DateTime? timestamp,
    this.isSaved = false,
  }) : timestamp = timestamp ?? DateTime.now();

  factory WeatherData.fromJson(Map<String, dynamic> json,
      {bool isSaved = false}) {
    final current = json['current'] ?? {};
    final daily = json['daily'] ?? {};

    return WeatherData(
      temperature: (current['temperature_2m'] ?? 20).toDouble(),
      humidity: (current['relative_humidity_2m'] ?? 50).toInt(),
      precipitation: (current['precipitation'] ?? 0).toDouble(),
      weatherCode: (current['weather_code'] ?? 0).toInt(),
      windSpeed: (current['wind_speed_10m'] ?? 0).toDouble(),
      dailyMaxTemp: List<double>.from(
        (daily['temperature_2m_max'] ?? []).map((e) => (e ?? 0).toDouble()),
      ),
      dailyMinTemp: List<double>.from(
        (daily['temperature_2m_min'] ?? []).map((e) => (e ?? 0).toDouble()),
      ),
      dailyPrecipitation: List<double>.from(
        (daily['precipitation_sum'] ?? []).map((e) => (e ?? 0).toDouble()),
      ),
      dailyPrecipitationProbability: List<int>.from(
        (daily['precipitation_probability_max'] ?? [])
            .map((e) => (e ?? 0).toInt()),
      ),
      timestamp: DateTime.tryParse(json['saved_at'] ?? ''),
      isSaved: isSaved,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'saved_at': timestamp.toIso8601String(),
      'current': {
        'temperature_2m': temperature,
        'relative_humidity_2m': humidity,
        'precipitation': precipitation,
        'weather_code': weatherCode,
        'wind_speed_10m': windSpeed,
      },
      'daily': {
        'temperature_2m_max': dailyMaxTemp,
        'temperature_2m_min': dailyMinTemp,
        'precipitation_sum': dailyPrecipitation,
        'precipitation_probability_max': dailyPrecipitationProbability,
      },
    };
  }

  String get weatherDescription {
    // WMO Weather interpretation codes
    switch (weatherCode) {
      case 0:
        return 'Clear sky';
      case 1:
      case 2:
      case 3:
        return 'Partly cloudy';
      case 45:
      case 48:
        return 'Foggy';
      case 51:
      case 53:
      case 55:
        return 'Drizzle';
      case 61:
      case 63:
      case 65:
        return 'Rain';
      case 71:
      case 73:
      case 75:
        return 'Snow';
      case 80:
      case 81:
      case 82:
        return 'Rain showers';
      case 95:
        return 'Thunderstorm';
      default:
        return 'Unknown';
    }
  }

  String get weatherIcon {
    switch (weatherCode) {
      case 0:
        return '☀️';
      case 1:
      case 2:
      case 3:
        return '⛅';
      case 45:
      case 48:
        return '🌫️';
      case 51:
      case 53:
      case 55:
        return '🌧️';
      case 61:
      case 63:
      case 65:
        return '🌧️';
      case 80:
      case 81:
      case 82:
        return '🌦️';
      case 95:
        return '⛈️';
      default:
        return '☁️';
    }
  }
}

/// Disease risk assessment result
class DiseaseRiskAssessment {
  final double riskScore;
  final RiskLevel riskLevel;
  final List<String> riskFactors;
  final List<String> recommendations;
  final WeatherData weather;

  DiseaseRiskAssessment({
    required this.riskScore,
    required this.riskLevel,
    required this.riskFactors,
    required this.recommendations,
    required this.weather,
  });

  String get riskPercentage => '${(riskScore * 100).toInt()}%';
}

enum RiskLevel { low, medium, high }
