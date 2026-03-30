import 'package:google_generative_ai/google_generative_ai.dart';

class AIService {
  // Kunin ang iyong API Key sa https://aistudio.google.com/
  static const String _apiKey = "AIzaSyANfziw-fhvnE6A8-bXuIO8MYn0coC-sR0";

  final model = GenerativeModel(
    model: 'gemini-1.5-flash',
    apiKey: _apiKey,
  );

  Future<String> askAI(String prompt) async {
    try {
      // Dagdagan natin ng context para masagot ka bilang IT student
      final fullPrompt = "Context: I am an IT student. Question: $prompt";
      final content = [Content.text(fullPrompt)];
      final response = await model.generateContent(content);

      return response.text ?? "Pasensya na, hindi ko mahanap ang sagot.";
    } catch (e) {
      return "Connection Error: Siguraduhing tama ang API Key at may internet ka.";
    }
  }
}