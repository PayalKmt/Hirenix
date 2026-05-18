import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String _baseUrl = 'http://10.0.2.2:3000/api';

  static String? _idToken;

  static void setIdToken(String token) {
    _idToken = token;
  }

  static Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        if (_idToken != null) 'Authorization': 'Bearer $_idToken',
      };

  static Future<Map<String, dynamic>> login() async {
    final response = await http.post(
      Uri.parse('$_baseUrl/auth/login'),
      headers: _headers,
    );
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>> signup({
    required String fullName,
    required String email,
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/auth/signup'),
      headers: _headers,
      body: jsonEncode({'fullName': fullName, 'email': email}),
    );
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>> getProfile() async {
    final response = await http.get(
      Uri.parse('$_baseUrl/user/profile'),
      headers: _headers,
    );
    return jsonDecode(response.body) as Map<String, dynamic>;
  }
}
