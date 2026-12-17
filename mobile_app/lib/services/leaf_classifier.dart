import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

import '../config/app_config.dart';

/// What the model saw in one leaf photo.
class LeafPrediction {
  final String crop;
  final String disease;
  final double confidence;

  /// False when the photo should not be used to name a disease.
  final bool isConclusive;

  const LeafPrediction({
    required this.crop,
    required this.disease,
    required this.confidence,
    required this.isConclusive,
  });
}

/// Classifies leaf photos on the device, without internet access.
class LeafClassifier {
  Future<void>? _loading;
  late final Uint8List _model;
  late final List<String> _labels;

  Future<void> _load() async {
    final model = await rootBundle.load(AppConfig.modelAsset);
    final labels = await rootBundle.loadString(AppConfig.labelsAsset);
    _model = model.buffer.asUint8List(model.offsetInBytes, model.lengthInBytes);
    _labels = labels
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
  }

  /// Pass [crop] when the user chose one, or null to detect it.
  Future<LeafPrediction> classify(Uint8List photo, {String? crop}) async {
    await (_loading ??= _load());
    final model = _model;
    final labelCount = _labels.length;
    final scores = await Isolate.run(() => _runModel(model, photo, labelCount));
    return interpretScores(scores, _labels, crop: crop);
  }
}

List<double> _runModel(Uint8List model, Uint8List photo, int labelCount) {
  const size = AppConfig.inputImageSize;
  final input = photoToInput(photo, size);
  final interpreter = Interpreter.fromBuffer(model);
  try {
    final output = [List<double>.filled(labelCount, 0)];
    interpreter.run(input.buffer.asUint8List(), output);
    return output.first;
  } finally {
    interpreter.close();
  }
}

/// Crops the middle square of a photo, as in training, and scales pixels to
/// the range 0 to 1.
Float32List photoToInput(Uint8List photo, int size) {
  img.Image? decoded;
  try {
    decoded = img.decodeImage(photo);
  } catch (_) {
    decoded = null;
  }
  if (decoded == null) {
    throw const FormatException('This file could not be read as a photo.');
  }
  final upright = img.bakeOrientation(decoded);
  final side = math.min(upright.width, upright.height);
  final square = img.copyResize(
    img.copyCrop(
      upright,
      x: (upright.width - side) ~/ 2,
      y: (upright.height - side) ~/ 2,
      width: side,
      height: side,
    ),
    width: size,
    height: size,
    interpolation: img.Interpolation.average,
  );

  final input = Float32List(size * size * 3);
  var i = 0;
  for (final pixel in square) {
    input[i++] = pixel.rNormalized.toDouble();
    input[i++] = pixel.gNormalized.toDouble();
    input[i++] = pixel.bNormalized.toDouble();
  }
  return input;
}

/// Turns raw model scores into a crop and disease.
LeafPrediction interpretScores(
  List<double> scores,
  List<String> labels, {
  String? crop,
}) {
  final candidates = [
    for (var i = 0; i < labels.length; i++)
      if (crop == null || _cropOf(labels[i]) == crop) i,
  ];
  if (candidates.isEmpty) {
    throw ArgumentError.value(
        crop, 'crop', 'The model does not know this crop');
  }

  final best = candidates.reduce((a, b) => scores[a] >= scores[b] ? a : b);
  final cropScore = candidates.fold(0.0, (sum, i) => sum + scores[i]);
  final confidence = scores[best] / math.max(cropScore, 1e-9);

  // With one class there is nothing to compare, so the answer means nothing.
  final bestCrop = _cropOf(labels[best]);
  final hasAlternatives =
      labels.where((label) => _cropOf(label) == bestCrop).length > 1;

  return LeafPrediction(
    crop: bestCrop,
    disease: _diseaseOf(labels[best]),
    confidence: confidence,
    isConclusive: hasAlternatives &&
        confidence >= AppConfig.confidenceThreshold &&
        cropScore >= AppConfig.minimumCropScore,
  );
}

/// Model class prefix to the crop name used in the app.
const _crops = {
  'Cherry_(including_sour)': 'Cherry',
  'Corn_(maize)': 'Maize',
  'Orange': 'Citrus',
  'Pepper,_bell': 'Pepper',
};

/// Model class to the disease name used in the library and treatment data.
const _diseases = {
  'Apple___Cedar_apple_rust': 'Cedar Apple Rust',
  'Corn_(maize)___Cercospora_leaf_spot Gray_leaf_spot': 'Gray Leaf Spot',
  'Corn_(maize)___Common_rust_': 'Maize Rust',
  'Corn_(maize)___Northern_Leaf_Blight': 'Northern Corn Leaf Blight',
  'Grape___Esca_(Black_Measles)': 'Esca (Black Measles)',
  'Grape___Leaf_blight_(Isariopsis_Leaf_Spot)': 'Isariopsis Leaf Spot',
  'Orange___Haunglongbing_(Citrus_greening)': 'Citrus Greening (HLB)',
  'Rice___Blast': 'Rice Blast',
  'Rice___Dead_heart': 'Dead Heart (Stem Borer)',
  'Rice___Hispa': 'Rice Hispa (Insect)',
  'Wheat___Septoria': 'Septoria Leaf Blotch',
  'Tomato___Spider_mites Two-spotted_spider_mite': 'Two-Spotted Spider Mite',
  'Tomato___Tomato_Yellow_Leaf_Curl_Virus': 'Tomato Yellow Leaf Curl',
  'Tomato___Tomato_mosaic_virus': 'Tomato Mosaic Virus',
};

String _cropOf(String label) {
  final prefix = label.split('___').first;
  return _crops[prefix] ?? prefix;
}

String _diseaseOf(String label) {
  final named = _diseases[label];
  if (named != null) return named;
  return label
      .split('___')
      .last
      .split('_')
      .where((word) => word.isNotEmpty)
      .map((word) => word[0].toUpperCase() + word.substring(1).toLowerCase())
      .join(' ');
}
