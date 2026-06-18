import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/task.dart';
import '../services/api_service.dart';

class TaskViewModel extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  final String _baseUrl = 'http://localhost:8080/api/tasks';

  List<Task> _tasks = [];
  List<Task> _externalTasks = [];
  bool _isLoadingExternal = false;

  List<Task> get tasks => _tasks;
  List<Task> get externalTasks => _externalTasks;
  bool get isLoadingExternal => _isLoadingExternal;

  Future<void> loadTasks() async {
    try {
      final response = await http.get(Uri.parse(_baseUrl));
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        _tasks = data.map((json) => Task.fromJson(json)).toList();
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error reaching Spring Boot backend: $e');
    }
  }

  Future<void> addTask(Task task) async {
    try {
      await http.post(
        Uri.parse(_baseUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(task.toJson()),
      );
      await loadTasks(); // Refresh list automatically
    } catch (e) {
      debugPrint('Error adding task to backend: $e');
    }
  }

  Future<void> toggleTaskCompletion(Task task) async {
    task.isCompleted = !task.isCompleted;
    try {
      await http.put(
        Uri.parse('$_baseUrl/${task.id}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(task.toJson()),
      );
      await loadTasks();
    } catch (e) {
      debugPrint('Error toggling task on backend: $e');
    }
  }


  Future<void> updateTaskDetails(Task task, String newTitle, String newDescription) async {
    task.title = newTitle;
    task.description = newDescription;
    try {
      await http.put(
        Uri.parse('$_baseUrl/${task.id}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(task.toJson()),
      );
      await loadTasks();
    } catch (e) {
      debugPrint('Error updating task details on backend: $e');
    }
  }


  Future<void> deleteTask(int id) async {
    try {
      await http.delete(Uri.parse('$_baseUrl/$id'));
      await loadTasks();
    } catch (e) {
      debugPrint('Error deleting task from backend: $e');
    }
  }

  Future<void> loadExternalTasks() async {
    _isLoadingExternal = true;
    notifyListeners();
    try {
      _externalTasks = await _apiService.fetchExternalTasks();
    } catch (e) {
      debugPrint('Error fetching JSONPlaceholder tasks: $e');
    } finally {
      _isLoadingExternal = false;
      notifyListeners();
    }
  }
}