import 'package:crop_disease_detector/models/models.dart';
import 'package:crop_disease_detector/providers/app_state.dart';
import 'package:crop_disease_detector/screens/home_screen.dart';
import 'package:crop_disease_detector/screens/result_screen.dart';
import 'package:crop_disease_detector/services/database_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

class FakeDatabase extends Fake implements DatabaseService {
  @override
  Future<List<DiagnosisResult>> getRecentDiagnoses({int limit = 5}) async => [
        DiagnosisResult(
          imagePath: '',
          predictedDisease: 'Xanthomonas Wilt',
          confidence: 0.9,
          cropType: 'Banana',
        ),
      ];

  @override
  Future<Map<String, int>> getDiseaseStatistics() async => {};
}

void main() {
  testWidgets('tapping a recent scan on the home screen opens its result',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 4000);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ChangeNotifierProvider(
      create: (_) => AppState(database: FakeDatabase()),
      child: const MaterialApp(home: HomeScreen()),
    ));
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(seconds: 2));

    await tester.tap(find.text('Xanthomonas Wilt'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(ResultScreen), findsOneWidget);
    // Let the result screen's delayed animations finish.
    await tester.pump(const Duration(seconds: 5));
  });
}
