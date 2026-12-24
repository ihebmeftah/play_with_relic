/// What a member (`users` account) may do; an admin may do everything.
/// The API sends and accepts them as [key] strings (`users[].permissions`,
/// `Account.permissions`). Unknown keys from a newer API are ignored.
enum Permission {
  projectsViewAll('projects.viewAll', 'See all projects'),
  projectsCreate('projects.create', 'Create'),
  projectsUpdate('projects.update', 'Edit'),
  projectsDelete('projects.delete', 'Delete'),
  tasksViewAll('tasks.viewAll', 'See all tasks'),
  tasksCreate('tasks.create', 'Create'),
  tasksUpdate('tasks.update', 'Edit and move'),
  tasksDelete('tasks.delete', 'Delete'),
  usersView('users.view', 'See the team'),
  usersCreate('users.create', 'Add'),
  usersUpdate('users.update', 'Edit and (de)activate'),
  usersDelete('users.delete', 'Delete'),
  inbox('inbox', 'Use the inbox'),
  meetingsCreate('meetings.create', 'Schedule meetings');

  const Permission(this.key, this.label);

  /// API value (`projects.viewAll`).
  final String key;

  /// Checkbox label, read under its [PermissionGroup] title.
  final String label;

  /// What a new member gets by default (same as the API).
  static const defaults = {inbox};

  static Permission? tryParse(String key) =>
      values.where((p) => p.key == key).firstOrNull;

  /// Known permissions among [keys] (unknown keys are dropped).
  static Set<Permission> parseAll(Iterable<String> keys) => {
    for (final k in keys) ?tryParse(k),
  };

  /// API keys of [permissions], in declaration order (stable bodies).
  static List<String> keysOf(Iterable<Permission> permissions) => [
    for (final p in values)
      if (permissions.contains(p)) p.key,
  ];
}

/// How the member form groups the checkboxes.
enum PermissionGroup {
  projects('Projects', [
    Permission.projectsViewAll,
    Permission.projectsCreate,
    Permission.projectsUpdate,
    Permission.projectsDelete,
  ]),
  tasks('Tasks', [
    Permission.tasksViewAll,
    Permission.tasksCreate,
    Permission.tasksUpdate,
    Permission.tasksDelete,
  ]),
  users('Team', [
    Permission.usersView,
    Permission.usersCreate,
    Permission.usersUpdate,
    Permission.usersDelete,
  ]),
  inbox('Inbox', [Permission.inbox]),
  calendar('Calendar', [Permission.meetingsCreate]);

  const PermissionGroup(this.title, this.permissions);

  final String title;
  final List<Permission> permissions;
}

/// Any of these lets a member read the team (`GET /users`, departments):
/// the people pickers of the project and task forms need it.
const peoplePickerPermissions = {
  Permission.usersView,
  Permission.usersCreate,
  Permission.usersUpdate,
  Permission.usersDelete,
  Permission.projectsCreate,
  Permission.projectsUpdate,
  Permission.tasksCreate,
  Permission.tasksUpdate,
};

/// The `users.*` permissions (the Team page).
const teamPermissions = {
  Permission.usersView,
  Permission.usersCreate,
  Permission.usersUpdate,
  Permission.usersDelete,
};
