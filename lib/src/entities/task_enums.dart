/// Board column of a task. Stored as its [name] in `tasks.status`.
enum TaskStatus {
  todo,
  inProgress,
  inReview,
  done;

  /// Unknown stored values fall back to [todo].
  static TaskStatus parse(String value) =>
      values.firstWhere((s) => s.name == value, orElse: () => TaskStatus.todo);
}

/// How urgent a task is. Stored as its [name] in `tasks.priority`.
enum TaskPriority {
  low,
  medium,
  high,
  urgent;

  /// Unknown stored values fall back to [medium].
  static TaskPriority parse(String value) => values.firstWhere(
    (p) => p.name == value,
    orElse: () => TaskPriority.medium,
  );
}
