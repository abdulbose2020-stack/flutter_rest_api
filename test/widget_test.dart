import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:flutter_rest_api/api_service.dart';
import 'package:flutter_rest_api/todo.dart';

void main() {
  const baseUrl = 'https://jsonplaceholder.typicode.com';

  group('Todo.fromJson', () {
    test('parses a todo response', () {
      final todo = Todo.fromJson({
        'userId': 7,
        'id': 12,
        'title': 'Write API tests',
        'completed': true,
      });

      expect(todo.userId, 7);
      expect(todo.id, 12);
      expect(todo.title, 'Write API tests');
      expect(todo.completed, isTrue);
    });
  });

  group('ApiService', () {
    test('fetches one todo and parses the response', () async {
      final client = MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url, Uri.parse('$baseUrl/todos/4'));
        return http.Response(
          jsonEncode({
            'userId': 1,
            'id': 4,
            'title': 'Fetched task',
            'completed': false,
          }),
          200,
        );
      });
      final service = ApiService(client: client);
      addTearDown(client.close);

      final todo = await service.fetchTodo(4);

      expect(todo.id, 4);
      expect(todo.title, 'Fetched task');
      expect(todo.completed, isFalse);
    });

    test('fetches and parses a list of todos', () async {
      final client = MockClient((request) async {
        expect(request.url, Uri.parse('$baseUrl/todos'));
        return http.Response(
          jsonEncode([
            {'userId': 1, 'id': 1, 'title': 'First', 'completed': false},
            {'userId': 2, 'id': 2, 'title': 'Second', 'completed': true},
          ]),
          200,
        );
      });
      final service = ApiService(client: client);
      addTearDown(client.close);

      final todos = await service.fetchTodos();

      expect(todos, hasLength(2));
      expect(todos.map((todo) => todo.title), ['First', 'Second']);
      expect(todos.last.completed, isTrue);
    });

    test('sends a JSON body when creating a todo', () async {
      final client = MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url, Uri.parse('$baseUrl/todos'));
        expect(request.headers['content-type'], contains('application/json'));
        expect(jsonDecode(request.body), {
          'userId': 3,
          'title': 'Created task',
          'completed': false,
        });
        return http.Response(
          jsonEncode({
            'userId': 3,
            'id': 101,
            'title': 'Created task',
            'completed': false,
          }),
          201,
        );
      });
      final service = ApiService(client: client);
      addTearDown(client.close);

      final todo = await service.createTodo(
        userId: 3,
        title: 'Created task',
        completed: false,
      );

      expect(todo.id, 101);
      expect(todo.title, 'Created task');
    });

    test('sends an update to the requested todo', () async {
      final client = MockClient((request) async {
        expect(request.method, 'PUT');
        expect(request.url, Uri.parse('$baseUrl/todos/8'));
        expect(jsonDecode(request.body), {
          'userId': 2,
          'title': 'Updated task',
          'completed': true,
        });
        return http.Response(
          jsonEncode({
            'userId': 2,
            'id': 8,
            'title': 'Updated task',
            'completed': true,
          }),
          200,
        );
      });
      final service = ApiService(client: client);
      addTearDown(client.close);

      final todo = await service.updateTodo(
        id: 8,
        userId: 2,
        title: 'Updated task',
        completed: true,
      );

      expect(todo.id, 8);
      expect(todo.completed, isTrue);
    });

    test('deletes a todo successfully', () async {
      final client = MockClient((request) async {
        expect(request.method, 'DELETE');
        expect(request.url, Uri.parse('$baseUrl/todos/9'));
        return http.Response('', 200);
      });
      final service = ApiService(client: client);
      addTearDown(client.close);

      await expectLater(service.deleteTodo(9), completes);
    });

    test('reports unsuccessful GET and DELETE responses', () async {
      final client = MockClient((request) async {
        return http.Response('Not found', 404);
      });
      final service = ApiService(client: client);
      addTearDown(client.close);

      await expectLater(
        service.fetchTodo(404),
        throwsA(
          isA<Exception>().having(
            (error) => error.toString(),
            'message',
            contains('GET request failed: 404'),
          ),
        ),
      );
      await expectLater(
        service.deleteTodo(404),
        throwsA(
          isA<Exception>().having(
            (error) => error.toString(),
            'message',
            contains('Delete request failed: 404'),
          ),
        ),
      );
    });
  });
}
