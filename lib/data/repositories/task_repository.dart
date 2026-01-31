import '../database/app_database.dart';
import '../models/task_model.dart';
import '../../core/constants/app_constants.dart';
import '../../core/error/app_exceptions.dart';

class TaskRepository {
  Future<List<TaskModel>> getAllTasks() async {
    try {
      final db = await AppDatabase.database;
      final maps = await db.query(
        AppConstants.tasksTable,
        orderBy: 'createdAt DESC',
      );
      return maps.map((map) => TaskModel.fromMap(map)).toList();
    } catch (e) {
      throw AppDatabaseException('Failed to fetch tasks: ${e.toString()}');
    }
  }

  Future<List<TaskModel>> getTasksByFilter(TaskFilter filter) async {
    try {
      final db = await AppDatabase.database;
      List<Map<String, dynamic>> maps;

      switch (filter) {
        case TaskFilter.completed:
          maps = await db.query(
            AppConstants.tasksTable,
            where: 'isCompleted = ?',
            whereArgs: [1],
            orderBy: 'createdAt DESC',
          );
          break;
        case TaskFilter.pending:
          maps = await db.query(
            AppConstants.tasksTable,
            where: 'isCompleted = ?',
            whereArgs: [0],
            orderBy: 'createdAt DESC',
          );
          break;
        case TaskFilter.all:
          maps = await db.query(
            AppConstants.tasksTable,
            orderBy: 'createdAt DESC',
          );
      }

      return maps.map((map) => TaskModel.fromMap(map)).toList();
    } catch (e) {
      throw AppDatabaseException('Failed to fetch tasks: ${e.toString()}');
    }
  }

  Future<TaskModel> insertTask(TaskModel task) async {
    try {
      final db = await AppDatabase.database;
      final id = await db.insert(AppConstants.tasksTable, task.toMap());
      return task.copyWith(id: id);
    } catch (e) {
      throw AppDatabaseException('Failed to create task: ${e.toString()}');
    }
  }

  Future<int> updateTask(TaskModel task) async {
    try {
      final db = await AppDatabase.database;
      return await db.update(
        AppConstants.tasksTable,
        task.toMap(),
        where: 'id = ?',
        whereArgs: [task.id],
      );
    } catch (e) {
      throw AppDatabaseException('Failed to update task: ${e.toString()}');
    }
  }

  Future<int> deleteTask(int id) async {
    try {
      final db = await AppDatabase.database;
      return await db.delete(
        AppConstants.tasksTable,
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      throw AppDatabaseException('Failed to delete task: ${e.toString()}');
    }
  }

  Future<TaskModel?> getTaskById(int id) async {
    try {
      final db = await AppDatabase.database;
      final maps = await db.query(
        AppConstants.tasksTable,
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );
      if (maps.isEmpty) return null;
      return TaskModel.fromMap(maps.first);
    } catch (e) {
      throw AppDatabaseException('Failed to fetch task: ${e.toString()}');
    }
  }
}
