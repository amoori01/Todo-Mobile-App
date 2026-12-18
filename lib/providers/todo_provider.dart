import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/todo.dart';

class TodoProvider extends ChangeNotifier {
  static const String _storageKey = 'todos';

  List<Todo> _todos = [];

  List<Todo> get todos => List.unmodifiable(_todos);

  List<Todo> get pendingTodos =>
      _todos.where((todo) => !todo.isCompleted).toList();

  List<Todo> get completedTodos =>
      _todos.where((todo) => todo.isCompleted).toList();

  Future<void> loadTodos() async {
    final prefs = await SharedPreferences.getInstance();
    final savedTodos = prefs.getString(_storageKey);
    if (savedTodos != null) {
      final List<dynamic> decodedTodos = jsonDecode(savedTodos);
      _todos = decodedTodos.map((item) => Todo.fromJson(item)).toList();
    }
    notifyListeners();
  }

  Future<void> _saveTodos() async {
    final prefs = await SharedPreferences.getInstance();

    final encoded = jsonEncode(_todos.map((todo) => todo.toJson()).toList());

    await prefs.setString(_storageKey, encoded);
  }

  Future<void> addTodo({
    required String title,
    String description = '',
    DateTime? dueDate,
  }) async {
    final todo = Todo(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title,
      description: description,
      createdAt: DateTime.now(),
      dueDate: dueDate,
    );
    _todos = [..._todos, todo];

    notifyListeners();
    await _saveTodos();
  }

  Future<void> updateTodo({
    required String id,
    required String title,
    String description = '',
    DateTime? dueDate,
    bool clearDueDate = false,
  }) async {
    _todos = _todos.map((todo) {
      if (todo.id == id) {
        return todo.copyWith(
          title: title,
          description: description,
          dueDate: dueDate,
          clearDueDate: clearDueDate,
        );
      }

      return todo;
    }).toList();

    notifyListeners();
    await _saveTodos();
  }

  Future<void> toggleTodo(String id) async {
    _todos = _todos.map((todo) {
      if (todo.id == id) {
        return todo.copyWith(isCompleted: !todo.isCompleted);
      }

      return todo;
    }).toList();

    notifyListeners();
    await _saveTodos();
  }

  Future<Todo?> deleteTodo(String id) async {
    final index = _todos.indexWhere((todo) => todo.id == id);

    if (index == -1) return null;

    final deletedTodo = _todos[index];

    _todos = List<Todo>.from(_todos)..removeAt(index);

    notifyListeners();
    await _saveTodos();

    return deletedTodo;
  }

  Future<void> undoDelete(Todo todo) async {
    if (_todos.any((item) => item.id == todo.id)) return;

    _todos = [..._todos, todo];

    notifyListeners();
    await _saveTodos();
  }
}
