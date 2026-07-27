import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

class ApiService {
  // static const String baseUrl = 'http://192.168.29.35:4000/v1/api';

  static const String baseUrl = 'https://hirenixbackend.onrender.com/v1/api';

  static String? _token;

  static void setToken(String token) {
    _token = token;
  }

  static void clearToken() {
    _token = null;
  }

  static Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };

  static Map<String, dynamic> _decodeResponse(
    http.Response response, {
    required String fallbackMessage,
  }) {
    Map<String, dynamic>? decoded;
    try {
      final body = jsonDecode(response.body);
      if (body is Map<String, dynamic>) decoded = body;
    } catch (_) {
      decoded = null;
    }

    if (response.statusCode >= 200 &&  
        response.statusCode < 300 &&
        decoded != null) {
      return {'success': true, 'data': decoded};
    }

    return {
      'success': false,
      'message': decoded?['message'] ?? '$fallbackMessage (${response.statusCode})',
    };
  }

  static Future<Map<String, dynamic>> register({
    required String fullname,
    required String email,
    required String password,
  }) async {
    final uri = Uri.parse('$baseUrl/register');
    final body = jsonEncode({
      'fullname': fullname,
      'email': email,
      'password': password,
    });
    final response = await http.post(uri, headers: _headers, body: body);
    return _decodeResponse(response, fallbackMessage: 'Registration failed');
  }

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
    bool enable30Day = false,
  }) async {
    final uri = Uri.parse('$baseUrl/user/login');
    final body = jsonEncode({
      'email': email,
      'password': password,
      'enable30Day': enable30Day,
    });
    final response = await http.post(uri, headers: _headers, body: body);
    return _decodeResponse(response, fallbackMessage: 'Login failed');
  }

  static Future<Map<String, dynamic>> logout() async {
    final response = await http.get(
      Uri.parse('$baseUrl/logout'),
      headers: _headers,
    );
    return _decodeResponse(response, fallbackMessage: 'Logout failed');
  }

  static Future<Map<String, dynamic>> deleteAccount({String? password}) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/user/account'),
      headers: _headers,
      body: jsonEncode({'password': password}),
    );
    return _decodeResponse(response, fallbackMessage: 'Failed to delete account');
  }

  static MediaType _resumeContentType(String path) {
    if (path.toLowerCase().endsWith('.docx')) {
      return MediaType(
        'application',
        'vnd.openxmlformats-officedocument.wordprocessingml.document',
      );
    }
    return MediaType('application', 'pdf');
  }

  static Future<Map<String, dynamic>> uploadResume({
    required File file,
    String experienceLevel = 'fresher',
    void Function(double progress)? onProgress,
  }) async {
    final uri = Uri.parse('$baseUrl/upload/file');
    final request = http.MultipartRequest('POST', uri)
      ..fields['experienceLevel'] = experienceLevel
      ..files.add(await http.MultipartFile.fromPath(
        'resume',
        file.path,
        contentType: _resumeContentType(file.path),
      ));
    if (_token != null) {
      request.headers['Authorization'] = 'Bearer $_token';
    }

    Timer? progressTimer;
    if (onProgress != null) {
      var simulated = 0.0;
      onProgress(simulated);
      progressTimer = Timer.periodic(const Duration(milliseconds: 200), (_) {
        simulated = (simulated + 0.06).clamp(0.0, 0.92);
        onProgress(simulated);
      });
    }

    try {
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      onProgress?.call(1.0);
      return _decodeResponse(response, fallbackMessage: 'Upload failed');
    } finally {
      progressTimer?.cancel();
    }
  }

  static Future<Map<String, dynamic>> getAnalysisHistory() async {
    final response = await http.get(
      Uri.parse('$baseUrl/analysis/history'),
      headers: _headers,
    );
    return _decodeResponse(response, fallbackMessage: 'Failed to load history');
  }

  static Future<Map<String, dynamic>> getAnalysisById(String analysisId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/analysis/$analysisId'),
      headers: _headers,
    );
    return _decodeResponse(response, fallbackMessage: 'Failed to load analysis');
  }

  static Future<Map<String, dynamic>> retriggerAnalysis({
    required String fileId,
    String experienceLevel = 'fresher',
  }) async {
    final uri = Uri.parse('$baseUrl/analysis/start/$fileId');
    final body = jsonEncode({'experienceLevel': experienceLevel});
    final response = await http.post(uri, headers: _headers, body: body);
    return _decodeResponse(response, fallbackMessage: 'Failed to retry analysis');
  }

  static Future<Map<String, dynamic>> getJobMatches(String analysisId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/job-match/$analysisId'),
      headers: _headers,
    );
    return _decodeResponse(response, fallbackMessage: 'Failed to load job matches');
  }
}
