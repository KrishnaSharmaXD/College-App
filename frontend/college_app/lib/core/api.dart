import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user_model.dart';

class AuthResponse {
  final String accessToken;
  final String refreshToken;
  AuthResponse(this.accessToken, this.refreshToken);

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      json['access_token'] ?? '',
      json['refresh_token'] ?? '',
    );
  }
}

class ApiService {
  static const String baseUrl = 'http://127.0.0.1:8000';

  // Login
  Future<AuthResponse> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/login'),
      headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      body: {'username': email, 'password': password},
    );
    if (response.statusCode == 200) {
      return AuthResponse.fromJson(json.decode(response.body));
    } else {
      throw Exception('Login failed: ${response.body}');
    }
  }

  Future<AuthResponse> refreshToken(String refreshToken) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/refresh'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'refresh_token': refreshToken}),
    );
    if (response.statusCode == 200) {
      return AuthResponse.fromJson(json.decode(response.body));
    } else {
      throw Exception('Token refresh failed: ${response.body}');
    }
  }

  Future<User> getUserProfile(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/users/me'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );
    if (response.statusCode == 200) {
      return User.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to get profile: ${response.body}');
    }
  }

  // Register
  Future<User> register({
    required String email,
    required String password,
    required String fullName,
    required String role,
    String? enrollmentNumber,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/users/'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'email': email,
          'password': password,
          'full_name': fullName,
          'role': role,
          'enrollment_number': enrollmentNumber,
        }),
      );

      if (response.statusCode == 201) {
        return User.fromJson(json.decode(response.body));
      } else {
        throw Exception('Registration failed: ${response.body}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
}
