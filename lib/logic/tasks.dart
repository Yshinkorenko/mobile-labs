class Task {
  Task(this.title, this.deadline);
  String title;
  DateTime deadline;
  bool done = false;
}

class TodoState {
  final tasks = <Task>[];
  String search = '';
  String filter = 'Все';

  List<Task> visibleTasks() {
    final visible = <Task>[];
    final query = search.toLowerCase();
    for (final task in tasks) {
      if (filter == 'Активные' && task.done) continue;
      if (filter == 'Выполненные' && !task.done) continue;
      if (task.title.toLowerCase().contains(query)) {
        visible.add(task);
      }
    }
    return visible;
  }

  void save(Task? task, String title, DateTime deadline) {
    title = title.trim();
    if (task == null) {
      tasks.add(Task(title, deadline));
    } else {
      task.title = title;
      task.deadline = deadline;
    }
  }
}

String dateText(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day.$month.${date.year}';
}
