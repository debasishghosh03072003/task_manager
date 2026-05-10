import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/task_model.dart';
import '../providers/auth_provider.dart';
import '../providers/task_provider.dart';
import '../utils/app_colors.dart';
import '../utils/app_constants.dart';
import '../utils/app_utils.dart';
import 'app_button.dart';
import 'app_text_field.dart';

class AddEditTaskSheet extends StatefulWidget {
  final TaskModel? task;

  const AddEditTaskSheet({super.key, this.task});

  static Future<void> show(BuildContext context, {TaskModel? task}) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddEditTaskSheet(task: task),
    );
  }

  @override
  State<AddEditTaskSheet> createState() => _AddEditTaskSheetState();
}

class _AddEditTaskSheetState extends State<AddEditTaskSheet> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descController;
  DateTime? _selectedDate;
  late String _status;

  bool get isEditMode => widget.task != null;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.task?.title ?? '');
    _descController = TextEditingController(text: widget.task?.description ?? '');
    _selectedDate = widget.task?.date ?? DateTime.now();
    _status = widget.task?.status ?? AppConstants.statusPending;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              surface: AppColors.surface,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;
    
    final taskProv = context.read<TaskProvider>();
    final userId = context.read<AuthProvider>().userId;

    if (userId == null) return;

    bool success;
    if (isEditMode) {
      final updatedTask = widget.task!.copyWith(
        title: _titleController.text.trim(),
        description: _descController.text.trim(),
        date: _selectedDate,
        status: _status,
      );
      success = await taskProv.updateTask(updatedTask.id, updatedTask);
    } else {
      final newTask = TaskModel(
        id: '',
        title: _titleController.text.trim(),
        description: _descController.text.trim(),
        date: _selectedDate!,
        status: _status,
        userId: userId,
        createdAt: DateTime.now(),
      );
      success = await taskProv.addTask(newTask);
    }

    if (success && mounted) {
      AppUtils.showSnackbar(
        context,
        isEditMode ? AppConstants.snackTaskUpdated : AppConstants.snackTaskAdded,
        isSuccess: true,
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: [
          BoxShadow(
            color: Colors.black54,
            blurRadius: 20,
            offset: Offset(0, -5),
          ),
        ],
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        left: 24,
        right: 24,
        top: 12,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 24),
            
            Text(
              isEditMode ? 'Edit Task' : 'Create New Task',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 24),

            Form(
              key: _formKey,
              child: Column(
                children: [
                  AppTextField(
                    label: 'Title',
                    hint: 'Enter task title',
                    controller: _titleController,
                    prefixIcon: Icons.title_rounded,
                    validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    label: 'Description',
                    hint: 'Enter task description',
                    controller: _descController,
                    prefixIcon: Icons.description_rounded,
                    maxLines: 3,
                    validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 20),
                  
                  // Date and Status Row
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: _selectDate,
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceLight,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.calendar_today, size: 18, color: AppColors.primary),
                                const SizedBox(width: 8),
                                Text(
                                  DateFormat('MMM dd, yyyy').format(_selectedDate!),
                                  style: const TextStyle(fontSize: 13),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      if (isEditMode)
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceLight,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: _status,
                                isExpanded: true,
                                iconSize: 20,
                                style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
                                dropdownColor: AppColors.surface,
                                items: [
                                  DropdownMenuItem(
                                    value: AppConstants.statusPending,
                                    child: Text(AppConstants.statusPending.toUpperCase()),
                                  ),
                                  DropdownMenuItem(
                                    value: AppConstants.statusCompleted,
                                    child: Text(AppConstants.statusCompleted.toUpperCase()),
                                  ),
                                ],
                                onChanged: (val) => setState(() => _status = val!),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            Consumer<TaskProvider>(
              builder: (context, taskProv, _) {
                return AppButton(
                  text: isEditMode ? 'Update Task' : 'Save Task',
                  onPressed: _handleSave,
                  isLoading: taskProv.isLoading,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
