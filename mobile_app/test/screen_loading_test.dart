import 'package:crop_disease_detector/models/models.dart';
import 'package:crop_disease_detector/providers/app_state.dart';
import 'package:crop_disease_detector/screens/contribute_screen.dart';
import 'package:crop_disease_detector/screens/heatmap_screen.dart';
import 'package:crop_disease_detector/services/database_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

class FakeDatabase extends Fake implements DatabaseService {
  @override
  Future<List<DiagnosisResult>> getAllDiagnoses() async => [
        for (final (disease, isDemo) in [
          ('Late Blight', false),
          ('Early Blight', true),
        ])
          DiagnosisResult(
            imagePath: '',
            predictedDisease: disease,
            confidence: 0.9,
            cropType: 'Tomato',
            isDemo: isDemo,
          ),
      ];
}

void main() {
  Future<void> open(WidgetTester tester, Widget screen) async {
    tester.view.physicalSize = const Size(1080, 4000);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ChangeNotifierProvider(
      create: (_) => AppState(database: FakeDatabase()),
      child: MaterialApp(home: screen),
    ));
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(seconds: 2));
  }

  testWidgets('contribute screen lists scans without visiting history first',
      (tester) async {
    await open(tester, const ContributeScreen());
    expect(find.text('Late Blight'), findsOneWidget);
    expect(find.text('Early Blight'), findsNothing, reason: 'demo result');
  });

  testWidgets('heatmap opens without errors', (tester) async {
    await open(tester, const HeatmapScreen());
    expect(tester.takeException(), isNull);
    expect(find.text('No GPS-tagged diagnoses'), findsOneWidget);
  });
}
