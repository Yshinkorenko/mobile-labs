import 'package:material_ui/material_ui.dart';

import '../logic/tasks.dart';

Future<void> showTaskDialog(
  BuildContext context,
  TodoState data,
  Task? task,
) async {
  final form = GlobalKey<FormState>();
  String title = task?.title ?? '';
  DateTime deadline = task?.deadline ?? DateTime.now();
  final saved = await showDialog<bool>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, update) => AlertDialog(
        title: Text(task == null ? 'Новая задача' : 'Редактировать задачу'),
        content: Form(
          key: form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                initialValue: title,
                decoration: const InputDecoration(labelText: 'Название'),
                onChanged: (value) => title = value,
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Введите название'
                    : null,
              ),
              const SizedBox(height: 12),
              TextButton.icon(
                icon: const Icon(Icons.calendar_today),
                label: Text('Срок: ${dateText(deadline)}'),
                onPressed: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: deadline,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );
                  if (date != null) update(() => deadline = date);
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () {
              if (form.currentState!.validate()) Navigator.pop(context, true);
            },
            child: const Text('Сохранить'),
          ),
        ],
      ),
    ),
  );
  if (saved == true) {
    data.save(task, title, deadline);
  }
}
