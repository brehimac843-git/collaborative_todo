import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart'; 
import '../viewmodels/task_viewmodel.dart';
import '../models/task.dart';

class TaskListScreen extends StatefulWidget {
  @override
  _TaskListScreenState createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  @override
  void initState() {
    super.initState();
    // Pre-load local storage data and trigger REST API web fetches instantly
    Provider.of<TaskViewModel>(context, listen: false).loadTasks();
    Provider.of<TaskViewModel>(context, listen: false).loadExternalTasks();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2, // 2 Tabs: My Tasks (SQLite) & Collaborative (REST API)
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Collaborative To-Do'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.storage), text: 'My Tasks (Local)'),
              Tab(icon: Icon(Icons.cloud), text: 'Other Users (API)'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // TAB 1: LOCAL SQLITE TASKS
            Consumer<TaskViewModel>(
              builder: (context, viewModel, child) {
                if (viewModel.tasks.isEmpty) {
                  return const Center(child: Text('No local tasks yet.'));
                }
                return _buildTaskList(viewModel.tasks, viewModel, isLocal: true);
              },
            ),
            
            // TAB 2: EXTERNAL REST API TASKS
            Consumer<TaskViewModel>(
              builder: (context, viewModel, child) {
                if (viewModel.isLoadingExternal) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (viewModel.externalTasks.isEmpty) {
                  return const Center(child: Text('Could not load user data.'));
                }
                return _buildTaskList(viewModel.externalTasks, viewModel, isLocal: false);
              },
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => _showAddTaskDialog(context),
          child: const Icon(Icons.add),
        ),
      ),
    );
  }

  // Reusable list view container built with ExpansionTiles to collapse long descriptions safely
  Widget _buildTaskList(List<Task> taskList, TaskViewModel viewModel, {required bool isLocal}) {
    return ListView.builder(
      itemCount: taskList.length,
      itemBuilder: (context, index) {
        final task = taskList[index];
        
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          elevation: 1,
          child: ExpansionTile(
            // Left icon showing completion state
            leading: Icon(
              task.isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
              color: task.isCompleted ? Colors.green : Colors.grey,
            ),
            
            // Clear title layout
            title: Text(
              task.title,
              style: TextStyle(
                decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                color: task.isCompleted ? Colors.grey : Colors.black,
                fontWeight: FontWeight.w600,
              ),
            ),
            
            // Due Date field stays visible on the face of the item at all times
            subtitle: Text(
              'Due: ${DateFormat('yyyy-MM-dd').format(task.dueDate)}',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.blueGrey),
            ),
            
            // Custom action panel packing context menus alongside an explicit expand indicator
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isLocal) 
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert),
                    onSelected: (value) {
                      if (value == 'toggle') viewModel.toggleTaskCompletion(task);
                      if (value == 'edit') _showEditTaskDialog(context, task);
                      if (value == 'delete') viewModel.deleteTask(task.id!);
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(value: 'toggle', child: Text(task.isCompleted ? 'Mark Incomplete' : 'Mark Complete')),
                      const PopupMenuItem(value: 'edit', child: Text('Edit Task')),
                      const PopupMenuItem(value: 'delete', child: Text('Delete Task', style: TextStyle(color: Colors.red))),
                    ],
                  ),
                const Icon(Icons.keyboard_arrow_down), 
              ],
            ),
            
            // Hidden panel: Slides outward only upon tap selection to show descriptions safely
            childrenPadding: const EdgeInsets.all(16.0),
            expandedCrossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Divider(height: 1),
              const SizedBox(height: 10),
              Text(
                task.description.isEmpty ? 'Aucune description fournie.' : task.description,
                style: const TextStyle(fontSize: 14, color: Colors.black87, height: 1.4),
              ),
            ],
          ),
        );
      },
    );
  }

  // Dialog to Add a Task with input fields
  void _showAddTaskDialog(BuildContext context) {
    final titleController = TextEditingController();
    final descController = TextEditingController();
    final dateController = TextEditingController(text: DateFormat('yyyy-MM-dd').format(DateTime.now()));
    DateTime selectedDate = DateTime.now();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('New Task'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleController, decoration: const InputDecoration(labelText: 'Title')),
            TextField(controller: descController, decoration: const InputDecoration(labelText: 'Description')),
            const SizedBox(height: 10),
            TextField(
              controller: dateController,
              readOnly: true,
              decoration: const InputDecoration(labelText: 'Due Date', suffixIcon: Icon(Icons.calendar_month)),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: selectedDate,
                  firstDate: DateTime.now().subtract(const Duration(days: 365)),
                  lastDate: DateTime.now().add(const Duration(days: 3650)),
                );
                if (picked != null) {
                  selectedDate = picked;
                  dateController.text = DateFormat('yyyy-MM-dd').format(picked);
                }
              },
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (titleController.text.isNotEmpty) {
                final newTask = Task(title: titleController.text, description: descController.text, dueDate: selectedDate);
                Provider.of<TaskViewModel>(context, listen: false).addTask(newTask);
              }
              Navigator.pop(context);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  // Dialog to Edit an Existing Task
  void _showEditTaskDialog(BuildContext context, Task task) {
    final titleController = TextEditingController(text: task.title);
    final descController = TextEditingController(text: task.description);
    final dateController = TextEditingController(text: DateFormat('yyyy-MM-dd').format(task.dueDate));
    DateTime selectedDate = task.dueDate;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Task'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleController, decoration: const InputDecoration(labelText: 'Title')),
            TextField(controller: descController, decoration: const InputDecoration(labelText: 'Description')),
            const SizedBox(height: 10),
            TextField(
              controller: dateController,
              readOnly: true,
              decoration: const InputDecoration(labelText: 'Due Date', suffixIcon: Icon(Icons.calendar_month)),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: selectedDate,
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2100),
                );
                if (picked != null) {
                  selectedDate = picked;
                  dateController.text = DateFormat('yyyy-MM-dd').format(picked);
                }
              },
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              task.dueDate = selectedDate; 
              Provider.of<TaskViewModel>(context, listen: false).updateTaskDetails(task, titleController.text, descController.text);
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}