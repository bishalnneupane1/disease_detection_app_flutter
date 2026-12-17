import 'package:uuid/uuid.dart';

class DiagnosisResult {
  /// Shown instead of a disease when the model was not sure enough.
  static const inconclusiveLabel = 'Not sure';

  final String id;
  final String imagePath;
  final String predictedDisease;
  final double confidence;
  final String cropType;
  final DateTime timestamp;
  final double? latitude;
  final double? longitude;
  final String? farmerConfirmedLabel;
  final bool isValidated;
  final Map<String, dynamic>? environmentalMetadata;

  /// True for placeholder results saved before the app had a model.
  final bool isDemo;

  DiagnosisResult({
    String? id,
    required this.imagePath,
    required this.predictedDisease,
    required this.confidence,
    required this.cropType,
    DateTime? timestamp,
    this.latitude,
    this.longitude,
    this.farmerConfirmedLabel,
    this.isValidated = false,
    this.environmentalMetadata,
    this.isDemo = false,
  })  : id = id ?? const Uuid().v4(),
        timestamp = timestamp ?? DateTime.now();

  factory DiagnosisResult.fromJson(Map<String, dynamic> json) {
    return DiagnosisResult(
      id: json['id'],
      imagePath: json['image_path'] ?? '',
      predictedDisease: json['predicted_disease'] ?? '',
      confidence: (json['confidence'] ?? 0.0).toDouble(),
      cropType: json['crop_type'] ?? '',
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'])
          : DateTime.now(),
      latitude: json['latitude']?.toDouble(),
      longitude: json['longitude']?.toDouble(),
      farmerConfirmedLabel: json['farmer_confirmed_label'],
      isValidated: json['is_validated'] ?? false,
      environmentalMetadata: json['environmental_metadata'],
      isDemo: json['is_demo'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'image_path': imagePath,
      'predicted_disease': predictedDisease,
      'confidence': confidence,
      'crop_type': cropType,
      'timestamp': timestamp.toIso8601String(),
      'latitude': latitude,
      'longitude': longitude,
      'farmer_confirmed_label': farmerConfirmedLabel,
      'is_validated': isValidated,
      'environmental_metadata': environmentalMetadata,
      'is_demo': isDemo,
    };
  }

  DiagnosisResult copyWith({
    String? farmerConfirmedLabel,
    bool? isValidated,
  }) {
    return DiagnosisResult(
      id: id,
      imagePath: imagePath,
      predictedDisease: predictedDisease,
      confidence: confidence,
      cropType: cropType,
      timestamp: timestamp,
      latitude: latitude,
      longitude: longitude,
      farmerConfirmedLabel: farmerConfirmedLabel ?? this.farmerConfirmedLabel,
      isValidated: isValidated ?? this.isValidated,
      environmentalMetadata: environmentalMetadata,
      isDemo: isDemo,
    );
  }

  bool get isHealthy => predictedDisease.toLowerCase() == 'healthy';
  bool get isInconclusive => predictedDisease == inconclusiveLabel;
  bool get isDisease => !isHealthy && !isInconclusive;

  String get confidencePercentage =>
      '${(confidence * 100).toStringAsFixed(1)}%';

  bool get isHighConfidence => confidence >= 0.8;
  bool get isMediumConfidence => confidence >= 0.5 && confidence < 0.8;
  bool get isLowConfidence => confidence < 0.5;
}
