import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/models/task_model.dart';
import '../../domain/providers/task_provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/validators.dart';
import '../theme/app_theme.dart';

class AddEditTaskScreen extends StatefulWidget {
  final TaskModel? task;

  const AddEditTaskScreen({super.key, this.task});

  @override
  State<AddEditTaskScreen> createState() => _AddEditTaskScreenState();
}

class _AddEditTaskScreenState extends State<AddEditTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  
  TaskPriority _priority = TaskPriority.medium;
  DateTime? _dueDate;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    if (widget.task != null) {
      _titleController.text = widget.task!.title;
      _descriptionController.text = widget.task!.description ?? '';
      _priority = widget.task!.priority;
      _dueDate = widget.task!.dueDate;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? now,
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _dueDate = picked;
      });
    }
  }

  void _showValidationSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.orange.shade600,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Future<void> _saveTask() async {
    final isNewTask = widget.task == null;

    // Validate all fields for new tasks
    if (isNewTask) {
      // Check title
      if (_titleController.text.trim().isEmpty) {
        _showValidationSnackBar('Title is required');
        return;
      }

      // Check description
      if (_descriptionController.text.trim().isEmpty) {
        _showValidationSnackBar('Description is required');
        return;
      }

      // Check due date
      if (_dueDate == null) {
        _showValidationSnackBar('Due date is required');
        return;
      }
    }

    // Validate form fields
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    final provider = context.read<TaskProvider>();
    final now = DateTime.now();

    final task = TaskModel(
      id: widget.task?.id,
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim().isEmpty
          ? null
          : _descriptionController.text.trim(),
      dueDate: _dueDate,
      priority: _priority,
      isCompleted: widget.task?.isCompleted ?? false,
      createdAt: widget.task?.createdAt ?? now,
      updatedAt: now,
    );

    final success = widget.task == null
        ? await provider.createTask(task)
        : await provider.updateTask(task);

    if (mounted) {
      if (success) {
        Navigator.of(context).pop(true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(provider.error ?? 'Failed to save task'),
            backgroundColor: Colors.red,
          ),
        );
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isEditing = widget.task != null;
    final isCompleted = widget.task?.isCompleted ?? false;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Task' : 'New Task'),
        actions: [
          if (_isSubmitting)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else
            IconButton(
              icon: const Icon(Icons.check),
              onPressed: _saveTask,
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (isCompleted && isEditing) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.green,
                    width: 2,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.check_circle,
                      color: Colors.green.shade700,
                      size: 28,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Task Completed',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.green.shade700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'This task is marked as completed',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.green.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Title *',
                hintText: 'Enter task title',
                prefixIcon: Icon(Icons.title),
              ),
              validator: Validators.validateTitle,
              textCapitalization: TextCapitalization.sentences,
              enabled: !_isSubmitting,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              decoration: InputDecoration(
                labelText: widget.task == null ? 'Description *' : 'Description',
                hintText: widget.task == null
                    ? 'Enter task description'
                    : 'Enter task description (optional)',
                prefixIcon: const Icon(Icons.description),
              ),
              validator: (value) => Validators.validateDescription(
                value,
                isRequired: widget.task == null,
              ),
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              enabled: !_isSubmitting,
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Row(
                  children: [
                    Text(
                      'Priority',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    if (widget.task == null) ...[
                      const SizedBox(width: 8),
                      Text(
                        '*',
                        style: TextStyle(
                          color: Colors.red,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ],
                ),
                const Spacer(),
                if (isEditing)
                  TextButton.icon(
                    onPressed: () async {
                      final provider = context.read<TaskProvider>();
                      final currentTask = widget.task!;
                      final newCompletedState = !currentTask.isCompleted;
                      final updatedTask = currentTask.copyWith(
                        isCompleted: newCompletedState,
                        updatedAt: DateTime.now(),
                      );
                      final success = await provider.updateTask(updatedTask);
                      if (success && mounted) {
                        Navigator.of(context).pop(true);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Row(
                              children: [
                                Icon(
                                  newCompletedState
                                      ? Icons.check_circle
                                      : Icons.radio_button_unchecked,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  newCompletedState
                                      ? 'Task marked as completed'
                                      : 'Task marked as pending',
                                ),
                              ],
                            ),
                            backgroundColor: newCompletedState
                                ? Colors.green.shade600
                                : Colors.orange.shade600,
                          ),
                        );
                      }
                    },
                    icon: Icon(
                      isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
                      size: 20,
                    ),
                    label: Text(
                      isCompleted ? 'Mark as Pending' : 'Mark as Completed',
                      style: TextStyle(
                        color: isCompleted
                            ? Colors.orange.shade700
                            : Colors.green.shade700,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: TaskPriority.values.map((priority) {
                final isSelected = _priority == priority;
                final color = AppTheme.getPriorityColor(priority, isDark);
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Text(
                        priority.name.toUpperCase(),
                        style: TextStyle(
                          color: isSelected ? Colors.white : null,
                          fontWeight: isSelected ? FontWeight.bold : null,
                        ),
                      ),
                      selected: isSelected,
                      onSelected: _isSubmitting
                          ? null
                          : (selected) {
                              if (selected) {
                                setState(() {
                                  _priority = priority;
                                });
                              }
                            },
                      selectedColor: color,
                      backgroundColor: color.withOpacity(0.2),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Text(
                  'Due Date',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (widget.task == null) ...[
                  const SizedBox(width: 8),
                  Text(
                    '*',
                    style: TextStyle(
                      color: Colors.red,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 12),
            InkWell(
              onTap: _isSubmitting ? null : _selectDate,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: widget.task == null && _dueDate == null
                        ? Colors.red.withOpacity(0.5)
                        : Theme.of(context).colorScheme.outline,
                    width: widget.task == null && _dueDate == null ? 2 : 1,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  color: widget.task == null && _dueDate == null
                      ? Colors.red.withOpacity(0.05)
                      : null,
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.calendar_today,
                      color: widget.task == null && _dueDate == null
                          ? Colors.red
                          : Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _dueDate == null
                            ? widget.task == null
                                ? 'Select due date *'
                                : 'No due date'
                            : '${_dueDate!.day}/${_dueDate!.month}/${_dueDate!.year}',
                        style: TextStyle(
                          fontSize: 16,
                          color: _dueDate == null
                              ? widget.task == null
                                  ? Colors.red.withOpacity(0.7)
                                  : Theme.of(context)
                                      .colorScheme
                                      .onSurface
                                      .withOpacity(0.5)
                              : null,
                          fontWeight: widget.task == null && _dueDate == null
                              ? FontWeight.w500
                              : null,
                        ),
                      ),
                    ),
                    if (_dueDate != null && widget.task != null)
                      IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: _isSubmitting
                            ? null
                            : () {
                                setState(() {
                                  _dueDate = null;
                                });
                              },
                      ),
                  ],
                ),
              ),
            ),
            if (widget.task == null && _dueDate == null) ...[
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.only(left: 16),
                child: Text(
                  'Due date is required',
                  style: TextStyle(
                    color: Colors.red.shade700,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
