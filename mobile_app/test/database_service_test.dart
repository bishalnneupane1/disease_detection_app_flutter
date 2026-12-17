import 'dart:io';

import 'package:crop_disease_detector/models/models.dart';
import 'package:crop_disease_detector/services/database_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Directory folder;
  late String path;

  setUp(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    folder = Directory.systemTemp.createTempSync('crop_db');
    path = '${folder.path}/test.db';
  });

  DiagnosisResult scan(String disease, {bool isDemo = false}) =>
      DiagnosisResult(
        imagePath: 'leaf.jpg',
        predictedDisease: disease,
        confidence: 0.9,
        cropType: 'Tomato',
        isDemo: isDemo,
      );

  test('marks results saved by the old placeholder version as demo', () async {
    final old = await openDatabase(path, version: 1, onCreate: (db, _) {
      return db.execute('''
        CREATE TABLE diagnoses (
          id TEXT PRIMARY KEY, image_path TEXT NOT NULL,
          predicted_disease TEXT NOT NULL, confidence REAL NOT NULL,
          crop_type TEXT NOT NULL, timestamp TEXT NOT NULL,
          latitude REAL, longitude REAL, farmer_confirmed_label TEXT,
          is_validated INTEGER DEFAULT 0, environmental_metadata TEXT)''');
    });
    await old.insert('diagnoses', {
      'id': 'old',
      'image_path': '',
      'predicted_disease': 'Late Blight',
      'confidence': 0.8,
      'crop_type': 'Tomato',
      'timestamp': '2026-01-01T00:00:00',
    });
    await old.close();

    final service = DatabaseService.at(path);
    await service.saveDiagnosis(scan('Early Blight'));

    final all = await service.getAllDiagnoses();
    expect({for (final d in all) d.predictedDisease: d.isDemo},
        {'Early Blight': false, 'Late Blight': true});
    await service.close();
  });

  test('leaves demo results out of the statistics', () async {
    final service = DatabaseService.at(path);
    await service.saveDiagnosis(scan('Late Blight'));
    await service.saveDiagnosis(scan('Early Blight', isDemo: true));
    expect(await service.getDiseaseStatistics(), {'Late Blight': 1});
    await service.close();
  });

  test('keeps a confirmed scan pending until it is uploaded', () async {
    final service = DatabaseService.at(path);
    final confirmed = scan('Late Blight');
    await service.saveDiagnosis(confirmed);
    await service.saveDiagnosis(scan('Early Blight'));
    expect(await service.getPendingUploads(), isEmpty);

    await service.updateDiagnosisLabel(confirmed.id, 'Late Blight');
    expect((await service.getPendingUploads()).single.id, confirmed.id);

    await service.markUploaded(confirmed.id);
    expect(await service.getPendingUploads(), isEmpty);

    await service.updateDiagnosisLabel(confirmed.id, 'Early Blight');
    expect((await service.getPendingUploads()).length, 1,
        reason: 'a corrected label must be sent again');
    await service.close();
  });
}
