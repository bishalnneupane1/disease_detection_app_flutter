class Treatment {
  final String id;
  final String diseaseId;
  final String name;
  final String type; // organic, chemical, cultural
  final String description;
  final String dosage;
  final String applicationMethod;
  final String frequency;
  final List<String> precautions;
  final String sourceCitation;

  Treatment({
    required this.id,
    required this.diseaseId,
    required this.name,
    required this.type,
    required this.description,
    this.dosage = '',
    this.applicationMethod = '',
    this.frequency = '',
    this.precautions = const [],
    this.sourceCitation = '',
  });

  factory Treatment.fromJson(Map<String, dynamic> json) {
    return Treatment(
      id: json['id'] ?? '',
      diseaseId: json['disease_id'] ?? '',
      name: json['name'] ?? '',
      type: json['type'] ?? 'chemical',
      description: json['description'] ?? '',
      dosage: json['dosage'] ?? '',
      applicationMethod: json['application_method'] ?? '',
      frequency: json['frequency'] ?? '',
      precautions: List<String>.from(json['precautions'] ?? []),
      sourceCitation: json['source_citation'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'disease_id': diseaseId,
      'name': name,
      'type': type,
      'description': description,
      'dosage': dosage,
      'application_method': applicationMethod,
      'frequency': frequency,
      'precautions': precautions,
      'source_citation': sourceCitation,
    };
  }

  String get typeIcon {
    switch (type.toLowerCase()) {
      case 'organic':
        return '🌿';
      case 'chemical':
        return '🧪';
      case 'cultural':
        return '🌾';
      default:
        return '💊';
    }
  }
}
