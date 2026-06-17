import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/task.dart';

class ApiService {
  // Fetch mock data from JSONPlaceholder REST API
  Future<List<Task>> fetchExternalTasks() async {
    final response = await http.get(
      Uri.parse('https://jsonplaceholder.typicode.com/todos?_limit=10'),
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      
      return data.map((json) {
        return Task(
          id: json['id'],
          title: json['title'],
          description: 'Created by User Account #${json['userId']}',
          dueDate: DateTime.now().add(const Duration(days: 3)), 
          isCompleted: json['completed'],
        );
      }).toList();
    } else {
      throw Exception('Failed to fetch collaborative tasks');
    }
  }
}