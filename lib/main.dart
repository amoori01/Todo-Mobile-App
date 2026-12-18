import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/todo_provider.dart';
import 'theme/app_theme.dart';
import 'theme/theme_provider.dart';

import 'routes/app_router.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final themeProvider = ThemeProvider();
  final todoProvider = TodoProvider();
  await themeProvider.loadThemeMode();
  await todoProvider.loadTodos();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => todoProvider),
        ChangeNotifierProvider(create: (_) => themeProvider),
      ],
      child: const ChecklistApp(),
    ),
  );
}

class ChecklistApp extends StatelessWidget {
  const ChecklistApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp.router(
          debugShowCheckedModeBanner: false,
          title: 'Checklist App',
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeProvider.themeMode,
          routerConfig: appRouter,
        );
      },
    );
  }
}
