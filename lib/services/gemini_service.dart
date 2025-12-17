import 'dart:convert';
import 'package:http/http.dart' as http;

class GeminiService {
  static const String _baseUrl =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-pro:generateContent';

  String? _apiKey;

  void setApiKey(String apiKey) {
    _apiKey = apiKey;
  }

  Future<List<SuggestedRepair>> suggestRepairs({
    required String vehicleModel,
    required String complaints,
  }) async {
    if (_apiKey == null || _apiKey!.isEmpty) {
      throw Exception('Gemini API key not configured');
    }

    final prompt = '''
You are an expert auto mechanic. Based on the vehicle model and customer complaints, suggest repairs and services needed.

Vehicle Model: $vehicleModel
Customer Complaints: $complaints

Respond with a JSON array of suggested repairs. Each item should have:
- name: Service/repair name
- type: "spare", "lube", or "labor"
- estimatedPrice: Estimated price in INR (number)
- reason: Brief reason for this suggestion

Example response format:
[
  {"name": "Engine Oil Change", "type": "lube", "estimatedPrice": 500, "reason": "Regular maintenance"},
  {"name": "Air Filter", "type": "spare", "estimatedPrice": 350, "reason": "Improves engine performance"},
  {"name": "General Service", "type": "labor", "estimatedPrice": 800, "reason": "Complete vehicle checkup"}
]

Provide only the JSON array, no other text.
''';

    try {
      final response = await http.post(
        Uri.parse('$_baseUrl?key=$_apiKey'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': [
            {
              'parts': [
                {'text': prompt}
              ]
            }
          ],
          'generationConfig': {
            'temperature': 0.7,
            'maxOutputTokens': 1024,
          }
        }),
      );

      if (response.statusCode != 200) {
        throw Exception('API request failed: ${response.statusCode}');
      }

      final data = jsonDecode(response.body);
      final text = data['candidates'][0]['content']['parts'][0]['text'];

      // Extract JSON from response
      String jsonStr = text;
      if (text.contains('[')) {
        jsonStr = text.substring(text.indexOf('['), text.lastIndexOf(']') + 1);
      }

      final List<dynamic> suggestions = jsonDecode(jsonStr);
      return suggestions.map((s) => SuggestedRepair.fromJson(s)).toList();
    } catch (e) {
      throw Exception('Failed to get suggestions: $e');
    }
  }
}

class SuggestedRepair {
  final String name;
  final String type;
  final double estimatedPrice;
  final String reason;

  SuggestedRepair({
    required this.name,
    required this.type,
    required this.estimatedPrice,
    required this.reason,
  });

  factory SuggestedRepair.fromJson(Map<String, dynamic> json) {
    return SuggestedRepair(
      name: json['name'] ?? '',
      type: json['type'] ?? 'labor',
      estimatedPrice: (json['estimatedPrice'] as num?)?.toDouble() ?? 0,
      reason: json['reason'] ?? '',
    );
  }
}
