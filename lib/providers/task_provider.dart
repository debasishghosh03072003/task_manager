import 'dart:async';
import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../services/firestore_service.dart';
import '../utils/app_constants.dart';

/// Manages task state: real-time list, CRUD operations, filter/search.
class TaskProvider extends ChangeNotifier {
  final FirestoreService _firestoreService;

  TaskProvider(this._firestoreService);

  // ─── State ─────────────────────────────────────────────────────

  List<TaskModel> _tasks = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _filterStatus = 'all'; // 'all' | 'pending' | 'completed'
  String _searchQuery = '';
  StreamSubscription<List<TaskModel>>? _tasksSubscription;

  // ─── Getters ───────────────────────────────────────────────────

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get filterStatus => _filterStatus;
  String get searchQuery => _searchQuery;

  /// All tasks (raw, unfiltered).
  List<TaskModel> get allTasks => _tasks;

  /// Tasks filtered by status and search query.
  List<TaskModel> get filteredTasks {
    var tasks = _tasks;

    // Apply status filter
    if (_filterStatus == AppConstants.statusPending) {
      tasks = tasks.where((t) => !t.isCompleted).toList();
    } else if (_filterStatus == AppConstants.statusCompleted) {
      tasks = tasks.where((t) => t.isCompleted).toList();
    }

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      tasks = tasks
          .where((t) =>
              t.title.toLowerCase().contains(q) ||
              t.description.toLowerCase().contains(q))
          .toList();
    }

    return tasks;
  }

  /// Count of pending tasks.
  int get pendingCount => _tasks.where((t) => !t.isCompleted).length;

  /// Count of completed tasks.
  int get completedCount => _tasks.where((t) => t.isCompleted).length;

  /// Count of overdue tasks.
  int get overdueCount => _tasks.where((t) => t.isOverdue).length;

  // ─── Real-time Listener ────────────────────────────────────────

  /// Subscribes to real-time Firestore updates for [userId].
  void listenToTasks(String userId) {
    _tasksSubscription?.cancel();
    _setLoading(true);

    _tasksSubscription = _firestoreService.getTasksStream(userId).listen(
      (tasks) {
        _tasks = tasks;
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (error) {
        _errorMessage = error.toString();
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  /// Cancels the Firestore subscription (e.g., on logout).
  void cancelSubscription() {
    _tasksSubscription?.cancel();
    _tasks = [];
    _isLoading = false;
    _errorMessage = null;
    notifyListeners();
  }

  // ─── CRUD ──────────────────────────────────────────────────────

  /// Adds a new task.
  Future<bool> addTask(TaskModel task) async {
    _setLoading(true);
    _clearError();
    try {
      await _firestoreService.addTask(task);
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Updates an existing task.
  Future<bool> updateTask(String taskId, TaskModel task) async {
    _setLoading(true);
    _clearError();
    
    // Optimistic Update
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index != -1) {
      _tasks[index] = task;
      notifyListeners();
    }

    try {
      await _firestoreService.updateTask(taskId, task);
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Deletes a task permanently.
  Future<bool> deleteTask(String taskId) async {
    _clearError();
    try {
      await _firestoreService.deleteTask(taskId);
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  /// Toggles a task's status between pending and completed.
  Future<bool> toggleTaskStatus(TaskModel task) async {
    _clearError();
    
    // Optimistic Update
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      final newStatus = task.isCompleted
          ? AppConstants.statusPending
          : AppConstants.statusCompleted;
      _tasks[index] = task.copyWith(status: newStatus);
      notifyListeners();
    }

    try {
      await _firestoreService.toggleTaskStatus(task);
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  // ─── Filter & Search ───────────────────────────────────────────

  /// Sets the active filter tab.
  void setFilter(String status) {
    _filterStatus = status;
    notifyListeners();
  }

  /// Updates the search query.
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  // ─── Private Helpers ───────────────────────────────────────────

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String message) {
    _errorMessage = message;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
  }
}
