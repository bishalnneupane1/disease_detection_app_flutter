import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' show basename;
import '../config/app_config.dart';
import '../models/models.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal()
      : baseUrl = AppConfig.apiBaseUrl,
        _client = http.Client();

  ApiService.custom({required this.baseUrl, required http.Client client})
      : _client = client;

  final String baseUrl;
  final http.Client _client;

  bool get isConfigured => baseUrl.isNotEmpty;

  Future<Map<String, dynamic>> predictDisease(
      File imageFile, String cropType) async {
    try {
      final uri = Uri.parse('$baseUrl/predict');
      final request = http.MultipartRequest('POST', uri);

      request.fields['crop_type'] = cropType;
      request.files.add(
        await http.MultipartFile.fromPath('image', imageFile.path),
      );

      final streamedResponse =
          await request.send().timeout(AppConfig.apiTimeout);
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Prediction failed: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('API Error: $e');
    }
  }

  Future<List<Treatment>> getTreatments(String diseaseId) async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/treatments/$diseaseId'),
          )
          .timeout(AppConfig.apiTimeout);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((e) => Treatment.fromJson(e)).toList();
      } else {
        throw Exception('Failed to fetch treatments');
      }
    } catch (e) {
      throw Exception('API Error: $e');
    }
  }

  Future<List<Disease>> getAllDiseases() async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/diseases'),
          )
          .timeout(AppConfig.apiTimeout);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((e) => Disease.fromJson(e)).toList();
      } else {
        throw Exception('Failed to fetch diseases');
      }
    } catch (e) {
      throw Exception('API Error: $e');
    }
  }

  Future<bool> submitResearchData(DiagnosisResult result) async {
    try {
      final response = await _client
          .post(
            Uri.parse('$baseUrl/dataset/submit'),
            headers: {'Content-Type': 'application/json'},
            // The photo stays on the phone, so send only its file name.
            body: json.encode({
              ...result.toJson(),
              'image_path': basename(result.imagePath),
            }),
          )
          .timeout(AppConfig.apiTimeout);

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      throw Exception('API Error: $e');
    }
  }
}
