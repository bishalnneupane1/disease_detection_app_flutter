import 'package:crop_disease_detector/services/treatment_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Diseases of the crops added later (rice, wheat, banana) that need
  // their own advice instead of the generic "ask an expert" fallback.
  const newCropDiseases = [
    'Bacterial Leaf Blight',
    'Brown Spot',
    'Tungro',
    'Dead Heart (Stem Borer)',
    'Rice Hispa (Insect)',
    'Yellow Rust',
    'Brown Rust',
    'Septoria Leaf Blotch',
    'Sigatoka',
    'Xanthomonas Wilt',
  ];

  for (final disease in newCropDiseases) {
    test('$disease has its own treatment advice', () async {
      final treatments =
          await TreatmentService().getTreatmentsForDisease(disease);

      expect(treatments, isNotEmpty);
      expect(treatments.where((t) => t.id.startsWith('default_')), isEmpty);
      for (final t in treatments) {
        expect(t.description, isNotEmpty);
        expect(t.sourceCitation, isNotEmpty);
      }
    });
  }

  test('an unknown disease falls back to general advice', () async {
    final treatments =
        await TreatmentService().getTreatmentsForDisease('Made Up Disease');

    expect(treatments.first.id, 'default_1');
  });
}
