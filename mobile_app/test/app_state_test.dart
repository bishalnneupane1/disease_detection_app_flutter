import 'dart:io';
import 'dart:typed_data';

import 'package:crop_disease_detector/models/models.dart';
import 'package:crop_disease_detector/providers/app_state.dart';
import 'package:crop_disease_detector/services/database_service.dart';
import 'package:crop_disease_detector/services/leaf_classifier.dart';
import 'package:crop_disease_detector/services/location_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';

class FakeDatabase extends Fake implements DatabaseService {
  final saved = <DiagnosisResult>[];
  Map<String, int> statistics = {};

  @override
  Future<String> saveImage(File file) async => 'saved.jpg';
  @override
  Future<void> saveDiagnosis(DiagnosisResult diagnosis) async =>
      saved.add(diagnosis);
  @override
  Future<List<DiagnosisResult>> getRecentDiagnoses({int limit = 5}) async =>
      saved;
  @override
  Future<Map<String, int>> getDiseaseStatistics() async => statistics;
}

class FakeLocation extends Fake implements LocationService {
  @override
  Future<Position?> getCurrentPosition() async => null;
}

class FakeClassifier extends Fake implements LeafClassifier {
  LeafPrediction? prediction;
  String? askedCrop;

  @override
  Future<LeafPrediction> classify(Uint8List photo, {String? crop}) async {
    askedCrop = crop;
    return prediction ?? (throw const FormatException('not a photo'));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeDatabase database;
  late FakeClassifier classifier;
  late AppState state;
  late File photo;

  setUp(() {
    database = FakeDatabase();
    classifier = FakeClassifier();
    state = AppState(
      database: database,
      location: FakeLocation(),
      classifier: classifier,
    );
    photo = File('${Directory.systemTemp.createTempSync().path}/leaf.jpg')
      ..writeAsBytesSync([1]);
  });

  test('saves what the model found, including the detected crop', () async {
    classifier.prediction = const LeafPrediction(
        crop: 'Potato',
        disease: 'Late Blight',
        confidence: 0.91,
        isConclusive: true);

    final result = await state.diagnoseImage(photo);

    expect(classifier.askedCrop, isNull);
    expect(result!.cropType, 'Potato');
    expect(result.predictedDisease, 'Late Blight');
    expect(result.confidence, 0.91);
    expect(result.isDemo, isFalse);
    expect(database.saved.single.id, result.id);
    expect(state.currentTreatments.first.diseaseId, 'late_blight');
  });

  test('does not name a disease or treatment when the model is unsure',
      () async {
    classifier.prediction = const LeafPrediction(
        crop: 'Tomato',
        disease: 'Late Blight',
        confidence: 0.3,
        isConclusive: false);

    final result = await state.diagnoseImage(photo, crop: 'Tomato');

    expect(classifier.askedCrop, 'Tomato');
    expect(result!.isInconclusive, isTrue);
    expect(result.predictedDisease, isNot('Late Blight'));
    expect(state.currentTreatments, isEmpty);
  });

  test('reports an error and saves nothing when the photo is unreadable',
      () async {
    expect(await state.diagnoseImage(photo), isNull);
    expect(state.error, isNotNull);
    expect(state.isLoading, isFalse);
    expect(database.saved, isEmpty);
  });

  test('counts only real diseases as diseases found', () async {
    database.statistics = {
      'Healthy': 4,
      'Late Blight': 2,
      DiagnosisResult.inconclusiveLabel: 1,
    };
    await state.loadStatistics();
    expect(state.totalScans, 7);
    expect(state.diseasesFound, 1);
  });
}
