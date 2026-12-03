
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/task.dart';
import 'auth_service.dart';

class TaskService {
  // Backend URL pour Flutter Web (Chrome) + XAMPP
  static const String baseUrl =
      'http://localhost/TaskFlow/public';

  final AuthService authService = AuthService();

  // Headers avec Token
  Future<Map<String, String>> _headers() async {
    final token = await authService.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Vous devez vous connecter.');
    }

    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // GET : Récupérer toutes les tâches
  Future<List<Task>> getTasks() async {
    final response = await http.get(
      Uri.parse('$baseUrl/tasks'),
      headers: await _headers(),
    );

    print('GET TASKS STATUS: ${response.statusCode}');
    print('GET TASKS BODY: ${response.body}');

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);

      final List<dynamic> data = decoded is List
          ? decoded
          : decoded['data'] ?? [];

      return data.map((item) => Task.fromJson(item)).toList();
    }

    throw Exception(
      'Erreur récupération tâches: ${response.body}',
    );
  }

  // POST : Ajouter une tâche
  Future<bool> addTask(Task task) async {
    final response = await http.post(
      Uri.parse('$baseUrl/tasks'),
      headers: await _headers(),
      body: jsonEncode(task.toJson()),
    );

    print('ADD TASK STATUS: ${response.statusCode}');
    print('ADD TASK BODY: ${response.body}');
    print('TASK SENT: ${jsonEncode(task.toJson())}');

    if (response.statusCode == 200 ||
        response.statusCode == 201) {
      return true;
    }

    throw Exception(
      'Erreur ajout tâche: ${response.body}',
    );
  }

  // PUT : Modifier une tâche
  Future<bool> updateTask(Task task) async {
    if (task.id == null) {
      throw Exception('ID de tâche manquant.');
    }

    final response = await http.put(
      Uri.parse('$baseUrl/tasks/${task.id}'),
      headers: await _headers(),
      body: jsonEncode(task.toJson()),
    );

    print('UPDATE STATUS: ${response.statusCode}');
    print('UPDATE BODY: ${response.body}');

    if (response.statusCode == 200 ||
        response.statusCode == 204) {
      return true;
    }

    throw Exception(
      'Erreur modification: ${response.body}',
    );
  }

  // PATCH : Terminer une tâche
  Future<bool> completeTask(int id) async {
    final response = await http.patch(
      Uri.parse('$baseUrl/tasks/$id/complete'),
      headers: await _headers(),
    );

    print('COMPLETE STATUS: ${response.statusCode}');
    print('COMPLETE BODY: ${response.body}');

    if (response.statusCode == 200 ||
        response.statusCode == 204) {
      return true;
    }

    throw Exception(
      'Erreur completion: ${response.body}',
    );
  }

  // DELETE : Supprimer une tâche
  Future<bool> deleteTask(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/tasks/$id'),
      headers: await _headers(),
    );

    print('DELETE STATUS: ${response.statusCode}');
    print('DELETE BODY: ${response.body}');

    if (response.statusCode == 200 ||
        response.statusCode == 204) {
      return true;
    }

    throw Exception(
      'Erreur suppression: ${response.body}',
    );
  }
}
