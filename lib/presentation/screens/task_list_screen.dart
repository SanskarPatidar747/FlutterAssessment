import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/providers/task_provider.dart';
import '../../data/models/task_model.dart';
import '../../core/constants/app_constants.dart';
import '../widgets/task_tile.dart';
import '../widgets/empty_state.dart';
import 'add_edit_task_screen.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _isSearchExpanded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TaskProvider>().loadTasks();
    });
    _searchController.addListener(() {
      context.read<TaskProvider>().setSearchQuery(_searchController.text);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showUndoSnackBar(TaskModel task) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.delete_outline, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Task "${task.title}" deleted',
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.red.shade600,
        action: SnackBarAction(
          label: 'UNDO',
          textColor: Colors.white,
          onPressed: () async {
            await context.read<TaskProvider>().createTask(task);
            if (mounted) {
              ScaffoldMessenger.of(context).hideCurrentSnackBar();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Row(
                    children: [
                      Icon(Icons.check_circle, color: Colors.white),
                      SizedBox(width: 12),
                      Text('Task restored'),
                    ],
                  ),
                  backgroundColor: Colors.green,
                  duration: Duration(seconds: 2),
                ),
              );
            }
          },
        ),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  void _showCompletionSnackBar(TaskModel task, bool isCompleted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
              color: Colors.white,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                isCompleted
                    ? 'Task "${task.title}" marked as completed'
                    : 'Task "${task.title}" marked as pending',
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
        backgroundColor: isCompleted ? Colors.green.shade600 : Colors.orange.shade600,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _handleDelete(TaskModel task) async {
    final success = await context.read<TaskProvider>().deleteTask(task.id!);
    if (success && mounted) {
      _showUndoSnackBar(task);
    }
  }

  String _getFilterLabel(TaskFilter filter) {
    switch (filter) {
      case TaskFilter.all:
        return 'All Tasks';
      case TaskFilter.completed:
        return 'Completed';
      case TaskFilter.pending:
        return 'Pending';
    }
  }

  String _getEmptyMessage(TaskFilter filter) {
    switch (filter) {
      case TaskFilter.all:
        return 'No tasks yet.\nTap + to create your first task!';
      case TaskFilter.completed:
        return 'No completed tasks yet.';
      case TaskFilter.pending:
        return 'No pending tasks.\nGreat job!';
    }
  }

  String _getSortLabel(TaskSortOption sort) {
    switch (sort) {
      case TaskSortOption.priority:
        return 'Priority';
      case TaskSortOption.dueDate:
        return 'Due Date';
      case TaskSortOption.title:
        return 'Title';
      case TaskSortOption.createdAt:
        return 'Newest First';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: _isSearchExpanded
            ? TextField(
                controller: _searchController,
                autofocus: true,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  hintText: 'Search tasks...',
                  hintStyle: TextStyle(color: Colors.white70),
                  border: InputBorder.none,
                  prefixIcon: Icon(Icons.search, color: Colors.white70),
                ),
              )
            : const Text('Task Manager'),
        actions: [
          IconButton(
            icon: Icon(_isSearchExpanded ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                _isSearchExpanded = !_isSearchExpanded;
                if (!_isSearchExpanded) {
                  _searchController.clear();
                }
              });
            },
          ),
          Consumer<TaskProvider>(
            builder: (context, provider, _) {
              return PopupMenuButton<String>(
                icon: const Icon(Icons.sort),
                onSelected: (value) {
                  switch (value) {
                    case 'priority':
                      provider.setSortOption(TaskSortOption.priority);
                      break;
                    case 'dueDate':
                      provider.setSortOption(TaskSortOption.dueDate);
                      break;
                    case 'title':
                      provider.setSortOption(TaskSortOption.title);
                      break;
                    case 'createdAt':
                      provider.setSortOption(TaskSortOption.createdAt);
                      break;
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'createdAt',
                    child: Row(
                      children: [
                        Icon(Icons.access_time, size: 20),
                        SizedBox(width: 8),
                        Text('Newest First'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'priority',
                    child: Row(
                      children: [
                        Icon(Icons.flag, size: 20),
                        SizedBox(width: 8),
                        Text('Priority'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'dueDate',
                    child: Row(
                      children: [
                        Icon(Icons.calendar_today, size: 20),
                        SizedBox(width: 8),
                        Text('Due Date'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'title',
                    child: Row(
                      children: [
                        Icon(Icons.sort_by_alpha, size: 20),
                        SizedBox(width: 8),
                        Text('Title'),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
          Consumer<TaskProvider>(
            builder: (context, provider, _) {
              return PopupMenuButton<TaskFilter>(
                icon: const Icon(Icons.filter_list),
                onSelected: (filter) => provider.setFilter(filter),
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: TaskFilter.all,
                    child: Text('All Tasks'),
                  ),
                  const PopupMenuItem(
                    value: TaskFilter.completed,
                    child: Text('Completed'),
                  ),
                  const PopupMenuItem(
                    value: TaskFilter.pending,
                    child: Text('Pending'),
                  ),
                ],
              );
            },
          ),
        ],
      ),
      body: Consumer<TaskProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    provider.error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => provider.loadTasks(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (provider.tasks.isEmpty) {
            String message = _getEmptyMessage(provider.currentFilter);
            if (provider.searchQuery.isNotEmpty) {
              message = 'No tasks found for "${provider.searchQuery}"';
            }
            return EmptyState(
              message: message,
              icon: provider.searchQuery.isNotEmpty
                  ? Icons.search_off
                  : Icons.task_outlined,
            );
          }

          return Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                color: Theme.of(context).colorScheme.surfaceVariant,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.filter_alt,
                          size: 20,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _getFilterLabel(provider.currentFilter),
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: Theme.of(context).colorScheme.primary,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ],
                    ),
                    if (provider.searchQuery.isNotEmpty ||
                        provider.currentSort != TaskSortOption.createdAt) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          if (provider.searchQuery.isNotEmpty)
                            Chip(
                              label: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.search, size: 16),
                                  const SizedBox(width: 4),
                                  Text('Search: ${provider.searchQuery}'),
                                ],
                              ),
                              onDeleted: () {
                                _searchController.clear();
                              },
                            ),
                          if (provider.currentSort != TaskSortOption.createdAt)
                            Chip(
                              label: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.sort, size: 16),
                                  const SizedBox(width: 4),
                                  Text(_getSortLabel(provider.currentSort)),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: provider.tasks.length,
                  itemBuilder: (context, index) {
                    final task = provider.tasks[index];
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                      child: TaskTile(
                        task: task,
                        onTap: () async {
                          final result = await Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => AddEditTaskScreen(task: task),
                            ),
                          );
                          if (result == true && mounted) {
                            provider.loadTasks();
                          }
                        },
                        onToggleComplete: () {
                          final wasCompleted = task.isCompleted;
                          provider.toggleTaskCompletion(task);
                          if (mounted) {
                            _showCompletionSnackBar(task, !wasCompleted);
                          }
                        },
                        onDelete: () => _handleDelete(task),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => const AddEditTaskScreen(),
            ),
          );
          if (result == true && mounted) {
            context.read<TaskProvider>().loadTasks();
          }
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Task'),
      ),
    );
  }
}
