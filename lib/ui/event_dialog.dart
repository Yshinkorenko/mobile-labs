import 'package:material_ui/material_ui.dart';

import '../logic/events.dart';
import 'layout.dart';

Future<void> showEventDialog(
  BuildContext context,
  CalendarState data,
  Event? event,
) async {
  const categories = {
    'Учёба': violet,
    'Личное': Color(0xFF268567),
    'Другое': Color(0xFFCE7A38),
  };

  final form = GlobalKey<FormState>();
  String title = event?.title ?? '';
  DateTime date = event?.date ?? data.selected;
  TimeOfDay start = event?.start ?? const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay end = event?.end ?? const TimeOfDay(hour: 10, minute: 0);
  Color color = event?.color ?? violet;
  String startText = timeText(start);
  String endText = timeText(end);
  final saved = await showDialog<bool>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, update) => AlertDialog(
        title: Text(event == null ? 'Новое событие' : 'Редактировать событие'),
        content: SingleChildScrollView(
          child: Form(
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
                TextButton.icon(
                  icon: const Icon(Icons.calendar_today),
                  label: Text(
                    MaterialLocalizations.of(context).formatCompactDate(date),
                  ),
                  onPressed: () async {
                    final day = await showDatePicker(
                      context: context,
                      initialDate: date,
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2100),
                    );
                    if (day != null) update(() => date = day);
                  },
                ),
                TextFormField(
                  initialValue: startText,
                  decoration: const InputDecoration(
                    labelText: 'Начало',
                    hintText: 'ЧЧ:ММ',
                  ),
                  textInputAction: TextInputAction.next,
                  onChanged: (value) => startText = value,
                  validator: (value) {
                    if (readTime(startText) == null) {
                      return 'Введите время от 00:00 до 23:59';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  initialValue: endText,
                  decoration: const InputDecoration(
                    labelText: 'Окончание',
                    hintText: 'ЧЧ:ММ',
                    errorMaxLines: 2,
                  ),
                  onChanged: (value) => endText = value,
                  validator: (value) {
                    final first = readTime(startText);
                    final last = readTime(endText);
                    if (last == null) return 'Введите время от 00:00 до 23:59';
                    if (first != null && last.compareTo(first) <= 0) {
                      return 'Окончание должно быть позже начала';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final category in categories.entries)
                      ChoiceChip(
                        label: Text(category.key),
                        selected: color == category.value,
                        avatar: CircleAvatar(backgroundColor: category.value),
                        onSelected: (_) => update(() => color = category.value),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () {
              if (!form.currentState!.validate()) return;
              start = readTime(startText)!;
              end = readTime(endText)!;
              Navigator.pop(context, true);
            },
            child: const Text('Сохранить'),
          ),
        ],
      ),
    ),
  );
  if (saved == true) {
    data.save(event, title, date, start, end, color);
  }
}
