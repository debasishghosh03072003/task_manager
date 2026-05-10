import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/task_provider.dart';
import '../utils/app_colors.dart';
import '../utils/app_constants.dart';
import '../utils/app_utils.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/loading_indicator.dart';
import '../widgets/task_card.dart';
import '../widgets/add_edit_task_sheet.dart';

/// Main dashboard displaying tasks, filters, and a motivational quote.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // 1. Start listening to tasks
      final userId = context.read<AuthProvider>().userId;
      if (userId != null) {
        context.read<TaskProvider>().listenToTasks(userId);
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _handleLogout() async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: AppConstants.dialogLogoutTitle,
      message: AppConstants.dialogLogoutMessage,
      confirmText: AppConstants.labelLogout,
      confirmColor: AppColors.primary,
      icon: Icons.logout_rounded,
    );

    if (confirmed && mounted) {
      context.read<TaskProvider>().cancelSubscription();
      await context.read<AuthProvider>().signOut();
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed(AppConstants.routeLogin);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(context),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [

          // ─── Search & Filters ────────────────────────────────────
          _buildSearchAndFilters(),

          // ─── Task List ───────────────────────────────────────────
          Expanded(
            child: Consumer<TaskProvider>(
              builder: (context, taskProv, _) {
                if (taskProv.isLoading) {
                  return const Center(child: AppLoadingIndicator());
                }

                if (taskProv.errorMessage != null) {
                  return Center(
                    child: Text(
                      taskProv.errorMessage!,
                      style: const TextStyle(color: AppColors.error),
                    ),
                  );
                }

                final tasks = taskProv.filteredTasks;

                if (tasks.isEmpty) {
                  final isFiltering = taskProv.searchQuery.isNotEmpty ||
                      taskProv.filterStatus != 'all';
                  return EmptyStateWidget(
                    title: isFiltering
                        ? 'No tasks found'
                        : 'No tasks yet',
                    subtitle: isFiltering
                        ? 'Try adjusting your filters or search query.'
                        : 'Tap the + button to add your first task.',
                    icon: isFiltering
                        ? Icons.search_off_rounded
                        : Icons.task_rounded,
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.only(bottom: 100, top: 8),
                  itemCount: tasks.length,
                  itemBuilder: (context, index) {
                    final task = tasks[index];
                    return TaskCard(
                      task: task,
                      onTap: () {
                        AddEditTaskSheet.show(context, task: task);
                      },
                      onToggleStatus: () async {
                        final success = await taskProv.toggleTaskStatus(task);
                        if (success && mounted) {
                          AppUtils.showSnackbar(
                            context,
                            task.isCompleted
                                ? AppConstants.snackTaskPending
                                : AppConstants.snackTaskCompleted,
                            isSuccess: !task.isCompleted,
                          );
                        }
                      },
                      onDelete: () async {
                        final confirm = await ConfirmDialog.show(
                          context,
                          title: AppConstants.dialogDeleteTitle,
                          message: AppConstants.dialogDeleteMessage,
                        );
                        if (confirm && mounted) {
                          final success = await taskProv.deleteTask(task.id);
                          if (success && mounted) {
                            AppUtils.showSnackbar(
                              context,
                              AppConstants.snackTaskDeleted,
                            );
                          }
                        }
                      },
                      onEdit: () {
                        AddEditTaskSheet.show(context, task: task);
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          AddEditTaskSheet.show(context);
        },
        child: const Icon(Icons.add_rounded, size: 28),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(AppConstants.appName),
          Consumer<AuthProvider>(
            builder: (context, auth, _) {
              return Text(
                'Hello, ${auth.userDisplayName} 👋',
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w400,
                ),
              );
            },
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.logout_rounded),
          tooltip: 'Logout',
          onPressed: _handleLogout,
        ),
      ],
    );
  }

  Widget _buildSearchAndFilters() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        children: [
          // Search Bar
          TextField(
            controller: _searchController,
            onChanged: (val) {
              context.read<TaskProvider>().setSearchQuery(val);
            },
            style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
            decoration: InputDecoration(
              hintText: 'Search tasks...',
              prefixIcon: const Icon(Icons.search_rounded, size: 20),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        context.read<TaskProvider>().setSearchQuery('');
                        FocusScope.of(context).unfocus();
                      },
                    )
                  : null,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
          ),
          const SizedBox(height: 12),

          // Filter Chips
          Consumer<TaskProvider>(
            builder: (context, taskProv, _) {
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildFilterChip(
                      label: 'All Tasks',
                      value: 'all',
                      currentValue: taskProv.filterStatus,
                      count: taskProv.allTasks.length,
                    ),
                    const SizedBox(width: 8),
                    _buildFilterChip(
                      label: 'Pending',
                      value: AppConstants.statusPending,
                      currentValue: taskProv.filterStatus,
                      count: taskProv.pendingCount,
                    ),
                    const SizedBox(width: 8),
                    _buildFilterChip(
                      label: 'Completed',
                      value: AppConstants.statusCompleted,
                      currentValue: taskProv.filterStatus,
                      count: taskProv.completedCount,
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required String value,
    required String currentValue,
    required int count,
  }) {
    final isSelected = value == currentValue;
    return ChoiceChip(
      label: Text('$label ($count)'),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) {
          context.read<TaskProvider>().setFilter(value);
        }
      },
      backgroundColor: AppColors.surface,
      selectedColor: AppColors.primary.withValues(alpha: 0.2),
      labelStyle: TextStyle(
        color: isSelected ? AppColors.primaryLight : AppColors.textSecondary,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
        fontSize: 13,
      ),
      side: BorderSide(
        color: isSelected ? AppColors.primary : AppColors.border,
        width: 1,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    );
  }
}
