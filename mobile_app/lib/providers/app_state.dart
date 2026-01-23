import 'dart:io';
import 'package:flutter/foundation.dart';
import '../models/models.dart';
import '../services/services.dart';

class AppState extends ChangeNotifier {
  final DatabaseService _dbService = DatabaseService();
  final LocationService _locationService = LocationService();
  final TreatmentService _treatmentService = TreatmentService();

  // State
  List<DiagnosisResult> _recentDiagnoses = [];
  List<DiagnosisResult> _allDiagnoses = [];
  DiagnosisResult? _currentDiagnosis;
  List<Treatment> _currentTreatments = [];
  bool _isLoading = false;
  String? _error;
  String _selectedCrop = 'Tomato';
  bool _autoDetectCrop = false;
  Map<String, int> _statistics = {};

  // Getters
  List<DiagnosisResult> get recentDiagnoses => _recentDiagnoses;
  List<DiagnosisResult> get allDiagnoses => _allDiagnoses;
  DiagnosisResult? get currentDiagnosis => _currentDiagnosis;
  List<Treatment> get currentTreatments => _currentTreatments;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get selectedCrop => _selectedCrop;
  bool get autoDetectCrop => _autoDetectCrop;
  Map<String, int> get statistics => _statistics;

  // Initialize
  Future<void> initialize() async {
    await loadRecentDiagnoses();
    await loadStatistics();
  }

  // Load recent diagnoses
  Future<void> loadRecentDiagnoses() async {
    try {
      _recentDiagnoses = await _dbService.getRecentDiagnoses(limit: 5);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  // Load all diagnoses
  Future<void> loadAllDiagnoses() async {
    try {
      _isLoading = true;
      notifyListeners();

      _allDiagnoses = await _dbService.getAllDiagnoses();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _error = e.toString();
      notifyListeners();
    }
  }

  // Load statistics
  Future<void> loadStatistics() async {
    try {
      _statistics = await _dbService.getDiseaseStatistics();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
    }
  }

  // Set selected crop
  void setSelectedCrop(String crop) {
    _selectedCrop = crop;
    notifyListeners();
  }

  // Set auto-detect crop mode
  void setAutoDetectCrop(bool autoDetect) {
    _autoDetectCrop = autoDetect;
    notifyListeners();
  }

  // Perform diagnosis (mock for now, will integrate TFLite later)
  Future<DiagnosisResult?> diagnoseImage(File imageFile) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      // Get location
      final position = await _locationService.getCurrentPosition();

      // Save image locally
      final savedPath = await _dbService.saveImage(imageFile);

      // Mock prediction (will be replaced with TFLite inference)
      final mockDiseases = [
        'Late Blight',
        'Powdery Mildew',
        'Bacterial Wilt',
        'Healthy',
        'Early Blight',
        'Leaf Mold',
      ];
      final mockDisease =
          mockDiseases[DateTime.now().second % mockDiseases.length];
      final mockConfidence = 0.75 + (DateTime.now().millisecond % 250) / 1000;

      // Create diagnosis result
      final result = DiagnosisResult(
        imagePath: savedPath,
        predictedDisease: mockDisease,
        confidence: mockConfidence,
        cropType: _selectedCrop,
        latitude: position?.latitude,
        longitude: position?.longitude,
      );

      // Save to database
      await _dbService.saveDiagnosis(result);

      // Set current diagnosis
      _currentDiagnosis = result;

      // Load treatments
      _currentTreatments =
          await _treatmentService.getTreatmentsForDisease(mockDisease);

      // Refresh recent diagnoses
      await loadRecentDiagnoses();
      await loadStatistics();

      _isLoading = false;
      notifyListeners();

      return result;
    } catch (e) {
      _isLoading = false;
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  // Update diagnosis with farmer confirmation
  Future<void> confirmDiagnosisLabel(
      String diagnosisId, String confirmedLabel) async {
    try {
      await _dbService.updateDiagnosisLabel(diagnosisId, confirmedLabel);

      if (_currentDiagnosis?.id == diagnosisId) {
        _currentDiagnosis = _currentDiagnosis!.copyWith(
          farmerConfirmedLabel: confirmedLabel,
          isValidated: true,
        );
      }

      await loadRecentDiagnoses();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  // Get treatments for a disease
  Future<void> loadTreatments(String diseaseName) async {
    try {
      _isLoading = true;
      notifyListeners();

      _currentTreatments =
          await _treatmentService.getTreatmentsForDisease(diseaseName);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _error = e.toString();
      notifyListeners();
    }
  }

  // Clear current diagnosis
  void clearCurrentDiagnosis() {
    _currentDiagnosis = null;
    _currentTreatments = [];
    notifyListeners();
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Get total diagnoses count
  Future<int> getTotalDiagnoses() async {
    return await _dbService.getTotalDiagnoses();
  }

  // Delete diagnosis
  Future<void> deleteDiagnosis(String id) async {
    try {
      await _dbService.deleteDiagnosis(id);
      await loadRecentDiagnoses();
      await loadAllDiagnoses();
      await loadStatistics();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }
}
