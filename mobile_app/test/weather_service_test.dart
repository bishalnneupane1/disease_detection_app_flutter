import 'dart:convert';

import 'package:crop_disease_detector/services/weather_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

String forecast(double temperature) => json.encode({
      'current': {
        'temperature_2m': temperature,
        'relative_humidity_2m': 50,
        'precipitation': 0,
        'weather_code': 0,
        'wind_speed_10m': 1,
      },
      'daily': {
        'temperature_2m_max': [25],
        'temperature_2m_min': [10],
        'precipitation_sum': [0],
        'precipitation_probability_max': [90],
      },
    });

void main() {
  late List<Uri> requests;
  late bool online;

  WeatherService service({Map<String, double>? position}) {
    return WeatherService.custom(
      client: MockClient((request) async {
        requests.add(request.url);
        if (!online) throw http.ClientException('no internet');
        return http.Response(forecast(20.0 + requests.length), 200);
      }),
      getCoordinates: () async => position,
      getPlaceName: (_, __) async => 'Pokhara',
    );
  }

  setUp(() {
    requests = [];
    online = true;
    SharedPreferences.setMockInitialValues({});
  });

  test('uses the GPS position when there is one', () async {
    final weather = service(position: {'latitude': 28.2, 'longitude': 83.9});
    await weather.getCurrentWeather();
    expect(requests.single.queryParameters['latitude'], '28.2');
    expect(weather.currentLocationName, 'Pokhara');
  });

  test('falls back to Kathmandu and says so', () async {
    final weather = service();
    await weather.getCurrentWeather();
    expect(requests.single.queryParameters['latitude'], '27.7172');
    expect(weather.currentLocationName, contains('GPS unavailable'));
  });

  test('reuses recent weather when a screen is reopened', () async {
    final weather = service();
    await weather.getCurrentWeather();
    await weather.getCurrentWeather();
    expect(requests.length, 1);
  });

  test('fetches again when the user refreshes', () async {
    final weather = service();
    await weather.getCurrentWeather();
    final refreshed = await weather.getCurrentWeather(forceRefresh: true);
    expect(requests.length, 2);
    expect(refreshed!.temperature, 22.0);
  });

  test('offline, returns the saved weather with its original time', () async {
    final before = await service().getCurrentWeather();
    online = false;
    final saved = await service().getCurrentWeather();
    expect(saved!.temperature, 21.0);
    expect(saved.isSaved, isTrue);
    expect(saved.timestamp, before!.timestamp);
    expect(before.isSaved, isFalse);
  });

  test('averages rain chance over the days the forecast has', () async {
    final weather = service();
    final data = await weather.getCurrentWeather();
    final risk = weather.calculateDiseaseRisk(data!, 'Tomato');
    expect(risk.riskFactors, contains('High chance of rain in coming days'));
  });
}
