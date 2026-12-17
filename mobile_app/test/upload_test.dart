import 'dart:convert';

import 'package:crop_disease_detector/models/models.dart';
import 'package:crop_disease_detector/providers/app_state.dart';
import 'package:crop_disease_detector/services/api_service.dart';
import 'package:crop_disease_detector/services/database_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class FakeDatabase extends Fake implements DatabaseService {
  final rows = <String, DiagnosisResult>{};
  final uploaded = <String>{};

  @override
  Future<void> updateDiagnosisLabel(String id, String label) async {
    rows[id] =
        rows[id]!.copyWith(farmerConfirmedLabel: label, isValidated: true);
    uploaded.remove(id);
  }

  @override
  Future<List<DiagnosisResult>> getPendingUploads() async => [
        for (final d in rows.values)
          if (d.isValidated && !uploaded.contains(d.id)) d,
      ];
  @override
  Future<void> markUploaded(String id) async => uploaded.add(id);
  @override
  Future<List<DiagnosisResult>> getAllDiagnoses() async => [...rows.values];
  @override
  Future<List<DiagnosisResult>> getRecentDiagnoses({int limit = 5}) async =>
      [...rows.values];
  @override
  Future<Map<String, int>> getDiseaseStatistics() async => {};
}

void main() {
  late FakeDatabase database;
  late List<Map<String, dynamic>> received;
  late bool online;

  AppState state({String url = 'https://example.org/api/v1'}) {
    final client = MockClient((request) async {
      if (!online) throw http.ClientException('no internet');
      received.add(json.decode(request.body));
      return http.Response('{}', 200);
    });
    return AppState(
      database: database,
      api: ApiService.custom(baseUrl: url, client: client),
    );
  }

  setUp(() {
    online = true;
    received = [];
    database = FakeDatabase();
    final scan = DiagnosisResult(
      id: 'scan',
      imagePath: '/data/user/0/app/leaf.jpg',
      predictedDisease: 'Late Blight',
      confidence: 0.9,
      cropType: 'Tomato',
    );
    database.rows['scan'] = scan;
  });

  test('uploads a confirmed diagnosis without the path on the phone', () async {
    expect(await state().confirmDiagnosisLabel('scan', 'Early Blight'), isTrue);
    expect(received.single['farmer_confirmed_label'], 'Early Blight');
    expect(received.single['image_path'], 'leaf.jpg');
  });

  test('keeps it for later when offline, then uploads it once', () async {
    online = false;
    final app = state();
    expect(await app.confirmDiagnosisLabel('scan', 'Late Blight'), isFalse);
    online = true;
    await app.initialize();
    await app.initialize();
    expect(received.length, 1);
  });

  test('sends nothing when no server is set', () async {
    final app = state(url: '');
    expect(await app.confirmDiagnosisLabel('scan', 'Late Blight'), isFalse);
    expect(received, isEmpty);
    expect(app.error, isNull);
  });
}
