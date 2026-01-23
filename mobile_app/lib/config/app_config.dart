class AppConfig {
  static const String appName = 'Crop Disease Detector';
  static const String appVersion = '1.0.0';

  // API Configuration
  static const String apiBaseUrl = 'http://localhost:8000/api/v1';
  static const Duration apiTimeout = Duration(seconds: 30);

  // ML Model Configuration
  static const String modelFileName = 'crop_disease_model.tflite';
  static const String labelsFileName = 'disease_labels.txt';
  static const int inputImageSize = 224;
  static const double confidenceThreshold = 0.7;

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

  // Dataset Collection Settings
  static const bool enableDataCollection = true;
  static const String datasetName = 'Nepal Agricultural Disease Dataset (NADD)';
}
