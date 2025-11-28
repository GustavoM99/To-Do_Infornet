import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/todo_model.dart';

abstract class TodoRemoteDataSource {
  Future<String> authenticate();
  Future<List<TodoModel>> getTodos(String token);
}

class TodoRemoteDataSourceImpl implements TodoRemoteDataSource {
  final http.Client client;
  static const String baseUrl = 'http://lf.infornet.com.br:3010';

  TodoRemoteDataSourceImpl({required this.client});

  @override
  Future<String> authenticate() async {
    final response = await client.post(
      Uri.parse('$baseUrl/auth'),
      headers: {
        'x-login': 'testeFlutter',
        'x-senha': '#Qsy&_@73bh',
      },
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = json.decode(response.body);
      if (data is Map && data.containsKey('token')) {
        return data['token'] as String;
      } else if (data is String) {
        return data;
      } else {
        throw Exception('Formato de resposta de autenticação inesperado');
      }
    } else {
      throw Exception('Falha na autenticação: ${response.statusCode}');
    }
  }

  @override
  Future<List<TodoModel>> getTodos(String token) async {
    final response = await client.get(
      Uri.parse('$baseUrl/todos'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final decoded = json.decode(response.body);
      
      List<dynamic> data;
      if (decoded is List) {
        data = decoded;
      } else if (decoded is Map && decoded.containsKey('data')) {
        data = decoded['data'] as List<dynamic>;
      } else if (decoded is Map && decoded.containsKey('todos')) {
        data = decoded['todos'] as List<dynamic>;
      } else {
        throw Exception('Formato de resposta da API inesperado');
      }
      
      return data.map((json) {
        if (json is Map<String, dynamic>) {
          return TodoModel.fromJson(json);
        } else {
          throw Exception('Formato de item de tarefa inválido');
        }
      }).toList();
    } else {
      throw Exception('Falha ao carregar tarefas: ${response.statusCode}');
    }
  }
}

