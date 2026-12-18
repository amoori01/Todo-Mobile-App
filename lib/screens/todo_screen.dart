import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../providers/todo_provider.dart';
import '../theme/theme_provider.dart';

enum _TaskFilter { all, pending, completed }

class TodoScreen extends StatefulWidget {
  const TodoScreen({super.key});

  @override
  State<TodoScreen> createState() => _TodoScreenState();
}

class _TodoScreenState extends State<TodoScreen> {
  static const _undoDuration = Duration(seconds: 3);

  _TaskFilter _filter = _TaskFilter.all;
  Timer? _undoTimer;

  Future<void> _deleteTodo(
    BuildContext context,
    TodoProvider todoProvider,
    String todoId,
    String title,
  ) async {
    final deletedTodo = await todoProvider.deleteTodo(todoId);
    if (!context.mounted || deletedTodo == null) return;
    final colors = Theme.of(context).colorScheme;
    final messenger = ScaffoldMessenger.of(context);
    _undoTimer?.cancel();
    messenger.removeCurrentSnackBar();
    final snackBar = messenger.showSnackBar(
      SnackBar(
        duration: _undoDuration,
        backgroundColor: colors.inverseSurface,
        content: Row(
          children: [
            Icon(
              Icons.delete_outline,
              size: 20,
              color: colors.onInverseSurface,
            ),
            const SizedBox(width: 10),
            Expanded(child: Text('$title deleted')),
          ],
        ),
        action: SnackBarAction(
          label: 'UNDO',
          onPressed: () => todoProvider.undoDelete(deletedTodo),
          textColor: colors.onInverseSurface,
        ),
      ),
    );
    final timer = Timer(_undoDuration, () {
      if (messenger.mounted) messenger.hideCurrentSnackBar();
    });
    _undoTimer = timer;
    snackBar.closed.whenComplete(() {
      timer.cancel();
      if (identical(_undoTimer, timer)) _undoTimer = null;
    });
  }

  @override
  void dispose() {
    _undoTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colors = theme.colorScheme;
    final motionDuration = MediaQuery.of(context).disableAnimations
        ? Duration.zero
        : const Duration(milliseconds: 220);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Checklist',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            tooltip: isDark ? 'Switch to light theme' : 'Switch to dark theme',
            icon: Icon(
              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            ),
            onPressed: () => context.read<ThemeProvider>().setThemeMode(
              isDark ? ThemeMode.light : ThemeMode.dark,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Consumer<TodoProvider>(
        builder: (context, todoProvider, child) {
          final todos = todoProvider.todos;
          final completed = todoProvider.completedTodos.length;
          final pending = todoProvider.pendingTodos.length;
          final progress = todos.isEmpty ? 0.0 : completed / todos.length;
          final visibleTodos = switch (_filter) {
            _TaskFilter.all => todos,
            _TaskFilter.pending => todoProvider.pendingTodos,
            _TaskFilter.completed => todoProvider.completedTodos,
          };

          return SafeArea(
            top: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Make room for what matters.',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'A little progress adds up.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 22),
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: colors.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: _Summary(
                                    label: 'To do',
                                    count: pending,
                                    color: colors.onSurface,
                                  ),
                                ),
                                Container(
                                  width: 1,
                                  height: 38,
                                  color: colors.outlineVariant,
                                ),
                                Expanded(
                                  child: _Summary(
                                    label: 'Completed',
                                    count: completed,
                                    color: colors.onSurface,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: LinearProgressIndicator(
                                value: progress,
                                minHeight: 7,
                                backgroundColor: colors.surface,
                                color: colors.secondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 26),
                      Row(
                        children: [
                          Text(
                            'Your tasks',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 9),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: colors.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '${todos.length}',
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      SegmentedButton<_TaskFilter>(
                        segments: const [
                          ButtonSegment(
                            value: _TaskFilter.all,
                            label: Text('All'),
                          ),
                          ButtonSegment(
                            value: _TaskFilter.pending,
                            label: Text('To do'),
                          ),
                          ButtonSegment(
                            value: _TaskFilter.completed,
                            label: Text('Done'),
                          ),
                        ],
                        selected: {_filter},
                        showSelectedIcon: false,
                        onSelectionChanged: (selection) =>
                            setState(() => _filter = selection.first),
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: AnimatedSwitcher(
                          duration: motionDuration,
                          switchInCurve: Curves.easeOutCubic,
                          switchOutCurve: Curves.easeInCubic,
                          child: visibleTodos.isEmpty
                              ? _EmptyState(
                                  key: ValueKey(
                                    'empty-$_filter-${todos.isEmpty}',
                                  ),
                                  onAdd: () => context.push('/todo/new'),
                                  filter: _filter,
                                  hasTasks: todos.isNotEmpty,
                                )
                              : ListView.separated(
                                  key: ValueKey('list-$_filter'),
                                  padding: const EdgeInsets.only(bottom: 100),
                                  itemCount: visibleTodos.length,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(height: 9),
                                  itemBuilder: (context, index) {
                                    final todo = visibleTodos[index];
                                    final dueDate = todo.dueDate;
                                    final isOverdue =
                                        dueDate != null &&
                                        !todo.isCompleted &&
                                        DateUtils.dateOnly(dueDate).isBefore(
                                          DateUtils.dateOnly(DateTime.now()),
                                        );
                                    return AnimatedContainer(
                                      duration: motionDuration,
                                      curve: Curves.easeOutCubic,
                                      decoration: BoxDecoration(
                                        color: todo.isCompleted
                                            ? colors.surfaceContainerLow
                                            : colors.surface,
                                        border: Border.all(
                                          color: colors.outlineVariant
                                              .withValues(alpha: 0.65),
                                        ),
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: ListTile(
                                        onTap: () =>
                                            context.push('/todo/${todo.id}'),
                                        contentPadding: const EdgeInsets.only(
                                          left: 10,
                                          right: 4,
                                          top: 3,
                                          bottom: 3,
                                        ),
                                        leading: Checkbox(
                                          value: todo.isCompleted,
                                          onChanged: (_) =>
                                              todoProvider.toggleTodo(todo.id),
                                        ),
                                        title: AnimatedOpacity(
                                          duration: motionDuration,
                                          opacity: todo.isCompleted ? 0.68 : 1,
                                          child: Text(
                                            todo.title,
                                            style: theme.textTheme.titleSmall
                                                ?.copyWith(
                                                  fontWeight: FontWeight.w600,
                                                  decoration: todo.isCompleted
                                                      ? TextDecoration
                                                            .lineThrough
                                                      : null,
                                                  color: todo.isCompleted
                                                      ? colors.onSurfaceVariant
                                                      : colors.onSurface,
                                                ),
                                          ),
                                        ),
                                        subtitle:
                                            todo.description.isNotEmpty ||
                                                todo.dueDate != null
                                            ? Padding(
                                                padding: const EdgeInsets.only(
                                                  top: 4,
                                                ),
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    if (todo
                                                        .description
                                                        .isNotEmpty)
                                                      Text(
                                                        todo.description,
                                                        maxLines: 2,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                      ),
                                                    if (dueDate != null)
                                                      Padding(
                                                        padding: EdgeInsets.only(
                                                          top:
                                                              todo
                                                                  .description
                                                                  .isNotEmpty
                                                              ? 4
                                                              : 0,
                                                        ),
                                                        child: Row(
                                                          mainAxisSize:
                                                              MainAxisSize.min,
                                                          children: [
                                                            Icon(
                                                              Icons
                                                                  .event_outlined,
                                                              size: 14,
                                                              color: isOverdue
                                                                  ? colors.error
                                                                  : colors
                                                                        .primary,
                                                            ),
                                                            const SizedBox(
                                                              width: 4,
                                                            ),
                                                            Text(
                                                              '${isOverdue ? 'Overdue' : 'Due'} · ${MaterialLocalizations.of(context).formatMediumDate(dueDate)}',
                                                              style: theme
                                                                  .textTheme
                                                                  .labelSmall
                                                                  ?.copyWith(
                                                                    color:
                                                                        isOverdue
                                                                        ? colors
                                                                              .error
                                                                        : colors
                                                                              .primary,
                                                                    fontWeight:
                                                                        isOverdue
                                                                        ? FontWeight
                                                                              .w700
                                                                        : null,
                                                                  ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                  ],
                                                ),
                                              )
                                            : null,
                                        trailing: IconButton(
                                          tooltip: 'Delete todo',
                                          icon: const Icon(
                                            Icons.delete_outline,
                                          ),
                                          color: colors.error,
                                          onPressed: () => _deleteTodo(
                                            context,
                                            todoProvider,
                                            todo.id,
                                            todo.title,
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/todo/new'),
        icon: const Icon(Icons.add),
        label: const Text('New task'),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({
    required this.label,
    required this.count,
    required this.color,
  });
  final String label;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 5),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$count',
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(color: color, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: Theme.of(context).textTheme.labelMedium
              ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
      ],
    ),
  );
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    super.key,
    required this.onAdd,
    required this.filter,
    required this.hasTasks,
  });
  final VoidCallback onAdd;
  final _TaskFilter filter;
  final bool hasTasks;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final title = hasTasks
        ? (filter == _TaskFilter.pending
              ? 'All caught up'
              : 'Nothing completed yet')
        : 'Start with one small thing';
    final message = hasTasks
        ? (filter == _TaskFilter.pending
              ? 'You’ve finished every task on your list.'
              : 'Completed tasks will show up here.')
        : 'Add a task and your list will take shape.';
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 48),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.checklist_rounded, size: 44, color: colors.secondary),
            const SizedBox(height: 14),
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: colors.onSurfaceVariant),
            ),
            if (!hasTasks) ...[
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add),
                label: const Text('Add your first task'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
