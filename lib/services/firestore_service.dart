import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/task_model.dart';
import '../utils/app_constants.dart';

/// Service layer for Firestore CRUD operations on tasks.
class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ─── Collection Reference ──────────────────────────────────────

  /// Reference to the tasks collection.
  CollectionReference<Map<String, dynamic>> get _tasksCollection =>
      _db.collection(AppConstants.collectionTasks);

  // ─── Real-time Stream ──────────────────────────────────────────

  /// Returns a real-time stream of tasks for the given [userId],
  /// ordered by creation date descending.
  Stream<List<TaskModel>> getTasksStream(String userId) {
    return _tasksCollection
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => TaskModel.fromFirestore(doc))
              .toList(),
        );
  }

  // ─── Create ────────────────────────────────────────────────────

  /// Adds a new task document to Firestore.
  ///
  /// Returns the auto-generated document ID.
  Future<String> addTask(TaskModel task) async {
    try {
      final docRef = await _tasksCollection.add(task.toFirestore());
      return docRef.id;
    } on FirebaseException catch (e) {
      throw 'Failed to add task: ${e.message}';
    } catch (e) {
      throw 'An unexpected error occurred while adding the task.';
    }
  }

  // ─── Update ────────────────────────────────────────────────────

  /// Updates an existing task document by [taskId].
  Future<void> updateTask(String taskId, TaskModel task) async {
    try {
      await _tasksCollection.doc(taskId).update(task.toFirestore());
    } on FirebaseException catch (e) {
      throw 'Failed to update task: ${e.message}';
    } catch (e) {
      throw 'An unexpected error occurred while updating the task.';
    }
  }

  // ─── Delete ────────────────────────────────────────────────────

  /// Permanently deletes a task document by [taskId].
  Future<void> deleteTask(String taskId) async {
    try {
      await _tasksCollection.doc(taskId).delete();
    } on FirebaseException catch (e) {
      throw 'Failed to delete task: ${e.message}';
    } catch (e) {
      throw 'An unexpected error occurred while deleting the task.';
    }
  }

  // ─── Toggle Status ─────────────────────────────────────────────

  /// Toggles the task's status between 'pending' and 'completed'.
  Future<void> toggleTaskStatus(TaskModel task) async {
    final newStatus = task.isCompleted
        ? AppConstants.statusPending
        : AppConstants.statusCompleted;
    try {
      await _tasksCollection.doc(task.id).update({'status': newStatus});
    } on FirebaseException catch (e) {
      throw 'Failed to update status: ${e.message}';
    } catch (e) {
      throw 'An unexpected error occurred while updating status.';
    }
  }

  // ─── Fetch Single ──────────────────────────────────────────────

  /// Fetches a single task by its [taskId].
  Future<TaskModel?> getTaskById(String taskId) async {
    try {
      final doc = await _tasksCollection.doc(taskId).get();
      if (!doc.exists) return null;
      return TaskModel.fromFirestore(doc);
    } on FirebaseException catch (e) {
      throw 'Failed to fetch task: ${e.message}';
    } catch (e) {
      throw 'An unexpected error occurred while fetching the task.';
    }
  }
}
