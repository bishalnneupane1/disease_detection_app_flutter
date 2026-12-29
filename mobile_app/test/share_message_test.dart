import 'package:crop_disease_detector/models/models.dart';
import 'package:crop_disease_detector/services/share_message.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  DiagnosisResult scan(String disease, String crop) => DiagnosisResult(
        imagePath: '',
        predictedDisease: disease,
        confidence: 0.913,
        cropType: crop,
        timestamp: DateTime(2026, 12, 17, 9, 5),
        latitude: 28.2096,
        longitude: 83.9856,
      );

  test('names the crop, result, time and the need to check it', () {
    final text = shareMessage(scan('Yellow Rust', 'Wheat'));
    expect(text, contains('Crop: Wheat'));
    expect(text, contains('Result: Yellow Rust (91% sure)'));
    expect(text, contains('17/12/2026 09:05'));
    expect(text, contains('agricultural office'));
  });

  test('says when the crop is still on trial', () {
    expect(shareMessage(scan('Yellow Rust', 'Wheat')), contains('on trial'));
    expect(
        shareMessage(scan('Apple Scab', 'Apple')), isNot(contains('on trial')));
  });

  test('an unsure result has no percentage', () {
    final text = shareMessage(scan(DiagnosisResult.inconclusiveLabel, 'Rice'));
    expect(text, contains('Result: Not sure'));
    expect(text, isNot(contains('%')));
  });

  test('does not give away where the farm is', () {
    final text = shareMessage(scan('Yellow Rust', 'Wheat'));
    expect(text, isNot(contains('28.2')));
    expect(text, isNot(contains('83.9')));
  });
}
