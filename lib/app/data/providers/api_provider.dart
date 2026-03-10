import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

class ApiProvider {
  static const String baseUrl = 'https://cekdemo.com/ap/apilogistik/public/api';
  // static const String baseUrl = 'http://192.168.1.5:80/api';

  Future<Map<String, String>> _getHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<http.Response> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/login'),
      headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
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
      headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
      body: jsonEncode(data),
    );
    return response;
  }

  Future<http.Response> getProfile() async {
    final response = await http.get(
      Uri.parse('$baseUrl/profile'),
      headers: await _getHeaders(),
    );
    return response;
  }

  Future<Map<String, dynamic>> getUsers({int page = 1, int perPage = 20}) async {
    final response = await http.get(
      Uri.parse('$baseUrl/admin/users?page=$page&per_page=$perPage'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      final List usersData = decoded['data']['users'];
      return {
        'users': usersData.map((json) => UserModel.fromJson(json)).toList(),
        'last_page': decoded['data']['pagination']['last_page'],
        'current_page': decoded['data']['pagination']['current_page'],
      };
    } else {
      debugPrint('Get Users Failed: ${response.statusCode} - ${response.body}');
      throw Exception('Gagal memuat data user: ${response.statusCode}');
    }
  }

  Future<http.Response> createUser(Map<String, dynamic> data) async {
    final response = await http.post(
      Uri.parse('$baseUrl/admin/users'),
      headers: await _getHeaders(),
      body: jsonEncode(data),
    );
    return response;
  }

  Future<http.Response> updateUser(int id, Map<String, dynamic> data) async {
    final response = await http.put(
      Uri.parse('$baseUrl/admin/users/$id'),
      headers: await _getHeaders(),
      body: jsonEncode(data),
    );
    return response;
  }

  Future<http.Response> deleteUser(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/admin/users/$id'),
      headers: await _getHeaders(),
    );
    return response;
  }

  Future<http.Response> logout() async {
    final response = await http.post(
      Uri.parse('$baseUrl/logout'),
      headers: await _getHeaders(),
    );
    return response;
  }
}
