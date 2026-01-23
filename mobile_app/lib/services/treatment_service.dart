import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/models.dart';

/// Service for providing scientifically validated treatment recommendations
class TreatmentService {
  static final TreatmentService _instance = TreatmentService._internal();
  factory TreatmentService() => _instance;
  TreatmentService._internal();

  Map<String, List<Treatment>>? _treatmentCache;

  /// Get treatments for a specific disease
  Future<List<Treatment>> getTreatmentsForDisease(String diseaseName) async {
    await _loadTreatments();

    final normalizedName = diseaseName.toLowerCase().trim();
    return _treatmentCache?[normalizedName] ??
        _getDefaultTreatments(diseaseName);
  }

  Future<void> _loadTreatments() async {
    if (_treatmentCache != null) return;

    try {
      final jsonString =
          await rootBundle.loadString('assets/data/treatments.json');
      final Map<String, dynamic> data = json.decode(jsonString);

      _treatmentCache = {};
      data.forEach((disease, treatments) {
        _treatmentCache![disease.toLowerCase()] =
            (treatments as List).map((t) => Treatment.fromJson(t)).toList();
      });
    } catch (e) {
      _treatmentCache = {};
      // Load default treatments if file not found
      _loadDefaultTreatments();
    }
  }

  void _loadDefaultTreatments() {
    _treatmentCache = {
      'late blight': [
        Treatment(
          id: 'lb_1',
          diseaseId: 'late_blight',
          name: 'Copper Fungicide (Bordeaux Mixture)',
          type: 'chemical',
          description: 'Apply copper-based fungicide as preventive treatment',
          dosage: '1% Bordeaux mixture (1kg CuSO4 + 1kg lime per 100L water)',
          applicationMethod: 'Foliar spray, ensure complete coverage',
          frequency: 'Every 7-10 days during wet conditions',
          precautions: [
            'Wear protective equipment',
            'Avoid spraying during heat'
          ],
          sourceCitation: 'FAO Plant Protection Guidelines',
        ),
        Treatment(
          id: 'lb_2',
          diseaseId: 'late_blight',
          name: 'Resistant Varieties',
          type: 'cultural',
          description: 'Plant late blight resistant potato/tomato varieties',
          applicationMethod: 'Use certified disease-free seeds',
          precautions: ['Rotate crops', 'Remove infected plants'],
          sourceCitation: 'Nepal MoALD - Agricultural Extension',
        ),
      ],
      'powdery mildew': [
        Treatment(
          id: 'pm_1',
          diseaseId: 'powdery_mildew',
          name: 'Sulfur Fungicide',
          type: 'chemical',
          description: 'Apply sulfur-based fungicide for control',
          dosage: '2-3g per liter of water',
          applicationMethod: 'Foliar spray in early morning or evening',
          frequency: 'Every 7-14 days',
          precautions: ['Do not apply when temperature exceeds 30°C'],
          sourceCitation: 'USDA Extension Services',
        ),
        Treatment(
          id: 'pm_2',
          diseaseId: 'powdery_mildew',
          name: 'Neem Oil Solution',
          type: 'organic',
          description: 'Organic alternative using neem oil',
          dosage: '5ml neem oil per liter + few drops soap',
          applicationMethod: 'Spray on affected leaves',
          frequency: 'Weekly application',
          sourceCitation: 'Organic Farming Guidelines',
        ),
      ],
      'bacterial wilt': [
        Treatment(
          id: 'bw_1',
          diseaseId: 'bacterial_wilt',
          name: 'Crop Rotation',
          type: 'cultural',
          description: 'Rotate with non-solanaceous crops for 3-4 years',
          applicationMethod: 'Plant cereals, legumes, or grasses',
          sourceCitation: 'Nepal MoALD Guidelines',
        ),
        Treatment(
          id: 'bw_2',
          diseaseId: 'bacterial_wilt',
          name: 'Resistant Varieties',
          type: 'cultural',
          description: 'Use grafted plants with resistant rootstocks',
          sourceCitation: 'AVRDC Research Publications',
        ),
      ],
      'rice blast': [
        Treatment(
          id: 'rb_1',
          diseaseId: 'rice_blast',
          name: 'Tricyclazole Fungicide',
          type: 'chemical',
          description: 'Systemic fungicide for rice blast control',
          dosage: '0.6g per liter of water',
          applicationMethod: 'Foliar spray at disease onset',
          frequency: 'Two applications, 7-10 days apart',
          precautions: ['Follow pre-harvest interval'],
          sourceCitation: 'IRRI Rice Knowledge Bank',
        ),
      ],
      'maize rust': [
        Treatment(
          id: 'mr_1',
          diseaseId: 'maize_rust',
          name: 'Triazole Fungicide',
          type: 'chemical',
          description: 'Apply propiconazole or tebuconazole',
          dosage: '1ml per liter of water',
          applicationMethod: 'Foliar spray when symptoms appear',
          sourceCitation: 'CIMMYT Maize Disease Guide',
        ),
      ],
    };
  }

  List<Treatment> _getDefaultTreatments(String diseaseName) {
    return [
      Treatment(
        id: 'default_1',
        diseaseId: 'unknown',
        name: 'Consult Agricultural Expert',
        type: 'cultural',
        description:
            'Contact your local agricultural extension office for specific guidance on "$diseaseName"',
        sourceCitation: 'General Recommendation',
      ),
      Treatment(
        id: 'default_2',
        diseaseId: 'unknown',
        name: 'Remove Infected Plants',
        type: 'cultural',
        description:
            'Remove and destroy severely infected plant parts to prevent spread',
        sourceCitation: 'General Plant Protection',
      ),
    ];
  }

  /// Get all available diseases with treatments
  Future<List<String>> getDiseasesWithTreatments() async {
    await _loadTreatments();
    return _treatmentCache?.keys.toList() ?? [];
  }
}
