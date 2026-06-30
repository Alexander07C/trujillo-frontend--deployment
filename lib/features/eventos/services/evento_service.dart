import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:app_trujillo/features/eventos/models/evento_model.dart';

class EventoService {
  static const String baseUrl = 'http://localhost:8080/api/eventos';

  static Future<List<EventoModel>> obtenerEventos({String? categoria}) async {
    final url = categoria != null
        ? '$baseUrl?categoria=$categoria'
        : baseUrl;

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((e) => EventoModel.fromJson(e)).toList();
    } else {
      throw Exception('Error al cargar eventos: ${response.statusCode}');
    }
  }
}