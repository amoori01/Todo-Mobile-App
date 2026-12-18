import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../screens/todo_screen.dart';
import '../screens/task_form_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      pageBuilder: (context, state) =>
          MaterialPage<void>(key: state.pageKey, child: const TodoScreen()),
    ),
    GoRoute(
      path: '/todo/new',
      pageBuilder: (context, state) =>
          MaterialPage<void>(key: state.pageKey, child: const TaskFormScreen()),
    ),
    GoRoute(
      path: '/todo/:id',
      pageBuilder: (context, state) {
        final todoId = state.pathParameters['id']!;
        return MaterialPage<void>(
          key: state.pageKey,
          child: TaskFormScreen(todoId: todoId),
        );
      },
    ),
  ],
);
