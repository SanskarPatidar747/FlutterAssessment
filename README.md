# Task Manager - Flutter Offline-First App

A clean, offline-first task management application built with Flutter, using SQLite for local storage and Provider for state management.

## Features

- Create, edit, delete, and complete tasks
- Search tasks by title and description
- Sort by priority, due date, title, or creation date
- Filter by All, Completed, or Pending
- Light & Dark mode support
- Offline-first with SQLite persistence
- Swipe to delete with undo functionality

## Setup Instructions

### Prerequisites
- Flutter SDK (3.8.1 or higher)
- Android Studio / VS Code with Flutter extensions

### Installation

```bash
cd frontend
flutter pub get
flutter run
```

### Platform Support
- ✅ Android, iOS, Windows, Linux, macOS
- ❌ Web (SQLite limitations)

## Architecture

### Clean Architecture Pattern

```
lib/
├── core/          # Constants, errors, utils
├── data/          # Database, models, repositories
├── domain/        # Business logic (Provider)
└── presentation/  # UI (screens, widgets, theme)
```

### Key Decisions

1. **Clean Architecture**: Separation of data, domain, and presentation layers for maintainability
2. **Provider**: Simple state management sufficient for app needs
3. **Repository Pattern**: Abstracts database operations for testability
4. **SQLite**: Native offline storage with `sqflite` (mobile) and `sqflite_common_ffi` (desktop)
5. **Client-side Validation**: Immediate feedback with SnackBar messages

## Trade-offs

1. **No Web Support**: SQLite doesn't work natively on web; would require IndexedDB
2. **Provider vs. Riverpod/Bloc**: Chose simplicity over advanced features
3. **Platform-specific DB Init**: Desktop requires FFI initialization, mobile doesn't
4. **In-memory Sorting**: Simpler code vs. database-level sorting (fine for typical task lists)
5. **All Fields Required (New Tasks)**: Ensures data quality; optional when editing
6. **No Backend**: Offline-only per requirements; no sync or multi-device support

## Dependencies

- `sqflite: ^2.3.0` - SQLite for mobile
- `sqflite_common_ffi: ^2.3.0` - SQLite for desktop
- `provider: ^6.1.1` - State management
- `path_provider: ^2.1.1` - Platform-specific paths

## Project Structure

- **Data Layer**: `TaskModel`, `AppDatabase`, `TaskRepository`
- **Domain Layer**: `TaskProvider` (state management)
- **Presentation Layer**: Screens, widgets, theme
