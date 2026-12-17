import 'package:crop_disease_detector/models/models.dart';
import 'package:crop_disease_detector/providers/app_state.dart';
import 'package:crop_disease_detector/screens/result_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  Future<void> show(WidgetTester tester, DiagnosisResult diagnosis) async {
    tester.view.physicalSize = const Size(1080, 4000);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ChangeNotifierProvider(
      create: (_) => AppState(),
      child: MaterialApp(home: ResultScreen(diagnosis: diagnosis)),
    ));
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)));
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(seconds: 2));
  }

  DiagnosisResult result(String disease, {bool isDemo = false}) =>
      DiagnosisResult(
        imagePath: '',
        predictedDisease: disease,
        confidence: 0.9,
        cropType: 'Tomato',
        isDemo: isDemo,
      );

  testWidgets('a real result shows treatments and asks to confirm first',
      (tester) async {
    await show(tester, result('Late Blight'));
    expect(find.text('Treatment Recommendations'), findsOneWidget);
    expect(find.textContaining('agricultural office'), findsOneWidget);
    expect(find.textContaining('demo result'), findsNothing);
  });

  testWidgets('a demo result is labelled and shows no treatments',
      (tester) async {
    await show(tester, result('Late Blight', isDemo: true));
    expect(find.textContaining('demo result'), findsOneWidget);
    expect(find.text('Treatment Recommendations'), findsNothing);
    expect(find.text('Help Build NADD Dataset'), findsNothing);
  });

  testWidgets('an unsure result gives photo tips and no treatments',
      (tester) async {
    await show(tester, result(DiagnosisResult.inconclusiveLabel));
    expect(find.text('Not sure'), findsOneWidget);
    expect(find.textContaining('Take another photo'), findsOneWidget);
    expect(find.text('Treatment Recommendations'), findsNothing);
  });
}
