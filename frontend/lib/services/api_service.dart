import 'dart:convert';
import 'package:http/http.dart' as http;
import '../api_config.dart';
import 'storage_service.dart';

class ApiService {
  final StorageService _storage = StorageService();
  final String _baseUrl = ApiConfig.baseUrl;

  Map<String, String> _getHeaders() {
    final token = _storage.getToken();
    if (token != null) {
      return {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      };
    }
    return {'Content-Type': 'application/json'};
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      await _storage.saveToken(data['access_token']);
      return data;
    }
    throw Exception('Failed to login: ${response.body}');
  }

  Future<void> register(String name, String email, String password) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'name': name, 'email': email, 'password': password}),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to register: ${response.body}');
    }
    final data = jsonDecode(response.body);
    await _storage.saveToken(data['access_token']);
  }

  Future<Map<String, dynamic>> getProfile() async {
    final response = await http.get(Uri.parse('$_baseUrl/profile/'), headers: _getHeaders());
    if (response.statusCode == 200) {
      final profile = jsonDecode(response.body);
      await _storage.saveProfile(profile);
      return profile;
    }
    throw Exception('Failed to get profile');
  }

  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> data) async {
    final response = await http.put(
      Uri.parse('$_baseUrl/profile/'),
      headers: _getHeaders(),
      body: jsonEncode(data),
    );
    if (response.statusCode == 200) {
      final profile = jsonDecode(response.body);
      await _storage.saveProfile(profile);
      return profile;
    }
    throw Exception('Failed to update profile');
  }

  Future<List<dynamic>> getCareers() async {
    final response = await http.get(Uri.parse('$_baseUrl/careers/'), headers: _getHeaders());
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('Failed to fetch careers');
  }

  Future<Map<String, dynamic>> getCareerAnalysis(int careerId) async {
    final response = await http.get(Uri.parse('$_baseUrl/analysis/$careerId'), headers: _getHeaders());
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('Failed to get analysis');
  }

  Future<Map<String, dynamic>> generateRoadmap() async {
    final response = await http.post(Uri.parse('$_baseUrl/roadmap/generate'), headers: _getHeaders());
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('Failed to generate roadmap');
  }

  Future<Map<String, dynamic>> getRoadmap() async {
    final response = await http.get(Uri.parse('$_baseUrl/roadmap/'), headers: _getHeaders());
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('Failed to get roadmap');
  }

  Future<String> chatMentor(String question) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/chat/'),
      headers: _getHeaders(),
      body: jsonEncode({'question': question}),
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body)['answer'];
    }
    throw Exception('Failed to get answer');
  }

  Future<void> updateProgress(String skillName, String status) async {
    final response = await http.put(
      Uri.parse('$_baseUrl/progress/update'),
      headers: _getHeaders(),
      body: jsonEncode({'skill_name': skillName, 'status': status}),
    );
    if (response.statusCode != 200) throw Exception('Failed to update progress');
  }
}
