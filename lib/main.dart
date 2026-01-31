import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'domain/providers/task_provider.dart';
import 'presentation/theme/app_theme.dart';
import 'presentation/screens/splash_screen.dart';

// Conditional import for database initialization
import 'database_init_stub.dart' if (dart.library.io) 'database_init_io.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize database for desktop platforms
  if (!kIsWeb) {
    initializeDatabase();
  }

  runApp(const TaskManagerApp());
}

class TaskManagerApp extends StatelessWidget {
  const TaskManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => TaskProvider(),
      child: MaterialApp(
        title: 'Task Manager',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        home: const SplashScreen(),
        builder: (context, child) {
          // Show error message when running on web
          if (kIsWeb) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (context) => AlertDialog(
                  title: const Row(
                    children: [
                      Icon(Icons.error_outline, color: Colors.red),
                      SizedBox(width: 8),
                      Text('Platform Not Supported'),
                    ],
                  ),
                  content: const Text(
                    'This app uses SQLite for local storage, which has limitations on web browsers.\n\n'
                    'Please run this app on:\n'
                    '• Android (Option 1)\n'
                    '• iOS\n'
                    '• Windows\n'
                    '• Linux\n'
                    '• macOS\n\n'
                    'To run on Android, use: flutter run -d android',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('OK'),
                    ),
                  ],
                ),
              );
            });
          }
          return child!;
        },
      ),
    );
  }
}
