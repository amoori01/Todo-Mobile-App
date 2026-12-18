import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../models/todo.dart';
import '../providers/todo_provider.dart';

class TaskFormScreen extends StatefulWidget {
  final String? todoId;

  const TaskFormScreen({super.key, this.todoId});

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  Todo? _existingTodo;
  DateTime? _dueDate;
  bool _notFound = false;

  bool get _isEditing => widget.todoId != null;
  bool get _canSave => _titleController.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      final todos = context.read<TodoProvider>().todos;
      for (final todo in todos) {
        if (todo.id == widget.todoId) {
          _existingTodo = todo;
          break;
        }
      }
      if (_existingTodo == null) {
        _notFound = true;
      } else {
        _titleController.text = _existingTodo!.title;
        _descriptionController.text = _existingTodo!.description;
        _dueDate = _existingTodo!.dueDate;
      }
    }
    _titleController.addListener(_onTitleChanged);
  }

  void _onTitleChanged() => setState(() {});

  Future<void> _chooseDueDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? today,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (selectedDate != null) {
      setState(() => _dueDate = DateUtils.dateOnly(selectedDate));
    }
  }

  void _saveTodo() {
    if (!_canSave || !_formKey.currentState!.validate()) return;
    final provider = context.read<TodoProvider>();
    final title = _titleController.text.trim();
    final note = _descriptionController.text.trim();

    if (_isEditing) {
      provider.updateTodo(
        id: widget.todoId!,
        title: title,
        description: note,
        dueDate: _dueDate,
        clearDueDate: _dueDate == null,
      );
    } else {
      provider.addTodo(title: title, description: note, dueDate: _dueDate);
    }
    context.go('/');
  }

  Future<void> _deleteTodo() async {
    await context.read<TodoProvider>().deleteTodo(widget.todoId!);
    if (!mounted) return;
    context.go('/');
  }

  @override
  void dispose() {
    _titleController.removeListener(_onTitleChanged);
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    if (_notFound) {
      return Scaffold(
        appBar: AppBar(title: const Text('Todo')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.search_off_rounded,
                  size: 42,
                  color: colors.onSurfaceVariant,
                ),
                const SizedBox(height: 14),
                Text(
                  'Todo not found',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => context.go('/'),
                  child: const Text('Back to todos'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing ? 'Todo details' : 'New todo',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                children: [
                  Text(
                    _isEditing ? 'Todo details' : 'What needs doing?',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    _isEditing ? 'Update the details below.' : 'Add a title, then include any details that will help.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    'Title',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _titleController,
                    autofocus: !_isEditing,
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.next,
                    maxLength: 100,
                    decoration: const InputDecoration(
                      hintText: 'e.g. Plan the week',
                    ),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Enter a title to save this todo'
                        : null,
                  ),
                  const SizedBox(height: 22),
                  Text(
                    'Note',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _descriptionController,
                    textCapitalization: TextCapitalization.sentences,
                    maxLines: 5,
                    minLines: 3,
                    maxLength: 500,
                    decoration: const InputDecoration(
                      hintText: 'Add a note (optional)',
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    'Due date',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _chooseDueDate,
                          icon: const Icon(Icons.calendar_today_outlined),
                          label: Text(
                            _dueDate == null
                                ? 'Choose a date'
                                : MaterialLocalizations.of(context)
                                      .formatMediumDate(_dueDate!),
                          ),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(50),
                          ),
                        ),
                      ),
                      if (_dueDate != null) ...[
                        const SizedBox(width: 8),
                        IconButton(
                          tooltip: 'Clear due date',
                          onPressed: () => setState(() => _dueDate = null),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 28),
                  FilledButton.icon(
                    onPressed: _canSave ? _saveTodo : null,
                    icon: Icon(_isEditing ? Icons.check : Icons.add),
                    label: Text(_isEditing ? 'Save todo' : 'Add todo'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(54),
                      backgroundColor: colors.secondary,
                      foregroundColor: colors.onSecondary,
                      textStyle: const TextStyle(fontWeight: FontWeight.w700),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                  ),
                  if (_isEditing) ...[
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: _deleteTodo,
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('Delete todo'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: colors.error,
                        minimumSize: const Size.fromHeight(50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
