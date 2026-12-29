import 'dart:io';

import 'package:crop_disease_detector/config/app_config.dart';
import 'package:crop_disease_detector/config/disease_library.dart';
import 'package:crop_disease_detector/services/leaf_classifier.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every disease the app can diagnose has a library entry', () {
    final labels = File(AppConfig.labelsAsset)
        .readAsLinesSync()
        .where((line) => line.isNotEmpty)
        .toList();
    final missing = <String>[];
    for (final crop in AppConfig.diagnosableCrops) {
      final names = {
        for (final entry in diseaseLibrary[crop] ?? []) entry['name'],
      };
      for (var i = 0; i < labels.length; i++) {
        final scores = List.filled(labels.length, 0.0)..[i] = 1;
        final LeafPrediction result;
        try {
          result = interpretScores(scores, labels, crop: crop);
        } on ArgumentError {
          continue;
        }
        if (result.crop != crop || result.disease == 'Healthy') continue;
        if (!names.contains(result.disease)) {
          missing.add('$crop: ${result.disease}');
        }
      }
    }
    expect(missing.toSet(), isEmpty);
  });

  test('every entry has a description, symptoms and a severity', () {
    for (final diseases in diseaseLibrary.values) {
      for (final disease in diseases) {
        expect(disease['description'], isNotEmpty, reason: disease['name']);
        expect(disease['symptoms'], isNotEmpty, reason: disease['name']);
        expect(disease['severity'], inInclusiveRange(0.0, 1.0));
      }
    }
  });
}
