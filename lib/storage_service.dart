import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String _keyHistorial = 'zodiax_historial_amor';

  static Future<void> guardarLectura(Map<String, String> lectura) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> historial = prefs.getStringList(_keyHistorial) ?? [];
    historial.insert(0, jsonEncode(lectura)); // Guarda la más reciente arriba
    await prefs.setStringList(_keyHistorial, historial);
  }

  static Future<List<Map<String, dynamic>>> obtenerHistorial() async {
    final prefs = await SharedPreferences.getInstance();
    List<String> historial = prefs.getStringList(_keyHistorial) ?? [];
    return historial.map((item) => jsonDecode(item) as Map<String, dynamic>).toList();
  }
}
