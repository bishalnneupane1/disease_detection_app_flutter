import 'dart:io';

import 'package:crop_disease_detector/config/app_config.dart';
import 'package:crop_disease_detector/services/leaf_classifier.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final labels = File(AppConfig.labelsAsset)
      .readAsLinesSync()
      .where((line) => line.isNotEmpty)
      .toList();

  Set<String> diseasesOf(String crop) => {
        for (var i = 0; i < labels.length; i++)
          interpretScores(
            List.filled(labels.length, 0.0)..[i] = 1,
            labels,
            crop: crop,
          ).disease,
      };

  test('the model and its labels are part of the app', () {
    expect(File(AppConfig.modelAsset).lengthSync(), greaterThan(1000000));
    expect(labels, hasLength(59));
  });

  test('every crop on offer is known both healthy and diseased', () {
    for (final crop in AppConfig.diagnosableCrops) {
      final diseases = diseasesOf(crop);
      expect(diseases, contains('Healthy'), reason: crop);
      expect(diseases.length, greaterThan(1), reason: crop);
    }
  });

  test('crops on trial are crops on offer', () {
    expect(AppConfig.diagnosableCrops, containsAll(AppConfig.trialCrops));
  });
}
