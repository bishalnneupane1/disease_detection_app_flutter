class AppConfig {
  static const String appName = 'Crop Disease Detector';
  static const String appVersion = '1.0.0';

  // API Configuration
  // Set at build time: --dart-define=API_BASE_URL=https://your-server/api/v1
  // Empty means confirmed diagnoses stay on the phone.
  static const String apiBaseUrl = String.fromEnvironment('API_BASE_URL');
  static const Duration apiTimeout = Duration(seconds: 30);

  // ML Model Configuration
  static const String modelAsset =
      'assets/models/crop_disease_model.tflite';
  static const String labelsAsset = 'assets/models/disease_labels.txt';
  static const int inputImageSize = 224;
  /// Below this, the app says it is not sure instead of naming a disease.
  static const double confidenceThreshold = 0.6;

  /// Share of the model's score the chosen crop needs for a result to count.
  static const double minimumCropScore = 0.2;

  // Supported Crops
  static const List<String> supportedCrops = [
    'Rice',
    'Maize',
    'Tomato',
    'Potato',
    'Apple',
    'Grape',
    'Wheat',
    'Cucumber',
    'Pepper',
    'Citrus',
    'Banana',
  ];

  /// Crops the model knows in both healthy and diseased form.
  static const List<String> diagnosableCrops = [
    'Tomato',
    'Potato',
    'Maize',
    'Apple',
    'Grape',
    'Pepper',
    'Peach',
    'Cherry',
    'Strawberry',
    'Rice',
    'Wheat',
    'Banana',
  ];

  /// Crops without good results on photos from farms the model never saw.
  /// Scores are in the README. Remove a crop here once it has proved itself.
  static const List<String> trialCrops = [
    'Tomato',
    'Potato',
    'Maize',
    'Peach',
    'Cherry',
    'Strawberry',
    'Rice',
    'Wheat',
    'Banana',
  ];

  // Dataset Collection Settings
  static const bool enableDataCollection = true;
  static const String datasetName = 'Nepal Agricultural Disease Dataset (NADD)';
}
