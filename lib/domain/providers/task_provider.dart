import 'package:flutter/foundation.dart';
import '../../data/models/task_model.dart';
import '../../data/repositories/task_repository.dart';
import '../../core/constants/app_constants.dart';
import '../../core/error/app_exceptions.dart';

class TaskProvider with ChangeNotifier {
  final TaskRepository _repository = TaskRepository();

  List<TaskModel> _allTasks = [];
  List<TaskModel> _tasks = [];
  TaskFilter _currentFilter = TaskFilter.all;
  TaskSortOption _currentSort = TaskSortOption.createdAt;
  String _searchQuery = '';
  bool _isLoading = false;
  String? _error;

  List<TaskModel> get tasks => _tasks;
  TaskFilter get currentFilter => _currentFilter;
  TaskSortOption get currentSort => _currentSort;
  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadTasks() async {
    _setLoading(true);
    _error = null;
    try {
      _allTasks = await _repository.getTasksByFilter(_currentFilter);
      _applyFiltersAndSort();
      notifyListeners();
    } catch (e) {
      _error = e is AppException ? e.message : 'An unexpected error occurred';
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  void _applyFiltersAndSort() {
    // Apply search filter
    List<TaskModel> filtered = _allTasks;
    if (_searchQuery.isNotEmpty) {
      filtered = _allTasks.where((task) {
        final title = task.title.toLowerCase();
        final description = task.description?.toLowerCase() ?? '';
        final query = _searchQuery.toLowerCase();
        return title.contains(query) || description.contains(query);
      }).toList();
    }

    // Apply sorting
    filtered.sort((a, b) {
      switch (_currentSort) {
        case TaskSortOption.priority:
          final priorityOrder = {
            TaskPriority.high: 3,
            TaskPriority.medium: 2,
            TaskPriority.low: 1,
          };
          final aPriority = priorityOrder[a.priority] ?? 0;
          final bPriority = priorityOrder[b.priority] ?? 0;
          if (aPriority != bPriority) {
            return bPriority.compareTo(aPriority); // High to low
          }
          // If same priority, sort by due date
          return _compareDueDates(a, b);
        case TaskSortOption.dueDate:
          return _compareDueDates(a, b);
        case TaskSortOption.title:
          return a.title.toLowerCase().compareTo(b.title.toLowerCase());
        case TaskSortOption.createdAt:
          return b.createdAt.compareTo(a.createdAt); // Newest first
      }
    });

    _tasks = filtered;
  }

  int _compareDueDates(TaskModel a, TaskModel b) {
    if (a.dueDate == null && b.dueDate == null) return 0;
    if (a.dueDate == null) return 1; // Tasks without due date go to end
    if (b.dueDate == null) return -1;
    return a.dueDate!.compareTo(b.dueDate!); // Earliest first
  }

  Future<void> setFilter(TaskFilter filter) async {
    if (_currentFilter == filter) return;
    _currentFilter = filter;
    await loadTasks();
  }

  void setSortOption(TaskSortOption sortOption) {
    if (_currentSort == sortOption) return;
    _currentSort = sortOption;
    _applyFiltersAndSort();
    notifyListeners();
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    _applyFiltersAndSort();
    notifyListeners();
  }

  Future<bool> createTask(TaskModel task) async {
    _error = null;
    try {
      final now = DateTime.now();
      final newTask = task.copyWith(createdAt: now, updatedAt: now);
      await _repository.insertTask(newTask);
      await loadTasks();
      return true;
    } catch (e) {
      _error = e is AppException ? e.message : 'Failed to create task';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateTask(TaskModel task) async {
    _error = null;
    try {
      final updatedTask = task.copyWith(updatedAt: DateTime.now());
      await _repository.updateTask(updatedTask);
      await loadTasks();
      return true;
    } catch (e) {
      _error = e is AppException ? e.message : 'Failed to update task';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteTask(int id) async {
    _error = null;
    try {
      await _repository.deleteTask(id);
      await loadTasks();
      return true;
    } catch (e) {
      _error = e is AppException ? e.message : 'Failed to delete task';
      notifyListeners();
      return false;
    }
  }

  Future<void> toggleTaskCompletion(TaskModel task) async {
    final updatedTask = task.copyWith(
      isCompleted: !task.isCompleted,
      updatedAt: DateTime.now(),
    );
    await updateTask(updatedTask);
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
