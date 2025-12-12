// ...existing code...
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/task_model.dart';
import '../services/firestore_service.dart';
import '../services/auth_service.dart';
import 'task_edit_screen.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class TaskListScreen extends StatelessWidget {
  const TaskListScreen({super.key});
  String _formatDueDate(dynamic raw) {
    if (raw == null) return 'Due: —';
    DateTime due;
    if (raw is DateTime) {
      due = raw;
    } else if (raw is Timestamp) {
      due = raw.toDate();
    } else {
      due = DateTime.tryParse(raw.toString()) ?? DateTime.now();
    }
    return 'Due: ${DateFormat('MMM d, h:mm a').format(due)}';
  }

  @override
  Widget build(BuildContext context) {
    final firestoreService = FirestoreService();
    final authService = Provider.of<AuthService>(context, listen: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Tasks (Real-time)'),
        backgroundColor: Colors.teal,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await authService.signOut();
            },
            tooltip: 'Logout',
          ),
        ],
      ),
      body: StreamBuilder<List<Task>>(
        // R - READ operation from Firestore
        stream: firestoreService.getTasks(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final tasks = snapshot.data ?? [];

          if (tasks.isEmpty) {
            return const Center(
              child: Text(
                'No tasks yet! Tap + to add one.',
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            );
          }

          return ListView.builder(
            itemCount: tasks.length,
            itemBuilder: (context, index) {
              final task = tasks[index];
              return Dismissible(
                key: Key(task.id),
                direction: DismissDirection.endToStart,
                onDismissed: (direction) {
                  // D - DELETE operation
                  firestoreService.removeTask(task.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('${task.title} dismissed')),
                  );
                },
                background: Container(
                  color: Colors.red,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                child: ListTile(
                  title: Text(
                    task.title,
                    style: TextStyle(
                      decoration: task.isCompleted
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    _formatDueDate(task.dueDate),
                    style: TextStyle(
                      color: task.isCompleted ? Colors.grey : Colors.orange,
                    ),
                  ),
                  trailing: Checkbox(
                    value: task.isCompleted,
                    onChanged: (val) {
                      // U - UPDATE operation (toggle completion)
                      firestoreService.toggleTaskCompletion(task);
                    },
                  ),
                  onTap: () {
                    // Navigate to edit screen for U - UPDATE
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => TaskEditScreen(task: task),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.teal,
        child: const Icon(Icons.add),
        onPressed: () {
          // Navigate to edit screen for C - CREATE
          Navigator.of(context).push(
            MaterialPageRoute(builder: (context) => const TaskEditScreen()),
          );
        },
      ),
    );
  }
}

// ...existing code...
