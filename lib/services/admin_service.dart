import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/admin.dart';
import 'auth_service.dart';
import '../config/api_config.dart';

class AdminService {
  Future<List<Admin>> getAdmins() async {
    final token = await AuthService.getToken();
    
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/admins'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Admin.fromJson(json)).toList();
    } else {
      throw Exception('Error al cargar administradores');
    }
  }

  Future<Admin> createAdmin(Map<String, dynamic> adminData) async {
    final token = await AuthService.getToken();
    
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/admins'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(adminData),
    );

    if (response.statusCode == 201) {
      final data = jsonDecode(response.body);
      return Admin.fromJson(data['admin']);
    } else {
      final error = jsonDecode(response.body);
      throw Exception(error['message'] ?? 'Error al crear administrador');
    }
  }

  Future<Admin> updateAdmin(int id, Map<String, dynamic> adminData) async {
    final token = await AuthService.getToken();
    
    final response = await http.put(
      Uri.parse('${ApiConfig.baseUrl}/admins/$id'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(adminData),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return Admin.fromJson(data['admin']);
    } else {
      throw Exception('Error al actualizar administrador');
    }
  }

  Future<void> deleteAdmin(int id) async {
    final token = await AuthService.getToken();
    
    final response = await http.delete(
      Uri.parse('${ApiConfig.baseUrl}/admins/$id'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode != 200) {
      throw Exception('Error al eliminar administrador');
    }
  }
}