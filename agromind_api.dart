import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import '../models/models.dart';

class AgroMindApi {
  final String baseUrl;

  AgroMindApi({required this.baseUrl});

  // --- Decision Support Endpoint ---
  Future<DecisionOutput> getDecisionSupport(DecisionInput input) async {
    final url = Uri.parse('$baseUrl/decision_support');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(input.toJson()),
    );

    if (response.statusCode == 200) {
      return DecisionOutput.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to get decision support: ${response.body}');
    }
  }

  // --- Crop Monitoring & Diagnosis Endpoint ---
  Future<DiagnosisOutput> diagnoseCropImage(XFile imageFile) async {
    final url = Uri.parse('$baseUrl/diagnose_crop_image');
    var request = http.MultipartRequest('POST', url)
      ..files.add(await http.MultipartFile.fromPath(
        'file',
        imageFile.path,
      ));

    var streamedResponse = await request.send();
    var response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {
      return DiagnosisOutput.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to diagnose image: ${response.body}');
    }
  }

  // --- Predictive Insights Endpoint ---
  Future<PredictionOutput> predictYield(PredictionInput input) async {
    final url = Uri.parse('$baseUrl/predict_yield');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(input.toJson()),
    );

    if (response.statusCode == 200) {
      return PredictionOutput.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to predict yield: ${response.body}');
    }
  }

  // --- Context-Aware Interface Endpoint (LLM) ---
  Future<LLMResponse> askAi(LLMQuery input) async {
    final url = Uri.parse('$baseUrl/ask_ai');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(input.toJson()),
    );

    if (response.statusCode == 200) {
      return LLMResponse.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to get AI answer: ${response.body}');
    }
  }
}
