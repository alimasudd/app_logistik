import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:get_storage/get_storage.dart';

class ApiProvider {
  // Update this with your local IP or domain
  static const String baseUrl = 'http://192.168.1.5:80/api';
  final storage = GetStorage();

  String? get token => storage.read('token');

  Map<String, String> get headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

  Future<http.Response> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/login'),
      headers: headers,
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );
    return response;
  }

  Future<http.Response> register(Map<String, dynamic> data) async {
    final response = await http.post(
      Uri.parse('$baseUrl/register'),
      headers: headers,
      body: jsonEncode(data),
    );
    return response;
  }

  Future<http.Response> getProfile() async {
    final response = await http.get(
      Uri.parse('$baseUrl/profile'),
      headers: headers,
    );
    return response;
  }

  Future<http.Response> logout() async {
    final response = await http.post(
      Uri.parse('$baseUrl/logout'),
      headers: headers,
    );
    return response;
  }
}
