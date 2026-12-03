import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  // URL pour Flutter Chrome + XAMPP
  static const String baseUrl =
      'http://localhost/TaskFlow/public';

  String? errorMessage;

  // ================= REGISTER =================

  Future<bool> register(
      String fullName,
      String email,
      String password,
      ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/register'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'full_name': fullName,
          'email': email,
          'password': password,
        }),
      ).timeout(const Duration(seconds: 15));

      print('REGISTER STATUS: ${response.statusCode}');
      print('REGISTER BODY: ${response.body}');

      final data = _decodeResponse(response.body);

      if (response.statusCode == 200 ||
          response.statusCode == 201) {
        errorMessage = null;
        return true;
      }

      errorMessage =
          data['message']?.toString() ??
              'Erreur lors de l inscription';

      return false;
    } catch (e) {
      errorMessage = 'Erreur de connexion : $e';
      print(errorMessage);
      return false;
    }
  }

  // ================= LOGIN =================

  Future<bool> login(
      String email,
      String password,
      ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      ).timeout(const Duration(seconds: 15));

      print('LOGIN STATUS: ${response.statusCode}');
      print('LOGIN BODY: ${response.body}');

      final data = _decodeResponse(response.body);

      if (response.statusCode == 200) {
        final token =
            data['token'] ?? data['access_token'];

        if (token == null || token.toString().isEmpty) {
          errorMessage = 'Token absent dans la réponse';
          return false;
        }

        final prefs =
        await SharedPreferences.getInstance();

        await prefs.setString('token', token.toString());
        await prefs.setString('email', email);

        if (data['user'] != null) {
          await prefs.setString(
            'full_name',
            data['user']['full_name']?.toString() ?? '',
          );
        }

        errorMessage = null;
        return true;
      }

      errorMessage =
          data['message']?.toString() ??
              'Email ou mot de passe incorrect';

      return false;
    } catch (e) {
      errorMessage = 'Erreur de connexion : $e';
      print(errorMessage);
      return false;
    }
  }

  // ================= GET TOKEN =================

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  // ================= GET EMAIL =================

  Future<String?> getEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('email');
  }

  // ================= CHECK SESSION =================

  Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  // ================= LOGOUT =================

  Future<void> logout() async {
    try {
      final token = await getToken();

      if (token != null && token.isNotEmpty) {
        final response = await http.post(
          Uri.parse('$baseUrl/logout'),
          headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
          },
        ).timeout(const Duration(seconds: 15));

        print('LOGOUT STATUS: ${response.statusCode}');
        print('LOGOUT BODY: ${response.body}');
      }
    } catch (e) {
      print('Logout API error: $e');
    } finally {
      final prefs = await SharedPreferences.getInstance();

      await prefs.remove('token');
      await prefs.remove('email');
      await prefs.remove('full_name');
    }
  }

  // ================= DECODE RESPONSE =================

  Map<String, dynamic> _decodeResponse(String body) {
    try {
      final result = jsonDecode(body);

      if (result is Map<String, dynamic>) {
        return result;
      }

      return {};
    } catch (e) {
      return {};
    }
  }
}
