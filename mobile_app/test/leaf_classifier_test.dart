import 'package:crop_disease_detector/services/leaf_classifier.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

const labels = [
  'Apple___healthy',
  'Corn_(maize)___Common_rust_',
  'Potato___Early_blight',
  'Potato___Late_blight',
  'Tomato___Late_blight',
  'Tomato___healthy',
];

void main() {
  group('interpretScores', () {
    test('uses the names shown in the disease library', () {
      const maize = [...labels, 'Corn_(maize)___healthy'];
      final result = interpretScores([0, 1, 0, 0, 0, 0, 0], maize);
      expect(result.crop, 'Maize');
      expect(result.disease, 'Maize Rust');
      expect(result.confidence, closeTo(1, 1e-9));
      expect(result.isConclusive, isTrue);
    });

    test('names rice, wheat and banana diseases as the library does', () {
      const names = {
        'Rice___Blast': 'Rice Blast',
        'Rice___Brown_spot': 'Brown Spot',
        'Rice___Bacterial_leaf_blight': 'Bacterial Leaf Blight',
        'Rice___Hispa': 'Rice Hispa (Insect)',
        'Rice___Dead_heart': 'Dead Heart (Stem Borer)',
        'Wheat___Septoria': 'Septoria Leaf Blotch',
        'Wheat___Yellow_rust': 'Yellow Rust',
        'Banana___Sigatoka': 'Sigatoka',
      };
      final all = [...names.keys];
      for (var i = 0; i < all.length; i++) {
        final scores = List.filled(all.length, 0.0)..[i] = 1;
        expect(interpretScores(scores, all).disease, names[all[i]]);
      }
    });

    test('names the crop itself when no crop is chosen', () {
      final result = interpretScores([0, 0, 0, 0.1, 0.8, 0.1], labels);
      expect(result.crop, 'Tomato');
      expect(result.disease, 'Late Blight');
    });

    test('only considers diseases of the chosen crop', () {
      final result =
          interpretScores([0, 0, 0.1, 0.35, 0.55, 0], labels, crop: 'Potato');
      expect(result.crop, 'Potato');
      expect(result.disease, 'Late Blight');
      expect(result.confidence, closeTo(0.35 / 0.45, 1e-9));
    });

    test('is inconclusive when the photo does not look like the chosen crop',
        () {
      final result =
          interpretScores([0.97, 0, 0, 0.03, 0, 0], labels, crop: 'Potato');
      expect(result.isConclusive, isFalse);
    });

    test('is inconclusive when no class stands out', () {
      final result =
          interpretScores([0.2, 0.2, 0.15, 0.15, 0.15, 0.15], labels);
      expect(result.isConclusive, isFalse);
    });

    test('is inconclusive for a crop with only one class to choose from', () {
      const squash = [...labels, 'Squash___Powdery_mildew'];
      final result = interpretScores([0, 0, 0, 0, 0, 0, 1], squash);
      expect(result.crop, 'Squash');
      expect(result.isConclusive, isFalse);
    });

    test('rejects a crop the model was not trained on', () {
      expect(
          () => interpretScores([1, 0, 0, 0, 0, 0], labels, crop: 'Cucumber'),
          throwsArgumentError);
    });
  });

  test('photoToInput crops the middle square and scales pixels to 0..1', () {
    final photo = img.Image(width: 300, height: 100);
    img.fill(photo, color: img.ColorRgb8(0, 0, 0));
    img.fillRect(photo,
        x1: 100, y1: 0, x2: 199, y2: 99, color: img.ColorRgb8(255, 0, 0));

    final input = photoToInput(img.encodePng(photo), 10);

    expect(input.length, 10 * 10 * 3);
    for (var i = 0; i < input.length; i += 3) {
      expect(input[i], closeTo(1, 0.01));
      expect(input[i + 1], closeTo(0, 0.01));
    }
  });

  test('photoToInput blends fine detail instead of picking single pixels', () {
    final photo = img.Image(width: 400, height: 400);
    for (final pixel in photo) {
      final value = (pixel.x + pixel.y).isEven ? 255 : 0;
      pixel.setRgb(value, value, value);
    }

    final input = photoToInput(img.encodePng(photo), 224);

    for (final value in input) {
      expect(value, closeTo(0.5, 0.15));
    }
  });

  test('photoToInput rejects a file that is not a photo', () {
    expect(
        () => photoToInput(
            img.encodePng(img.Image(width: 1, height: 1)).sublist(0, 4), 10),
        throwsFormatException);
  });
}
