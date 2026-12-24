import 'package:material_ui/material_ui.dart';

import '../logic/events.dart';
import 'event_dialog.dart';
import 'layout.dart';

class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});
  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  final data = CalendarState();

  Future<void> editEvent([Event? event]) async {
    await showEventDialog(context, data, event);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final selected = data.selected;
    final todayEvents = data.eventsForDay();
    return LabScreen(
      title: 'Календарь',
      children: [
        Panel(
          child: CalendarDatePicker(
            key: ValueKey(selected),
            initialDate: selected,
            firstDate: DateTime(2000),
            lastDate: DateTime(2100),
            onDateChanged: (date) => setState(() => data.selected = date),
          ),
        ),
        const SizedBox(height: 14),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              Text(
                MaterialLocalizations.of(context).formatFullDate(selected),
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
              FilledButton.icon(
                onPressed: () => editEvent(),
                icon: const Icon(Icons.add),
                label: const Text('Добавить событие'),
              ),
              if (todayEvents.isEmpty)
                const Text('Нет событий', style: TextStyle(color: muted)),
              for (final event in todayEvents)
                Row(
                  children: [
                    Container(
                      width: 5,
                      height: 44,
                      decoration: BoxDecoration(
                        color: event.color,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            event.title,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          Text(
                            '${timeText(event.start)} — ${timeText(event.end)}',
                            style: const TextStyle(color: muted),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Редактировать',
                      onPressed: () => editEvent(event),
                      icon: const Icon(Icons.edit_outlined),
                    ),
                    IconButton(
                      tooltip: 'Удалить',
                      onPressed: () =>
                          setState(() => data.events.remove(event)),
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }
}
