import 'package:material_ui/material_ui.dart';

class Event {
  Event(this.title, this.date, this.start, this.end, this.color);
  String title;
  DateTime date;
  TimeOfDay start;
  TimeOfDay end;
  Color color;
}

class CalendarState {
  final events = <Event>[];
  DateTime selected = DateUtils.dateOnly(DateTime.now());
  List<Event> eventsForDay() {
    final todayEvents = <Event>[];
    for (final event in events) {
      if (DateUtils.isSameDay(event.date, selected)) {
        todayEvents.add(event);
      }
    }
    todayEvents.sort((a, b) => a.start.compareTo(b.start));
    return todayEvents;
  }

  void save(
    Event? event,
    String title,
    DateTime date,
    TimeOfDay start,
    TimeOfDay end,
    Color color,
  ) {
    if (event == null) {
      events.add(Event(title.trim(), date, start, end, color));
    } else {
      event.title = title.trim();
      event.date = date;
      event.start = start;
      event.end = end;
      event.color = color;
    }
    selected = date;
  }
}

String timeText(TimeOfDay time) {
  final hours = time.hour.toString().padLeft(2, '0');
  final minutes = time.minute.toString().padLeft(2, '0');
  return '$hours:$minutes';
}

TimeOfDay? readTime(String text) {
  text = text.trim();
  final parts = text.split(':');
  if (parts.length != 2) return null;
  final hour = int.tryParse(parts[0]);
  final minute = int.tryParse(parts[1]);
  if (hour == null || hour < 0 || hour > 23) return null;
  if (minute == null || minute < 0 || minute > 59) return null;
  final time = TimeOfDay(hour: hour, minute: minute);
  if (timeText(time) != text) return null;
  return time;
}
