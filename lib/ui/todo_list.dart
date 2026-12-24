import 'package:material_ui/material_ui.dart';

import '../logic/tasks.dart';
import 'layout.dart';
import 'task_dialog.dart';

class TodoPage extends StatefulWidget {
  const TodoPage({super.key});
  @override
  State<TodoPage> createState() => _TodoPageState();
}

class _TodoPageState extends State<TodoPage> {
  final data = TodoState();

  Future<void> editTask([Task? task]) async {
    await showTaskDialog(context, data, task);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final visible = data.visibleTasks();
    return LabScreen(
      title: 'Список задач',
      children: [
        Panel(
          child: Column(
            spacing: 12,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                decoration: const InputDecoration(
                  hintText: 'Поиск задач',
                  prefixIcon: Icon(Icons.search),
                ),
                onChanged: (value) => setState(() => data.search = value),
              ),
              Wrap(
                spacing: 8,
                children: [
                  for (final name in ['Все', 'Активные', 'Выполненные'])
                    ChoiceChip(
                      label: Text(name),
                      selected: data.filter == name,
                      onSelected: (_) => setState(() => data.filter = name),
                    ),
                ],
              ),
              FilledButton.icon(
                onPressed: () => editTask(),
                icon: const Icon(Icons.add),
                label: const Text('Добавить задачу'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (visible.isEmpty) const Panel(child: Text('Нет задач')),
        for (final task in visible) ...[
          Panel(
            child: Row(
              children: [
                Checkbox(
                  value: task.done,
                  onChanged: (_) => setState(() => task.done = !task.done),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task.title,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          decoration: task.done
                              ? TextDecoration.lineThrough
                              : null,
                          color: task.done ? muted : ink,
                        ),
                      ),
                      Text(
                        dateText(task.deadline),
                        style: const TextStyle(color: muted),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Редактировать',
                  onPressed: () => editTask(task),
                  icon: const Icon(Icons.edit_outlined),
                ),
                IconButton(
                  tooltip: 'Удалить',
                  onPressed: () => setState(() => data.tasks.remove(task)),
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}
