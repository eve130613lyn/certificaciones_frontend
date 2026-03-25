import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiConfig {
  static String get baseUrl {
    return dotenv.env['API_URL'] ?? 'http://10.2.44.192:8000/api'; // Valor por defecto
  }
}

