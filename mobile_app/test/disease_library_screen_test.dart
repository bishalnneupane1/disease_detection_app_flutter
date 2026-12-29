import 'package:crop_disease_detector/config/disease_library.dart';
import 'package:crop_disease_detector/screens/disease_library_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('every crop in the library has its own icon', (tester) async {
    tester.view.physicalSize = const Size(1080, 4000);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: DiseaseLibraryScreen()));
    await tester.pump(const Duration(seconds: 2));

    for (final crop in diseaseLibrary.keys) {
      final disease = diseaseLibrary[crop]!.first['name'] as String;
      await tester.enterText(find.byType(TextField), disease);
      await tester.pump(const Duration(seconds: 2));

      expect(find.text(crop), findsWidgets, reason: disease);
      expect(find.text('🌱'), findsNothing, reason: crop);
    }
  });
}
