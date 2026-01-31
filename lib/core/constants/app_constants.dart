class AppConstants {
  static const String databaseName = 'task_manager.db';
  static const int databaseVersion = 1;
  static const String tasksTable = 'tasks';
  
  static const int splashDuration = 2; // seconds
}

enum TaskPriority {
  low,
  medium,
  high,
}

enum TaskFilter {
  all,
  completed,
  pending,
}

enum TaskSortOption {
  createdAt,
  priority,
  dueDate,
  title,
}
