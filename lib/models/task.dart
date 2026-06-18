import 'package:intl/intl.dart';

class Task {
  int? id; 
  String title;
  String description;
  DateTime dueDate;
  bool isCompleted;

  Task({
    this.id,
    required this.title,
    required this.description,
    required this.dueDate,
    this.isCompleted = false,
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'] as int?,
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      // Safely parse the LocalDate string coming from the backend
      dueDate: json['dueDate'] != null 
          ? DateTime.parse(json['dueDate']) 
          : DateTime.now(),
      // Handles both 'isCompleted' or 'completed' JSON keys depending on Jackson's naming parser
      isCompleted: json['isCompleted'] ?? json['completed'] ?? false,
    );
  }

  // Method to convert a Flutter Task object into a JSON map for Spring Boot POST/PUT requests
  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'description': description,
      // Format DateTime back to a standard 'yyyy-MM-dd' string for Java's LocalDate
      'dueDate': DateFormat('yyyy-MM-dd').format(dueDate),
      'isCompleted': isCompleted,
    };
  }
}