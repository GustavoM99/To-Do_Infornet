import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/todo_model.dart';

abstract class TodoLocalDataSource {
  Future<List<TodoModel>> getCachedTodos();
  Future<void> cacheTodos(List<TodoModel> todos);
  Future<String?> getCachedToken();
  Future<void> cacheToken(String token);
}

class TodoLocalDataSourceImpl implements TodoLocalDataSource {
  final SharedPreferences sharedPreferences;
  static const String cachedTodosKey = 'CACHED_TODOS';
  static const String cachedTokenKey = 'CACHED_TOKEN';

  TodoLocalDataSourceImpl({required this.sharedPreferences});

  @override
  Future<List<TodoModel>> getCachedTodos() async {
    final jsonString = sharedPreferences.getString(cachedTodosKey);
    if (jsonString != null) {
      final List<dynamic> jsonList = json.decode(jsonString);
      return jsonList.map((json) => TodoModel.fromJson(json)).toList();
    } else {
      throw Exception('Nenhum dado em cache');
    }
  }

  @override
  Future<void> cacheTodos(List<TodoModel> todos) async {
    final jsonList = todos.map((todo) => todo.toJson()).toList();
    await sharedPreferences.setString(
      cachedTodosKey,
      json.encode(jsonList),
    );
  }

  @override
  Future<String?> getCachedToken() async {
    return sharedPreferences.getString(cachedTokenKey);
  }

  @override
  Future<void> cacheToken(String token) async {
    await sharedPreferences.setString(cachedTokenKey, token);
  }
}

