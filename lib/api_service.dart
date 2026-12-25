import 'dart:convert';

import 'package:http/http.dart' as http;

import 'todo.dart';

class ApiService {
  ApiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  final String baseUrl = 'https://jsonplaceholder.typicode.com';

  Uri getTodoUrl(int id) => Uri.parse('$baseUrl/todos/$id');

  Future<dynamic> _getRequest(Uri url) async {
    final response = await _client.get(url);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body);
    }

    throw Exception(
      'GET request failed: ${response.statusCode} ${response.body}',
    );
  }

  Future<Todo> fetchTodo(int id) async {
    final data = await _getRequest(getTodoUrl(id));
    return Todo.fromJson(data as Map<String, dynamic>);
  }

  Future<List<Todo>> fetchTodos() async {
    final response = await _getRequest(Uri.parse('$baseUrl/todos'));
    final data = (response as List).cast<Map<String, dynamic>>();
    return data.map(Todo.fromJson).toList();
  }

  Future<Todo> createTodo({
    required int userId,
    required String title,
    required bool completed,
  }) async {
    final response = await _client.post(
      Uri.parse('$baseUrl/todos'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'userId': userId,
        'title': title,
        'completed': completed,
      }),
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return Todo.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    }

    throw Exception('POST request failed: ${response.statusCode}');
  }

  Future<Todo> updateTodo({
    required int id,
    required int userId,
    required String title,
    required bool completed,
  }) async {
    final response = await _client.put(
      Uri.parse('$baseUrl/todos/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'userId': userId,
        'title': title,
        'completed': completed,
      }),
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return Todo.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    }

    throw Exception('PUT request failed: ${response.statusCode}');
  }

  Future<void> deleteTodo(int id) async {
    final response = await _client.delete(Uri.parse('$baseUrl/todos/$id'));

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return;
    }

    throw Exception('Delete request failed: ${response.statusCode}');
  }
}
