import 'dart:convert';
import 'dart:io';

import 'package:manule_weather/environment.dart';
import 'package:manule_weather/models/chat_message.dart';
import 'package:http/http.dart' as http;

/// Excepción específica cuando se agota el límite de Gemini (HTTP 429)
class RateLimitException implements Exception {}

class ChatService {
  // - Emulador Android: 'http://10.0.2.2:8000'
  // - Móvil físico en tu Wi-Fi: 'http://192.168.X.X:8000'
  // - Producción (Render / Cloud Run): 'https://tu-api.onrender.com'
  static final String _urlBase = Environment.url_SUNNYAI;

  Future<String> enviarMensaje({
    required String message,
    required List<ChatMessage> history,
    double? lat,
    double? lon
  }) async {
    final uri = Uri.parse('$_urlBase/chat');

    // Enviamos como máximo los últimos 12 mensajes para ahorrar tokens e ir más rápido
    final historialReciente = history.length > 12
        ? history.sublist(history.length - 12)
        : history;

    final response = await http
        .post(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'message': message,
            'history': historialReciente.map((m) => m.toJson()).toList(),
            'lat': lat,
            'lon': lon,
          }),
        )
        .timeout(const Duration(seconds: 25));

    if (response.statusCode == 200) {
      // utf8.decode evita que salgan mal las tildes, la 'ñ' o caracteres de otros idiomas
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      return data['reply'] as String;
    } else if (response.statusCode == 429) {
      throw RateLimitException();
    } else {
      throw HttpException('Error del servidor: ${response.statusCode}');
    }
  }
}