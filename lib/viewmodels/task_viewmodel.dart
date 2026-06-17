import 'package:flutter/foundation.dart';
import '../models/task.dart';
import '../services/database_helper.dart';
import '../services/api_service.dart';

class TaskViewModel extends ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  final ApiService _apiService = ApiService();
  
  List<Task> _tasks = [];
  List<Task> _externalTasks = [];
  bool _isLoadingExternal = false;

  List<Task> get tasks => _tasks;
  List<Task> get externalTasks => _externalTasks;
  bool get isLoadingExternal => _isLoadingExternal;

  // Load local database tasks
  Future<void> loadTasks() async {
    _tasks = await _dbHelper.getTasks();
    notifyListeners();
  }

  // Fetch API tasks from JSONPlaceholder
  Future<void> loadExternalTasks() async {
    _isLoadingExternal = true;
    notifyListeners();
    try {
      _externalTasks = await _apiService.fetchExternalTasks();
    } catch (e) {
      debugPrint('Error fetching API tasks: $e');
    } finally {
      _isLoadingExternal = false;
      notifyListeners();
    }
  }

  Future<void> addTask(Task task) async {
    await _dbHelper.insertTask(task);
    await loadTasks();
  }

  Future<void> toggleTaskCompletion(Task task) async {
    task.isCompleted = !task.isCompleted;
    await _dbHelper.updateTask(task);
    await loadTasks();
  }

  Future<void> deleteTask(int id) async {
    await _dbHelper.deleteTask(id);
    await loadTasks();
  }

  Future<void> updateTaskDetails(Task task, String newTitle, String newDescription) async {
    task.title = newTitle;
    task.description = newDescription;
    await _dbHelper.updateTask(task);
    await loadTasks();
  }
}