import 'dart:io';
import 'package:flutter/foundation.dart';
import '../models/models.dart';
import '../services/services.dart';

class AppState extends ChangeNotifier {
  AppState({
    DatabaseService? database,
    LocationService? location,
    LeafClassifier? classifier,
    ApiService? api,
  })  : _dbService = database ?? DatabaseService(),
        _locationService = location ?? LocationService(),
        _classifier = classifier ?? LeafClassifier(),
        _api = api ?? ApiService();

  final DatabaseService _dbService;
  final LocationService _locationService;
  final LeafClassifier _classifier;
  final ApiService _api;
  final TreatmentService _treatmentService = TreatmentService();

  // State
  List<DiagnosisResult> _recentDiagnoses = [];
  List<DiagnosisResult> _allDiagnoses = [];
  DiagnosisResult? _currentDiagnosis;
  List<Treatment> _currentTreatments = [];
  bool _isLoading = false;
  String? _error;
  Map<String, int> _statistics = {};

  // Getters
  List<DiagnosisResult> get recentDiagnoses => _recentDiagnoses;
  List<DiagnosisResult> get allDiagnoses => _allDiagnoses;
  DiagnosisResult? get currentDiagnosis => _currentDiagnosis;
  List<Treatment> get currentTreatments => _currentTreatments;
  bool get isLoading => _isLoading;
  String? get error => _error;
  Map<String, int> get statistics => _statistics;
  int get totalScans => _statistics.values.fold(0, (a, b) => a + b);
  int get diseasesFound => _statistics.keys
      .where((name) =>
          name.toLowerCase() != 'healthy' &&
          name != DiagnosisResult.inconclusiveLabel)
      .length;

  // Initialize
  Future<void> initialize() async {
    await loadRecentDiagnoses();
    await loadStatistics();
    await _uploadPending();
  }

  /// False when confirmed diagnoses stay on the phone.
  bool get uploadsContributions => _api.isConfigured;

  // Send confirmed scans to the server. Returns true when none are left.
  // Scans that fail stay pending and are tried again at the next start.
  Future<bool> _uploadPending() async {
    if (!_api.isConfigured) return false;
    try {
      for (final diagnosis in await _dbService.getPendingUploads()) {
        if (!await _api.submitResearchData(diagnosis)) return false;
        await _dbService.markUploaded(diagnosis.id);
      }
      return true;
    } catch (e) {
      debugPrint('Upload postponed: $e');
      return false;
    }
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

  // Classify a leaf photo on the device. Pass no crop to detect it.
  Future<DiagnosisResult?> diagnoseImage(File imageFile, {String? crop}) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final prediction =
          await _classifier.classify(await imageFile.readAsBytes(), crop: crop);
      final position = await _locationService.getCurrentPosition();
      final savedPath = await _dbService.saveImage(imageFile);

      final result = DiagnosisResult(
        imagePath: savedPath,
        predictedDisease: prediction.isConclusive
            ? prediction.disease
            : DiagnosisResult.inconclusiveLabel,
        confidence: prediction.confidence,
        cropType: prediction.crop,
        latitude: position?.latitude,
        longitude: position?.longitude,
      );

      await _dbService.saveDiagnosis(result);
      _currentDiagnosis = result;
      _currentTreatments = result.isDisease
          ? await _treatmentService
              .getTreatmentsForDisease(result.predictedDisease)
          : [];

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
  // Returns true when it also reached the server.
  Future<bool> confirmDiagnosisLabel(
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
      await loadAllDiagnoses();
      return await _uploadPending();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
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
