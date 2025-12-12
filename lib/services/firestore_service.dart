import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/task_model.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  // Get the current user's ID
  final String? userId = FirebaseAuth.instance.currentUser?.uid;

  // 1. READ: Get a stream of tasks for the current user (Real-time update)
  Stream<List<Task>> getTasks() {
    if (userId == null) {
      return Stream.value([]);
    }
    // Query Firestore: Order by due date, filter by the current user's ID
    return _db
        .collection('tasks')
        .where('userId', isEqualTo: userId)
        .orderBy('dueDate', descending: false)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => Task.fromFirestore(doc)).toList(),
        );
  }

  // 2. CREATE / UPDATE: Save a new task or update an existing one
  Future<void> saveTask(Task task) async {
    // If task.id is empty, it's a new task, otherwise, it's an update
    if (task.id.isEmpty) {
      // CREATE
      await _db.collection('tasks').add(task.toMap());
    } else {
      // UPDATE
      await _db.collection('tasks').doc(task.id).update(task.toMap());
    }
  }

  // 3. DELETE: Remove a task
  Future<void> removeTask(String taskId) {
    return _db.collection('tasks').doc(taskId).delete();
  }

  // Helper function to toggle completion status
  Future<void> toggleTaskCompletion(Task task) {
    return _db.collection('tasks').doc(task.id).update({
      'isCompleted': !task.isCompleted,
    });
  }
}
