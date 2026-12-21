/// Lifecycle of a project. Stored as its [name] in `projects.status`.
enum ProjectStatus {
  planning,
  active,
  onHold,
  completed,
  cancelled;

  /// Unknown stored values fall back to [planning].
  static ProjectStatus parse(String value) => values.firstWhere(
    (s) => s.name == value,
    orElse: () => ProjectStatus.planning,
  );
}

/// How urgent a project is. Stored as its [name] in `projects.priority`.
enum ProjectPriority {
  low,
  medium,
  high,
  urgent;

  /// Unknown stored values fall back to [medium].
  static ProjectPriority parse(String value) => values.firstWhere(
    (p) => p.name == value,
    orElse: () => ProjectPriority.medium,
  );
}
