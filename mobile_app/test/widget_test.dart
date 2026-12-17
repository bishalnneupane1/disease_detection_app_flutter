import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:crop_disease_detector/main.dart';

void main() {
  testWidgets('home screen offers every main feature', (tester) async {
    tester.view.physicalSize = const Size(1080, 4000);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const CropDiseaseDetectorApp());
    await tester.pump(const Duration(seconds: 2));

    for (final feature in [
      'Diagnosis History',
      'Disease Library',
      'Contribute to Research',
      'Disease Heatmap',
      'Weather & Risk',
    ]) {
      expect(find.text(feature), findsOneWidget);
    }
    // Once in the feature list and once on the floating button.
    expect(find.text('Scan Leaf'), findsNWidgets(2));
  });
}
