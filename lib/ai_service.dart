import 'dart:convert';

import 'package:http/http.dart' as http;

class AIService {
  static const String _apiKey = String.fromEnvironment('GEMINI_API_KEY');

  static Future<Map<String, dynamic>> analizarCompatibilidad({
    required String nombre1,
    required String signo1,
    required String fecha1,
    required String nombre2,
    required String signo2,
    required String fecha2,
  }) async {
    if (_apiKey.isEmpty) {
      throw Exception('GEMINI_API_KEY no fue configurada al compilar la app.');
    }

    // Endpoint oficial completo de Gemini 2.5 Flash
    final url = Uri.parse(
      'https://googleapis.com',
    );

    final prompt = '''
Actúa como un astrólogo moderno, directo y empático. Analiza la compatibilidad amorosa entre:
- Persona 1: $nombre1, signo $signo1 (nacido el $fecha1)
- Persona 2: $nombre2, signo $signo2 (nacido el $fecha2)

Devuelve ÚNICAMENTE un objeto JSON válido (sin texto extra ni bloques markdown) con estas claves exactas:
{
  "porcentaje": 82,
  "resumen": "Una frase atrapante de máximo 20 palabras sobre su conexión.",
  "red_flags": "2 advertencias claras y específicas sobre sus posibles choques según sus signos.",
  "consejo": "Un consejo práctico de 2 líneas para que la relación funcione."
}
''';

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'x-goog-api-key': _apiKey,
      },
      body: jsonEncode({
        "contents": [
          {
            "parts": [
              {"text": prompt}
            ]
          }
        ],
        "generationConfig": {
          "responseMimeType": "application/json",
          "temperature": 0.85,
        }
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      String textoRespuesta = data['candidates'][0]['content']['parts'][0]['text'];
      return jsonDecode(textoRespuesta) as Map<String, dynamic>;
    } else {
      throw Exception('Error API (${response.statusCode}): ${response.body}');
    }
  }
}
