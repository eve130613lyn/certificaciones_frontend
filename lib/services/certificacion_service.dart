import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/certificacion.dart';
import 'auth_service.dart';
import '../config/api_config.dart';

class CertificacionService {
  //static const String baseUrl = 'http://127.0.0.1:8000/api';
  static String get baseUrl => ApiConfig.baseUrl;

  Future<List<Certificacion>> getCertificaciones() async {
    final token = await AuthService.getToken();

    final response = await http.get(
      Uri.parse('$baseUrl/certificaciones'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Certificacion.fromJson(json)).toList();
    } else {
      throw Exception('Error al cargar certificaciones');
    }
  }

  Future<Certificacion> createCertificacion(Map<String, dynamic> data) async {
    final token = await AuthService.getToken();

    final response = await http.post(
      Uri.parse('$baseUrl/certificaciones'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(data),
    );

    if (response.statusCode == 201) {
      final responseData = jsonDecode(response.body);
      return Certificacion.fromJson(responseData['certificacion']);
    } else {
      throw Exception('Error al crear certificación');
    }
  }

  Future<Certificacion> updateCertificacion(
    int id,
    Map<String, dynamic> data,
  ) async {
    final token = await AuthService.getToken();

    final response = await http.put(
      Uri.parse('$baseUrl/certificaciones/$id'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(data),
    );

    if (response.statusCode == 200) {
      final responseData = jsonDecode(response.body);
      return Certificacion.fromJson(responseData['certificacion']);
    } else {
      throw Exception('Error al actualizar certificación');
    }
  }

  Future<void> deleteCertificacion(int id) async {
    final token = await AuthService.getToken();

    final response = await http.delete(
      Uri.parse('$baseUrl/certificaciones/$id'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode != 200) {
      throw Exception('Error al eliminar certificación');
    }
  }

  Future<Certificacion> marcarRealizada(int id, bool realizada) async {
    final token = await AuthService.getToken();

    final response = await http.put(
      Uri.parse('$baseUrl/certificaciones/$id/realizada'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'realizada': realizada}),
    );

    if (response.statusCode == 200) {
      final responseData = jsonDecode(response.body);
      return Certificacion.fromJson(responseData['certificacion']);
    } else {
      throw Exception('Error al marcar realizada');
    }
  }

  Future<Map<String, dynamic>> enviarPorProfesor(int profesorId) async {
    final token = await AuthService.getToken();

    final response = await http.post(
      Uri.parse('$baseUrl/certificaciones/enviar/$profesorId'),
      headers: {'Authorization': 'Bearer $token'},
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return {'success': true, 'message': data['message']};
    } else {
      throw Exception(data['message'] ?? 'Error al enviar');
    }
  }

  Future<Map<String, dynamic>> enviarActualizaciones() async {
    final token = await AuthService.getToken();

    final response = await http.post(
      Uri.parse('$baseUrl/certificaciones/enviar-actualizaciones'),
      headers: {'Authorization': 'Bearer $token'},
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return {'success': true, 'message': data['message']};
    } else {
      throw Exception(data['message'] ?? 'Error al enviar actualizaciones');
    }
  }
}
