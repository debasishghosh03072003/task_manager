import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../utils/app_constants.dart';

/// Represents a single task document in Firestore.
class TaskModel {
  final String id;
  final String title;
  final String description;
  final DateTime date;
  final String status; // 'pending' | 'completed'
  final String userId;
  final DateTime createdAt;

  const TaskModel({
    required this.id,
    required this.title,
    required this.description,
    required this.date,
    required this.status,
    required this.userId,
    required this.createdAt,
  });

  /// Whether the task has been completed.
  bool get isCompleted => status == AppConstants.statusCompleted;

  /// Whether the task is overdue (pending and date is past).
  bool get isOverdue {
    if (isCompleted) return false;
    final today = DateTime.now();
    return date.isBefore(DateTime(today.year, today.month, today.day));
  }

  /// Formatted date string e.g. "May 15, 2025".
  String get formattedDate => DateFormat('MMM dd, yyyy').format(date);

  /// Formatted created-at string.
  String get formattedCreatedAt =>
      DateFormat('MMM dd, yyyy • hh:mm a').format(createdAt);

  // ─── Firestore Conversion ──────────────────────────────────────

  /// Creates a [TaskModel] from a Firestore [DocumentSnapshot].
  factory TaskModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return TaskModel(
      id: doc.id,
      title: data['title'] as String? ?? '',
      description: data['description'] as String? ?? '',
      date: (data['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      status: data['status'] as String? ?? AppConstants.statusPending,
      userId: data['userId'] as String? ?? '',
      createdAt:
          (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  /// Converts this model to a Firestore-compatible map.
  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'description': description,
      'date': Timestamp.fromDate(date),
      'status': status,
      'userId': userId,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  /// Returns a copy of this task with optionally modified fields.
  TaskModel copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? date,
    String? status,
    String? userId,
    DateTime? createdAt,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      date: date ?? this.date,
      status: status ?? this.status,
      userId: userId ?? this.userId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() =>
      'TaskModel(id: $id, title: $title, status: $status, date: $formattedDate)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TaskModel && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
