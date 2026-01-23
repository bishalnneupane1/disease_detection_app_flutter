import 'package:uuid/uuid.dart';

class Disease {
  final String id;
  final String name;
  final String crop;
  final String description;
  final List<String> symptoms;
  final List<String> causes;
  final String imageUrl;
  final double severity; // 0.0 to 1.0

  Disease({
    required this.id,
    required this.name,
    required this.crop,
    required this.description,
    required this.symptoms,
    required this.causes,
    this.imageUrl = '',
    this.severity = 0.5,
  });

  factory Disease.fromJson(Map<String, dynamic> json) {
    return Disease(
      id: json['id'] ?? const Uuid().v4(),
      name: json['name'] ?? '',
      crop: json['crop'] ?? '',
      description: json['description'] ?? '',
      symptoms: List<String>.from(json['symptoms'] ?? []),
      causes: List<String>.from(json['causes'] ?? []),
      imageUrl: json['image_url'] ?? '',
      severity: (json['severity'] ?? 0.5).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'crop': crop,
      'description': description,
      'symptoms': symptoms,
      'causes': causes,
      'image_url': imageUrl,
      'severity': severity,
    };
  }
}
