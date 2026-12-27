import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:peng_pao_app/core/db/app_database.dart';
import 'package:peng_pao_app/core/providers.dart';
import 'package:peng_pao_app/features/tasks/tasks_controller.dart';
import 'package:peng_pao_app/features/timer/timer_controller.dart';
import 'package:peng_pao_app/l10n/l10n.dart';

class TasksScreen extends ConsumerStatefulWidget {
  const TasksScreen({super.key});

  @override
  ConsumerState<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends ConsumerState<TasksScreen> {
  Future<void> _setDone(Task task, bool done) async {
    await ref.read(taskRepositoryProvider).setDone(task.id, done: done);
  }

  void _toggleSelected(Task task) {
    final current = ref.read(currentTaskIdProvider);
    ref
        .read(currentTaskIdProvider.notifier)
        .select(current == task.id ? null : task.id);
  }

  Future<void> _delete(Task task) async {
    await ref.read(taskRepositoryProvider).delete(task.id);
    if (!mounted) return;
    if (ref.read(currentTaskIdProvider) == task.id) {
      ref.read(currentTaskIdProvider.notifier).select(null);
    }
  }

  Future<void> _addTask() async {
    final title = await showDialog<String>(
      context: context,
      builder: (context) => const _AddTaskDialog(),
    );
    if (title == null || !mounted) return;
    final trimmed = title.trim();
    if (trimmed.isEmpty) return;
    await ref.read(taskRepositoryProvider).create(trimmed);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tasks = ref.watch(tasksProvider);
    final selectedTaskId = ref.watch(currentTaskIdProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.appBarTasks)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => unawaited(_addTask()),
        icon: const Icon(Icons.add),
        label: Text(l10n.taskAdd),
      ),
      body: tasks.when(
        data: (list) {
          if (list.isEmpty) {
            return Center(child: Text(l10n.tasksEmpty));
          }
          return ListView.separated(
            padding: const EdgeInsets.only(bottom: 96),
            itemCount: list.length,
            separatorBuilder: (context, index) =>
                const Divider(height: 1, indent: 16, endIndent: 16),
            itemBuilder: (context, index) {
              final task = list[index];
              return _TaskRow(
                task: task,
                selected: task.id == selectedTaskId,
                onToggleSelected: () => _toggleSelected(task),
                onDoneChanged: (done) => unawaited(_setDone(task, done)),
                onDelete: () => unawaited(_delete(task)),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(child: Text(l10n.tasksError)),
      ),
    );
  }
}

class _TaskRow extends StatelessWidget {
  const _TaskRow({
    required this.task,
    required this.selected,
    required this.onToggleSelected,
    required this.onDoneChanged,
    required this.onDelete,
  });

  final Task task;
  final bool selected;
  final VoidCallback onToggleSelected;
  final ValueChanged<bool> onDoneChanged;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final done = task.isDone;
    final titleColor = selected
        ? colorScheme.primary
        : done
        ? colorScheme.onSurfaceVariant
        : null;

    return Material(
      color: selected
          ? colorScheme.primary.withValues(alpha: 0.12)
          : Colors.transparent,
      child: InkWell(
        onTap: onToggleSelected,
        child: Row(
          children: [
            if (selected)
              Padding(
                padding: const EdgeInsets.only(left: 16),
                child: Icon(
                  Icons.center_focus_strong,
                  size: 20,
                  color: colorScheme.primary,
                ),
              ),
            Checkbox(
              value: done,
              onChanged: (value) => onDoneChanged(value ?? false),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  task.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: titleColor,
                    fontWeight: selected ? FontWeight.w600 : null,
                    decoration: done ? TextDecoration.lineThrough : null,
                  ),
                ),
              ),
            ),
            IconButton(
              tooltip: context.l10n.taskDeleteTooltip,
              icon: const Icon(Icons.delete_outline),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}

class _AddTaskDialog extends StatefulWidget {
  const _AddTaskDialog();

  @override
  State<_AddTaskDialog> createState() => _AddTaskDialogState();
}

class _AddTaskDialogState extends State<_AddTaskDialog> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final trimmed = _controller.text.trim();
    if (trimmed.isEmpty) return;
    Navigator.of(context).pop(trimmed);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final canSubmit = _controller.text.trim().isNotEmpty;
    return AlertDialog(
      title: Text(l10n.taskAddTitle),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: 120,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(hintText: l10n.taskAddHint),
        onChanged: (_) => setState(() {}),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.taskAddCancel),
        ),
        FilledButton(
          onPressed: canSubmit ? _submit : null,
          child: Text(l10n.taskAddConfirm),
        ),
      ],
    );
  }
}
