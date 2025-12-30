import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart'; // Import ini

class GeminiService {
  // Ambil dari file .env
  final String _apiKey = dotenv.env['GEMINI_API_KEY'] ?? "";

  Future<String> getRecipe(String ingredients) async {
    if (_apiKey.isEmpty) {
      return "Error: API Key tidak ditemukan di file .env!";
    }

    try {
      final model = GenerativeModel(
        model: 'gemini-3-flash-preview',
        apiKey: _apiKey,
      );

      final prompt = "Berikan 1 resep masakan simpel dengan bahan: $ingredients.";
      final content = [Content.text(prompt)];
      final response = await model.generateContent(content);

      return response.text ?? "AI tidak memberikan respon.";
    } catch (e) {
      return "Detail Error: $e";
    }
  }
}