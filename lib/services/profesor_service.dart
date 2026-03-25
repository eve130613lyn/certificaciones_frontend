import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/profesor.dart';
import 'auth_service.dart';
import '../config/api_config.dart';

class ProfesorService {
  //static const String baseUrl = 'http://127.0.0.1:8000/api';
  static String get baseUrl => ApiConfig.baseUrl;

  Future<List<Profesor>> getProfesores() async {
    final token = await AuthService.getToken();

    final response = await http.get(
      Uri.parse('$baseUrl/profesores'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Profesor.fromJson(json)).toList();
    } else {
      throw Exception('Error al cargar profesores');
    }
  }

  Future<Profesor> createProfesor(Map<String, dynamic> profesorData) async {
    final token = await AuthService.getToken();

    final response = await http.post(
      Uri.parse('$baseUrl/profesores'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(profesorData),
    );

    if (response.statusCode == 201) {
      final data = jsonDecode(response.body);
      return Profesor.fromJson(data['profesor']);
    } else {
      throw Exception('Error al crear profesor');
    }
  }

  Future<Profesor> updateProfesor(
    int id,
    Map<String, dynamic> profesorData,
  ) async {
    final token = await AuthService.getToken();

    final response = await http.put(
      Uri.parse('$baseUrl/profesores/$id'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(profesorData),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return Profesor.fromJson(data['profesor']);
    } else {
      throw Exception('Error al actualizar profesor');
    }
  }

  Future<void> deleteProfesor(int id) async {
    final token = await AuthService.getToken();

    final response = await http.delete(
      Uri.parse('$baseUrl/profesores/$id'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode != 200) {
      throw Exception('Error al eliminar profesor');
    }
  }
}
