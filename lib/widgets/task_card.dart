import 'package:flutter/material.dart';

import '../models/task_model.dart';
import '../utils/app_colors.dart';

/// A beautiful task card showing title, description, date, and status.
/// Supports swipe-to-delete and tap-to-complete.
class TaskCard extends StatelessWidget {
  final TaskModel task;
  final VoidCallback onTap;
  final VoidCallback onToggleStatus;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  const TaskCard({
    super.key,
    required this.task,
    required this.onTap,
    required this.onToggleStatus,
    required this.onDelete,
    required this.onEdit,
  });

  Color get _statusColor {
    if (task.isCompleted) return AppColors.taskCompleted;
    if (task.isOverdue) return AppColors.taskOverdue;
    return AppColors.taskPending;
  }

  String get _statusLabel {
    if (task.isCompleted) return 'Completed';
    if (task.isOverdue) return 'Overdue';
    return 'Pending';
  }

  IconData get _statusIcon {
    if (task.isCompleted) return Icons.check_circle_rounded;
    if (task.isOverdue) return Icons.warning_rounded;
    return Icons.radio_button_unchecked_rounded;
  }

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(task.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (direction) async => false, // Custom confirm via onDelete
      background: _buildDismissBackground(),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            gradient: task.isCompleted
                ? LinearGradient(
                    colors: [
                      AppColors.taskCompleted.withValues(alpha: 0.08),
                      AppColors.surface,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : task.isOverdue
                    ? LinearGradient(
                        colors: [
                          AppColors.taskOverdue.withValues(alpha: 0.08),
                          AppColors.surface,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : AppColors.cardGradient,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: _statusColor.withValues(alpha: 0.3),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: _statusColor.withValues(alpha: 0.08),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ─── Header Row ──────────────────────────────────
                Row(
                  children: [
                    // Status toggle button
                    GestureDetector(
                      onTap: onToggleStatus,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: task.isCompleted
                              ? AppColors.taskCompleted.withValues(alpha: 0.2)
                              : Colors.transparent,
                          border: Border.all(
                            color: _statusColor,
                            width: 2,
                          ),
                        ),
                        child: task.isCompleted
                            ? const Icon(
                                Icons.check_rounded,
                                color: AppColors.taskCompleted,
                                size: 16,
                              )
                            : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Title
                    Expanded(
                      child: Text(
                        task.title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: task.isCompleted
                              ? AppColors.textHint
                              : AppColors.textPrimary,
                          decoration: task.isCompleted
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                          decorationColor: AppColors.textHint,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    // Action menu
                    _buildActionMenu(context),
                  ],
                ),

                // ─── Description ─────────────────────────────────
                if (task.description.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.only(left: 38),
                    child: Text(
                      task.description,
                      style: TextStyle(
                        fontSize: 13,
                        color: task.isCompleted
                            ? AppColors.textHint
                            : AppColors.textSecondary,
                        height: 1.5,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],

                const SizedBox(height: 12),

                // ─── Footer Row ───────────────────────────────────
                Padding(
                  padding: const EdgeInsets.only(left: 38),
                  child: Row(
                    children: [
                      // Date chip
                      _buildChip(
                        icon: Icons.calendar_today_rounded,
                        label: task.formattedDate,
                        color: _statusColor,
                      ),
                      const SizedBox(width: 8),
                      // Status chip
                      _buildChip(
                        icon: _statusIcon,
                        label: _statusLabel,
                        color: _statusColor,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildChip({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 0.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDismissBackground() {
    return Container(
      alignment: Alignment.centerRight,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.only(right: 24),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.error.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: const Icon(
        Icons.delete_rounded,
        color: AppColors.error,
        size: 28,
      ),
    );
  }

  Widget _buildActionMenu(BuildContext context) {
    return PopupMenuButton<String>(
      icon: const Icon(
        Icons.more_vert_rounded,
        color: AppColors.textHint,
        size: 20,
      ),
      color: AppColors.surfaceLight,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      elevation: 8,
      itemBuilder: (_) => [
        PopupMenuItem(
          value: 'toggle',
          child: Row(
            children: [
              Icon(
                task.isCompleted
                    ? Icons.radio_button_unchecked_rounded
                    : Icons.check_circle_outline_rounded,
                size: 18,
                color: task.isCompleted
                    ? AppColors.taskPending
                    : AppColors.taskCompleted,
              ),
              const SizedBox(width: 10),
              Text(
                task.isCompleted ? 'Mark Pending' : 'Mark Complete',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'edit',
          child: Row(
            children: const [
              Icon(Icons.edit_rounded, size: 18, color: AppColors.info),
              SizedBox(width: 10),
              Text(
                'Edit',
                style: TextStyle(color: AppColors.textPrimary, fontSize: 14),
              ),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'delete',
          child: Row(
            children: const [
              Icon(Icons.delete_rounded, size: 18, color: AppColors.error),
              SizedBox(width: 10),
              Text(
                'Delete',
                style: TextStyle(color: AppColors.error, fontSize: 14),
              ),
            ],
          ),
        ),
      ],
      onSelected: (value) {
        switch (value) {
          case 'toggle':
            onToggleStatus();
          case 'edit':
            onEdit();
          case 'delete':
            onDelete();
        }
      },
    );
  }
}
