import 'dart:convert';
import 'package:http/http.dart' as http;

class AIService {
  static Future<Map<String, dynamic>> analyzeImage({
    required String storageUri,
    required double lat,
    required double lng,
  }) async {
    final response = await http.post(
      Uri.parse(
          "https://us-central1-planning-with-ai-f61ff.cloudfunctions.net/analyze-road"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "storage_uri": storageUri,
        "lat": lat,
        "long": lng,
      }),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("AI analysis failed");
    }
  }
}