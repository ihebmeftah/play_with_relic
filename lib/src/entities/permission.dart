/// What a user (not an admin: admins can do everything) is allowed to do
/// in their admin's workspace. Stored on `users.permissions` and checked
/// on every request, so a change applies at once.
///
/// Without [projectsViewAll] / [tasksViewAll] a user still sees their own
/// projects (those they lead or have a task in) and tasks (assigned to
/// them), and can only change those.
enum Permission {
  projectsViewAll('projects.viewAll'),
  projectsCreate('projects.create'),
  projectsUpdate('projects.update'),
  projectsDelete('projects.delete'),
  tasksViewAll('tasks.viewAll'),
  tasksCreate('tasks.create'),
  tasksUpdate('tasks.update'),
  tasksDelete('tasks.delete'),
  usersView('users.view'),
  usersCreate('users.create'),
  usersUpdate('users.update'),
  usersDelete('users.delete'),

  /// Direct messages: without it the user has no inbox and nobody can
  /// message them.
  inbox('inbox'),

  /// Schedule meetings, and change the ones they organise. Being invited
  /// needs nothing.
  meetingsCreate('meetings.create');

  const Permission(this.key);

  /// The wire and storage name (`projects.create`).
  final String key;

  /// What a new user gets when none are given.
  static const defaults = {inbox};

  static final _byKey = {for (final p in values) p.key: p};

  /// The permission named [key], or `null`.
  static Permission? tryParse(String key) => _byKey[key];

  /// Parses the stored comma-separated form; unknown names are dropped.
  static Set<Permission> decode(String stored) => {
    for (final key in stored.split(',')) ?_byKey[key.trim()],
  };

  /// The stored form: keys in declaration order, comma-separated.
  static String encode(Set<Permission> permissions) => [
    for (final p in values)
      if (permissions.contains(p)) p.key,
  ].join(',');

  /// Sorted keys, for JSON.
  static List<String> keysOf(Set<Permission> permissions) => [
    for (final p in values)
      if (permissions.contains(p)) p.key,
  ];
}
