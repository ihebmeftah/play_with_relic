import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:taskflow/core/media/media.dart';
import 'package:taskflow/core/network/api_exception.dart';
import 'package:taskflow/core/network/api_response.dart';
import 'package:taskflow/core/network/paged_response.dart';
import 'package:taskflow/core/network/token_refresher.dart';
import 'package:taskflow/core/storage/token_storage.dart';
import 'package:taskflow/features/attachments/data/attachment_picker.dart';
import 'package:taskflow/features/attachments/data/attachments_api.dart';
import 'package:taskflow/features/attachments/data/attachments_repository.dart';
import 'package:taskflow/features/attachments/models/attachment.dart';
import 'package:taskflow/features/auth/data/auth_api.dart';
import 'package:taskflow/features/auth/data/auth_repository.dart';
import 'package:taskflow/features/auth/models/auth_requests.dart';
import 'package:taskflow/features/auth/models/auth_token.dart';
import 'package:taskflow/features/auth/models/user.dart';
import 'package:taskflow/features/calendar/data/calendar_api.dart';
import 'package:taskflow/features/calendar/data/calendar_repository.dart';
import 'package:taskflow/features/calendar/models/calendar.dart';
import 'package:taskflow/features/calendar/models/meeting_request.dart';
import 'package:taskflow/features/health/data/health_api.dart';
import 'package:taskflow/features/health/data/health_repository.dart';
import 'package:taskflow/features/health/models/health_status.dart';
import 'package:taskflow/features/home/data/dashboard_api.dart';
import 'package:taskflow/features/home/data/dashboard_repository.dart';
import 'package:taskflow/features/home/models/dashboard.dart';
import 'package:taskflow/features/inbox/data/inbox_api.dart';
import 'package:taskflow/features/inbox/data/inbox_repository.dart';
import 'package:taskflow/features/inbox/data/inbox_socket.dart';
import 'package:taskflow/features/inbox/models/inbox.dart';
import 'package:taskflow/features/projects/data/projects_api.dart';
import 'package:taskflow/features/projects/data/projects_repository.dart';
import 'package:taskflow/features/projects/models/project.dart';
import 'package:taskflow/features/projects/models/project_requests.dart';
import 'package:taskflow/features/reports/data/reports_api.dart';
import 'package:taskflow/features/reports/data/reports_repository.dart';
import 'package:taskflow/features/reports/models/report.dart';
import 'package:taskflow/features/search/data/search_api.dart';
import 'package:taskflow/features/search/data/search_repository.dart';
import 'package:taskflow/features/search/models/search_results.dart';
import 'package:taskflow/features/settings/data/image_file_picker.dart';
import 'package:taskflow/features/settings/data/settings_api.dart';
import 'package:taskflow/features/settings/data/settings_repository.dart';
import 'package:taskflow/features/settings/models/session.dart';
import 'package:taskflow/features/settings/models/settings_requests.dart';
import 'package:taskflow/features/tasks/data/tasks_api.dart';
import 'package:taskflow/features/tasks/data/tasks_repository.dart';
import 'package:taskflow/features/tasks/models/task.dart';
import 'package:taskflow/features/tasks/models/task_requests.dart';
import 'package:taskflow/features/team/data/team_api.dart';
import 'package:taskflow/features/team/data/team_repository.dart';
import 'package:taskflow/features/team/models/department.dart';
import 'package:taskflow/features/team/models/team_member.dart';
import 'package:taskflow/features/team/models/team_requests.dart';

final testUser = User(
  id: 1,
  name: 'Ada Lovelace',
  email: 'ada@example.com',
  role: UserRole.admin,
  createdAt: DateTime.utc(2026, 1, 15),
);

/// A member (`users` account 2 of admin 1) with [permissions] (keys).
User memberUser({
  List<String> permissions = const ['inbox'],
  String? avatarUrl,
}) => User(
  id: 2,
  name: 'Bob Member',
  email: 'bob@example.com',
  role: UserRole.user,
  adminId: 1,
  createdAt: DateTime.utc(2026),
  permissions: permissions,
  avatarUrl: avatarUrl,
);

/// [TokenStorage] over the plugin's in-memory mock.
TokenStorage memoryTokenStorage([Map<String, String> initial = const {}]) {
  FlutterSecureStorage.setMockInitialValues(Map.of(initial));
  return TokenStorage(const FlutterSecureStorage());
}

/// Scriptable [AuthApi]: set the `on*` handlers per test.
class FakeAuthApi implements AuthApi {
  Future<ApiResponse<AuthToken>> Function(LoginRequest body)? onLogin;
  Future<ApiResponse<AuthToken>> Function(RegisterRequest body)? onRegister;
  Future<ApiResponse<User>> Function()? onMe;

  int meCalls = 0;
  final logoutCalls = <String>[];

  @override
  Future<ApiResponse<AuthToken>> login(LoginRequest body) => onLogin!(body);

  @override
  Future<ApiResponse<AuthToken>> register(RegisterRequest body) =>
      onRegister!(body);

  @override
  Future<void> logout(RefreshRequest body) async =>
      logoutCalls.add(body.refreshToken);

  @override
  Future<ApiResponse<User>> me() {
    meCalls++;
    return onMe!();
  }
}

/// Scriptable [TokenRefresher]: [onRefresh] returns the AuthToken JSON
/// (`data`) or throws a [DioException]. No HTTP, no storage writes.
class FakeTokenRefresher extends TokenRefresher {
  FakeTokenRefresher([TokenStorage? tokens])
    : super(Dio(), tokens ?? memoryTokenStorage());

  Future<Map<String, dynamic>> Function()? onRefresh;
  int calls = 0;

  @override
  Future<Map<String, dynamic>> refresh() {
    calls++;
    return onRefresh!();
  }
}

/// `data` of a successful login/refresh, as JSON.
Map<String, dynamic> authTokenJson({
  String accessToken = 'new-access',
  String refreshToken = 'new-refresh',
}) => {
  'accessToken': accessToken,
  'tokenType': 'Bearer',
  'expiresIn': 900,
  'refreshToken': refreshToken,
  'refreshExpiresIn': 2592000,
  'user': testUser.toJson(),
};

/// [AuthRepository] with canned results, for controller/widget tests.
class FakeAuthRepository extends AuthRepository {
  FakeAuthRepository({this.restored, this.restoreError})
    : super(FakeAuthApi(), memoryTokenStorage(), FakeTokenRefresher());

  User? restored;
  Object? restoreError;

  /// What `login` does; defaults to success with [testUser].
  Future<User> Function(LoginRequest)? onLogin;
  Future<User> Function(RegisterRequest)? onRegister;

  final loginCalls = <LoginRequest>[];
  final registerCalls = <RegisterRequest>[];
  bool loggedOut = false;

  @override
  Future<User?> restoreSession() async {
    if (restoreError != null) throw restoreError!;
    return restored;
  }

  @override
  Future<User> login(LoginRequest request) async {
    loginCalls.add(request);
    return onLogin?.call(request) ?? testUser;
  }

  @override
  Future<User> register(RegisterRequest request) async {
    registerCalls.add(request);
    return onRegister?.call(request) ?? testUser;
  }

  @override
  Future<User> me() async => restored ?? testUser;

  @override
  Future<void> logout() async => loggedOut = true;
}

class FakeHealthRepository extends HealthRepository {
  FakeHealthRepository([
    this.status = const HealthStatus(
      status: 'ok',
      database: 'up',
      uptimeSeconds: 42,
    ),
  ]) : super(_UnusedHealthApi());

  HealthStatus status;

  @override
  Future<HealthStatus> check() async => status;
}

class _UnusedHealthApi implements HealthApi {
  @override
  Future<HealthStatus> check() => throw UnimplementedError();
}

const invalidCredentials = ApiException(
  kind: ApiErrorKind.unauthorized,
  statusCode: 401,
  message: 'Invalid email or password',
);

// ------------------------------------------------------------------ team

TeamMember member(
  int id, {
  String? name,
  int? departmentId,
  bool isActive = true,
  bool online = false,
  DateTime? lastSeenAt,
  String? avatarUrl,
  List<String> permissions = const ['inbox'],
}) => TeamMember(
  id: id,
  name: name ?? 'User $id',
  email: 'user$id@example.com',
  adminId: 1,
  departmentId: departmentId,
  createdAt: DateTime.utc(2026, 1, 15),
  isActive: isActive,
  online: online,
  lastSeenAt: lastSeenAt,
  avatarUrl: avatarUrl,
  permissions: permissions,
);

Department department(int id, String name, {int userCount = 0}) => Department(
  id: id,
  name: name,
  userCount: userCount,
  createdAt: DateTime.utc(2026, 1, 15),
);

/// In-memory [TeamRepository] for widget tests: real paging over [members],
/// scriptable failures via [failNext].
class FakeTeamRepository extends TeamRepository {
  FakeTeamRepository({List<TeamMember>? members, List<Department>? departments})
    : members_ = [...?members],
      departments_ = [...?departments],
      super(_UnusedTeamApi());

  final List<TeamMember> members_;
  final List<Department> departments_;

  /// Thrown by the next call (then cleared).
  Object? failNext;

  /// Thrown by every `members()` call while set.
  Object? membersError;
  final createdMembers = <CreateMemberRequest>[];
  final updatedMembers = <(int, UpdateMemberRequest)>[];
  final createdDepartments = <DepartmentRequest>[];
  final deletedMembers = <int>[];

  T _check<T>(T Function() body) {
    final error = failNext;
    if (error != null) {
      failNext = null;
      throw error;
    }
    return body();
  }

  @override
  Future<PagedResponse<TeamMember>> members({
    int page = 1,
    int? departmentId,
  }) async => _check(() {
    if (membersError case final error?) throw error;
    final matching = members_
        .where((m) => departmentId == null || m.departmentId == departmentId)
        .toList();
    const size = TeamRepository.pageSize;
    final total = matching.length;
    return PagedResponse(
      data: matching.skip((page - 1) * size).take(size).toList(),
      meta: PageMeta(
        page: page,
        pageSize: size,
        total: total,
        totalPages: total == 0 ? 1 : (total + size - 1) ~/ size,
      ),
    );
  });

  @override
  Future<TeamMember> createMember(CreateMemberRequest request) async =>
      _check(() {
        createdMembers.add(request);
        final m = TeamMember(
          id: members_.length + 100,
          name: request.name,
          email: request.email,
          adminId: 1,
          departmentId: request.departmentId,
          createdAt: DateTime.utc(2026),
          permissions: request.permissions ?? const ['inbox'],
        );
        members_.add(m);
        return m;
      });

  @override
  Future<TeamMember> updateMember(int id, UpdateMemberRequest request) async =>
      _check(() {
        updatedMembers.add((id, request));
        final i = members_.indexWhere((m) => m.id == id);
        final m = members_[i];
        return members_[i] = member(
          m.id,
          name: request.name,
          departmentId: request.departmentId,
          isActive: m.isActive,
          avatarUrl: m.avatarUrl,
          permissions: request.permissions ?? m.permissions,
        );
      });

  /// `(id, active)` per activate/deactivate call.
  final statusChanges = <(int, bool)>[];

  @override
  Future<TeamMember> setMemberActive(int id, {required bool active}) async =>
      _check(() {
        statusChanges.add((id, active));
        final i = members_.indexWhere((m) => m.id == id);
        final m = members_[i];
        return members_[i] = member(
          m.id,
          name: m.name,
          departmentId: m.departmentId,
          isActive: active,
          lastSeenAt: m.lastSeenAt,
        );
      });

  @override
  Future<void> deleteMember(int id) async => _check(() {
    deletedMembers.add(id);
    members_.removeWhere((m) => m.id == id);
  });

  @override
  Future<List<TeamMember>> allMembers() async => _check(() => [...members_]);

  @override
  Future<List<Department>> departments() async =>
      _check(() => [...departments_]);

  @override
  Future<Department> createDepartment(DepartmentRequest request) async =>
      _check(() {
        createdDepartments.add(request);
        final d = department(departments_.length + 100, request.name);
        departments_.add(d);
        return d;
      });
}

class _UnusedTeamApi implements TeamApi {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

/// Scriptable [TeamApi] for repository unit tests.
class FakeTeamApi implements TeamApi {
  Future<PagedResponse<TeamMember>> Function(int page, int pageSize, int? d)?
  onList;
  Future<ApiResponse<TeamMember>> Function(CreateMemberRequest body)? onCreate;
  Future<ApiResponse<TeamMember>> Function(int id, MemberStatusRequest body)?
  onStatus;

  @override
  Future<ApiResponse<TeamMember>> setMemberStatus(
    int id,
    MemberStatusRequest body,
  ) => onStatus!(id, body);

  @override
  Future<PagedResponse<TeamMember>> listMembers({
    int page = 1,
    int pageSize = 20,
    int? departmentId,
  }) => onList!(page, pageSize, departmentId);

  @override
  Future<ApiResponse<TeamMember>> createMember(CreateMemberRequest body) =>
      onCreate!(body);

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

// -------------------------------------------------------------- projects

Project project(
  int id, {
  String? name,
  ProjectStatus status = ProjectStatus.planning,
  ProjectPriority priority = ProjectPriority.medium,
  DateTime? startDate,
  DateTime? dueDate,
  ProjectDepartment? department,
  ProjectLead? lead,
  List<Attachment> attachments = const [],
}) => Project(
  id: id,
  name: name ?? 'Project $id',
  status: status,
  priority: priority,
  startDate: startDate,
  dueDate: dueDate,
  department: department,
  lead: lead,
  attachments: attachments,
  createdAt: DateTime.utc(2026, 1, 15),
);

/// In-memory [ProjectsRepository] for widget tests: real filtering and
/// paging over [projects_] (newest = highest id first).
class FakeProjectsRepository extends ProjectsRepository {
  FakeProjectsRepository({List<Project>? projects})
    : projects_ = [...?projects],
      super(_UnusedProjectsApi());

  final List<Project> projects_;

  /// Thrown by the next call (then cleared).
  Object? failNext;

  /// Thrown by every `list()` call while set.
  Object? listError;
  final created = <ProjectRequest>[];
  final updated = <(int, ProjectRequest)>[];
  final deleted = <int>[];
  final filters = <ProjectFilter>[];

  T _check<T>(T Function() body) {
    final error = failNext;
    if (error != null) {
      failNext = null;
      throw error;
    }
    return body();
  }

  @override
  Future<PagedResponse<Project>> list({
    int page = 1,
    ProjectFilter filter = const ProjectFilter(),
  }) async => _check(() {
    if (listError case final error?) throw error;
    filters.add(filter);
    final search = filter.search?.toLowerCase();
    final matching =
        projects_
            .where(
              (p) =>
                  (filter.status == null || p.status == filter.status) &&
                  (filter.priority == null || p.priority == filter.priority) &&
                  (search == null || p.name.toLowerCase().contains(search)),
            )
            .toList()
          ..sort((a, b) => b.id.compareTo(a.id));
    const size = ProjectsRepository.pageSize;
    final total = matching.length;
    return PagedResponse(
      data: matching.skip((page - 1) * size).take(size).toList(),
      meta: PageMeta(
        page: page,
        pageSize: size,
        total: total,
        totalPages: total == 0 ? 1 : (total + size - 1) ~/ size,
      ),
    );
  });

  @override
  Future<Project> get(int id) async => _check(() {
    final p = projects_.where((p) => p.id == id).firstOrNull;
    if (p == null) {
      throw const ApiException(
        kind: ApiErrorKind.notFound,
        message: 'Project not found',
        statusCode: 404,
      );
    }
    return p;
  });

  @override
  Future<List<Project>> allProjects() async =>
      _check(() => [...projects_]..sort((a, b) => b.id.compareTo(a.id)));

  Project _fromRequest(int id, ProjectRequest r) => Project(
    id: id,
    name: r.name,
    description: r.description,
    status: r.status,
    priority: r.priority,
    startDate: r.startDate,
    dueDate: r.dueDate,
    createdAt: DateTime.utc(2026),
  );

  @override
  Future<Project> create(ProjectRequest request) async => _check(() {
    created.add(request);
    final p = _fromRequest(projects_.length + 100, request);
    projects_.add(p);
    return p;
  });

  @override
  Future<Project> update(int id, ProjectRequest request) async => _check(() {
    updated.add((id, request));
    final p = _fromRequest(id, request);
    projects_[projects_.indexWhere((x) => x.id == id)] = p;
    return p;
  });

  @override
  Future<void> delete(int id) async => _check(() {
    deleted.add(id);
    projects_.removeWhere((p) => p.id == id);
  });
}

class _UnusedProjectsApi implements ProjectsApi {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

/// Scriptable [ProjectsApi] for repository unit tests.
class FakeProjectsApi implements ProjectsApi {
  Future<PagedResponse<Project>> Function(Map<String, Object?> query)? onList;
  Future<ApiResponse<Project>> Function(ProjectRequest body)? onCreate;
  Future<void> Function(int id)? onDelete;

  @override
  Future<PagedResponse<Project>> list({
    int page = 1,
    int pageSize = 20,
    String? status,
    String? priority,
    String? search,
  }) => onList!({
    'page': page,
    'pageSize': pageSize,
    'status': status,
    'priority': priority,
    'search': search,
  });

  @override
  Future<ApiResponse<Project>> create(ProjectRequest body) => onCreate!(body);

  @override
  Future<void> delete(int id) => onDelete!(id);

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

// ----------------------------------------------------------------- tasks

Task task(
  int id, {
  String? title,
  TaskStatus status = TaskStatus.todo,
  TaskPriority priority = TaskPriority.medium,
  DateTime? dueDate,
  TaskProject? project,
  TaskAssignee? assignee,
  List<Attachment> attachments = const [],
}) => Task(
  id: id,
  title: title ?? 'Task $id',
  status: status,
  priority: priority,
  dueDate: dueDate,
  project: project,
  assignee: assignee,
  attachments: attachments,
  createdAt: DateTime.utc(2026, 1, 15),
);

/// In-memory [TasksRepository] for widget tests: real filtering over
/// [tasks_] (highest id first, like the API's tie-break).
class FakeTasksRepository extends TasksRepository {
  FakeTasksRepository({List<Task>? tasks})
    : tasks_ = [...?tasks],
      super(_UnusedTasksApi());

  final List<Task> tasks_;

  /// Thrown by the next call (then cleared).
  Object? failNext;

  /// Thrown by every `list()` call while set.
  Object? listError;
  final created = <TaskRequest>[];
  final updated = <(int, TaskRequest)>[];
  final moved = <(int, TaskStatus)>[];
  final deleted = <int>[];
  final filters = <TaskFilter>[];

  T _check<T>(T Function() body) {
    final error = failNext;
    if (error != null) {
      failNext = null;
      throw error;
    }
    return body();
  }

  @override
  Future<List<Task>> list({TaskFilter filter = const TaskFilter()}) async =>
      _check(() {
        if (listError case final error?) throw error;
        filters.add(filter);
        final search = filter.search?.toLowerCase();
        return tasks_
            .where(
              (t) =>
                  (filter.projectId != null
                      ? t.project?.id == filter.projectId
                      : !filter.withoutProject || t.project == null) &&
                  (search == null || t.title.toLowerCase().contains(search)),
            )
            .toList()
          ..sort((a, b) => b.id.compareTo(a.id));
      });

  Task _fromRequest(int id, TaskRequest r) => Task(
    id: id,
    title: r.title,
    description: r.description,
    status: r.status,
    priority: r.priority,
    dueDate: r.dueDate,
    project: r.projectId == null
        ? null
        : TaskProject(id: r.projectId!, name: 'Project ${r.projectId}'),
    createdAt: DateTime.utc(2026),
  );

  @override
  Future<Task> create(TaskRequest request) async => _check(() {
    created.add(request);
    final t = _fromRequest(tasks_.length + 100, request);
    tasks_.add(t);
    return t;
  });

  @override
  Future<Task> update(int id, TaskRequest request) async => _check(() {
    updated.add((id, request));
    final t = _fromRequest(id, request);
    tasks_[tasks_.indexWhere((x) => x.id == id)] = t;
    return t;
  });

  @override
  Future<Task> move(int id, TaskStatus status) async => _check(() {
    moved.add((id, status));
    final i = tasks_.indexWhere((x) => x.id == id);
    return tasks_[i] = tasks_[i].withStatus(status);
  });

  @override
  Future<void> delete(int id) async => _check(() {
    deleted.add(id);
    tasks_.removeWhere((t) => t.id == id);
  });
}

class _UnusedTasksApi implements TasksApi {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

/// Scriptable [TasksApi] for repository unit tests.
class FakeTasksApi implements TasksApi {
  Future<ApiResponse<List<Task>>> Function(Map<String, Object?> query)? onList;
  Future<ApiResponse<Task>> Function(TaskRequest body)? onCreate;
  Future<ApiResponse<Task>> Function(int id, Map<String, dynamic> body)?
  onPatch;
  Future<void> Function(int id)? onDelete;

  @override
  Future<ApiResponse<List<Task>>> list({
    int? projectId,
    bool? withoutProject,
    String? search,
  }) => onList!({
    'projectId': projectId,
    'withoutProject': withoutProject,
    'search': search,
  });

  @override
  Future<ApiResponse<Task>> create(TaskRequest body) => onCreate!(body);

  @override
  Future<ApiResponse<Task>> update(int id, TaskRequest body) =>
      onPatch!(id, body.toJson());

  @override
  Future<ApiResponse<Task>> move(int id, TaskMoveRequest body) =>
      onPatch!(id, body.toJson());

  @override
  Future<void> delete(int id) => onDelete!(id);
}

// ----------------------------------------------------------------- inbox

/// The signed-in [testUser] (admin 1) as an inbox account.
final testMe = AccountRef(role: UserRole.admin, id: testUser.id);

Contact contact(
  int id, {
  String? name,
  UserRole role = UserRole.user,
  bool online = false,
  DateTime? lastSeenAt,
  bool isActive = true,
  bool canMessage = true,
  String? avatarUrl,
}) => Contact(
  role: role,
  id: id,
  name: name ?? 'User $id',
  email: 'user$id@example.com',
  online: online,
  lastSeenAt: lastSeenAt,
  isActive: isActive,
  canMessage: canMessage,
  avatarUrl: avatarUrl,
);

/// In-memory [InboxRepository] for widget tests. [contacts] are the
/// workspace; messages are kept per contact in [threads].
class FakeInboxRepository extends InboxRepository {
  FakeInboxRepository({
    List<Contact>? contacts,
    Map<AccountRef, List<Message>>? threads,
  }) : contacts = [...?contacts],
       threads = {...?threads},
       super(_UnusedInboxApi());

  final List<Contact> contacts;
  final Map<AccountRef, List<Message>> threads;
  var _nextId = 1000;

  /// Thrown by the next call (then cleared).
  Object? failNext;
  final sent = <(AccountRef, String)>[];
  final sentFiles = <List<int>>[];
  final deleted = <int>[];
  final marked = <AccountRef>[];

  T _check<T>(T Function() body) {
    final error = failNext;
    if (error != null) {
      failNext = null;
      throw error;
    }
    return body();
  }

  /// A message [from] → [to] (test data helper).
  Message message(
    int id,
    AccountRef from,
    AccountRef to,
    String body, {
    bool seen = false,
  }) => Message(
    id: id,
    sender: from,
    recipient: to,
    body: body,
    createdAt: DateTime.now(),
    readAt: seen ? DateTime.now() : null,
  );

  @override
  Future<List<Conversation>> conversations() async => _check(() {
    final rows = [
      for (final c in contacts)
        Conversation(
          contact: c,
          lastMessage: threads[c.ref]?.lastOrNull,
          unreadCount: (threads[c.ref] ?? const [])
              .where((m) => m.sender == c.ref && !m.seen)
              .length,
        ),
    ];
    rows.sort(
      (a, b) => (b.lastMessage?.id ?? 0).compareTo(a.lastMessage?.id ?? 0),
    );
    return rows;
  });

  @override
  Future<int> unreadCount() async => _check(
    () => threads.entries.fold<int>(
      0,
      (n, e) => n + e.value.where((m) => m.sender == e.key && !m.seen).length,
    ),
  );

  @override
  Future<MessagePage> messages(AccountRef contact, {int? beforeId}) async =>
      _check(() {
        final all = threads[contact] ?? const <Message>[];
        final older = [
          for (final m in all)
            if (beforeId == null || m.id < beforeId) m,
        ];
        const size = InboxRepository.pageSize;
        return MessagePage(
          messages: older.length > size
              ? older.sublist(older.length - size)
              : older,
          hasMore: older.length > size,
        );
      });

  @override
  Future<Message> deleteMessage(int id) async => _check(() {
    deleted.add(id);
    for (final list in threads.values) {
      final i = list.indexWhere((m) => m.id == id);
      if (i >= 0) return list[i] = deletedMarker(list[i]);
    }
    throw StateError('no message $id');
  });

  /// What the API returns once [m] is deleted.
  static Message deletedMarker(Message m) => Message(
    id: m.id,
    sender: m.sender,
    recipient: m.recipient,
    body: '',
    createdAt: m.createdAt,
    readAt: m.readAt,
    deletedAt: DateTime.now(),
  );

  @override
  Future<Message> send(
    AccountRef contact,
    String body, {
    List<int> attachmentIds = const [],
  }) async => _check(() {
    sent.add((contact, body));
    sentFiles.add(attachmentIds);
    final m = Message(
      id: _nextId++,
      sender: testMe,
      recipient: contact,
      body: body.trim(),
      createdAt: DateTime.now(),
      attachments: [for (final id in attachmentIds) attachment(id)],
    );
    (threads[contact] ??= []).add(m);
    return m;
  });

  @override
  Future<void> markRead(AccountRef contact) async => _check(() {
    marked.add(contact);
    final list = threads[contact];
    if (list == null) return;
    for (final (i, m) in list.indexed) {
      if (m.sender == contact && !m.seen) list[i] = m.seenAt(DateTime.now());
    }
  });
}

class _UnusedInboxApi implements InboxApi {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

/// Scriptable [InboxSocket]: tests [emit] events and set the [status].
class FakeInboxSocket implements InboxSocket {
  final _events = StreamController<InboxEvent>.broadcast();
  final _status = StreamController<InboxSocketStatus>.broadcast();
  var _current = InboxSocketStatus.offline;
  int starts = 0;
  int stops = 0;

  void emit(InboxEvent event) => _events.add(event);

  void setStatus(InboxSocketStatus s) {
    _current = s;
    _status.add(s);
  }

  @override
  Stream<InboxEvent> get events => _events.stream;

  @override
  Stream<InboxSocketStatus> get statusChanges => _status.stream;

  @override
  InboxSocketStatus get status => _current;

  @override
  void start() {
    starts++;
    setStatus(InboxSocketStatus.live);
  }

  @override
  Future<void> stop() async {
    stops++;
    setStatus(InboxSocketStatus.offline);
  }

  @override
  Future<void> dispose() async {}
}

/// Scriptable [InboxApi] for repository unit tests.
class FakeInboxApi implements InboxApi {
  final calls = <String>[];
  Future<MessagePage> Function(Map<String, Object?> args)? onMessages;
  Future<ApiResponse<Message>> Function(String body)? onSend;

  @override
  Future<ApiResponse<List<Conversation>>> conversations() async {
    calls.add('conversations');
    return const ApiResponse(data: []);
  }

  @override
  Future<ApiResponse<UnreadCount>> unreadCount() async {
    calls.add('unreadCount');
    return const ApiResponse(data: UnreadCount(count: 4));
  }

  @override
  Future<MessagePage> messages(
    String role,
    int id, {
    int? beforeId,
    int? limit,
  }) => onMessages!({
    'role': role,
    'id': id,
    'beforeId': beforeId,
    'limit': limit,
  });

  @override
  Future<ApiResponse<Message>> send(
    String role,
    int id,
    SendMessageRequest body,
  ) {
    calls.add('send $role:$id');
    return onSend!(body.body);
  }

  @override
  Future<void> markRead(String role, int id) async =>
      calls.add('read $role:$id');

  @override
  Future<ApiResponse<Message>> deleteMessage(int id) =>
      throw UnimplementedError();
}

// ------------------------------------------------------------- settings

/// A session row (test data helper).
Session session(
  int id, {
  String label = 'Chrome on macOS',
  DeviceType type = DeviceType.desktop,
  bool current = false,
  bool online = false,
  String? location = 'Paris, France',
  String? ipAddress = '203.0.113.7',
}) => Session(
  id: id,
  current: current,
  online: online,
  device: SessionDevice(label: label, type: type),
  ipAddress: ipAddress,
  location: location,
  createdAt: DateTime.utc(2026, 12, 1),
  lastActiveAt: DateTime.now().subtract(const Duration(hours: 2)),
);

/// In-memory [SettingsRepository] for widget tests: profile changes apply
/// to [user]; [sessions_] is the server's session list.
class FakeSettingsRepository extends SettingsRepository {
  FakeSettingsRepository({User? user, List<Session>? sessions})
    : user = user ?? testUser,
      sessions_ = [...?sessions],
      super(_UnusedSettingsApi());

  User user;
  final List<Session> sessions_;

  /// Thrown by the next call (then cleared).
  Object? failNext;

  /// Thrown by every `sessions()` call while set.
  Object? sessionsError;
  int sessionsCalls = 0;
  final profileUpdates = <ProfileRequest>[];
  final passwordChanges = <ChangePasswordRequest>[];
  final uploads = <PickedImage>[];
  final revoked = <int>[];

  T _check<T>(T Function() body) {
    final error = failNext;
    if (error != null) {
      failNext = null;
      throw error;
    }
    return body();
  }

  User _copy({
    String? name,
    String? email,
    String? avatarUrl,
    bool clear = false,
  }) => User(
    id: user.id,
    name: name ?? user.name,
    email: email ?? user.email,
    role: user.role,
    adminId: user.adminId,
    createdAt: user.createdAt,
    updatedAt: DateTime.now(),
    avatarUrl: clear ? null : avatarUrl ?? user.avatarUrl,
  );

  @override
  Future<User> updateProfile(ProfileRequest request) async => _check(() {
    profileUpdates.add(request);
    return user = _copy(name: request.name, email: request.email);
  });

  @override
  Future<void> changePassword(ChangePasswordRequest request) async =>
      _check(() {
        passwordChanges.add(request);
        sessions_.removeWhere((s) => !s.current);
      });

  @override
  Future<User> uploadAvatar(PickedImage image) async {
    // Keep the real client-side checks.
    if (image.problem != null) return super.uploadAvatar(image);
    return _check(() {
      uploads.add(image);
      return user = _copy(avatarUrl: '/api/v1/avatars/admin-1-abc.png');
    });
  }

  @override
  Future<User> removeAvatar() async => _check(() => user = _copy(clear: true));

  @override
  Future<List<Session>> sessions() async {
    sessionsCalls++;
    if (sessionsError case final error?) throw error;
    return _check(() => [...sessions_]);
  }

  @override
  Future<void> revokeSession(int id) async => _check(() {
    revoked.add(id);
    sessions_.removeWhere((s) => s.id == id);
  });

  @override
  Future<int> revokeOtherSessions() async => _check(() {
    final others = sessions_.where((s) => !s.current).toList();
    revoked.addAll(others.map((s) => s.id));
    sessions_.removeWhere((s) => !s.current);
    return others.length;
  });
}

class _UnusedSettingsApi implements SettingsApi {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

/// Scriptable [SettingsApi]: set the `on*` handlers per test.
class FakeSettingsApi implements SettingsApi {
  Future<ApiResponse<User>> Function(ProfileRequest body)? onUpdateProfile;
  Future<void> Function(ChangePasswordRequest body)? onChangePassword;
  Future<ApiResponse<User>> Function(MultipartFile file)? onUploadAvatar;
  Future<ApiResponse<List<Session>>> Function()? onSessions;
  Future<void> Function(int id)? onRevokeSession;
  Future<ApiResponse<RevokedSessions>> Function()? onRevokeOthers;

  @override
  Future<ApiResponse<User>> updateProfile(ProfileRequest body) =>
      onUpdateProfile!(body);

  @override
  Future<void> changePassword(ChangePasswordRequest body) =>
      onChangePassword!(body);

  @override
  Future<ApiResponse<User>> uploadAvatar(MultipartFile file) =>
      onUploadAvatar!(file);

  @override
  Future<ApiResponse<User>> removeAvatar() => throw UnimplementedError();

  @override
  Future<ApiResponse<List<Session>>> sessions() => onSessions!();

  @override
  Future<void> revokeSession(int id) => onRevokeSession!(id);

  @override
  Future<ApiResponse<RevokedSessions>> revokeOtherSessions() =>
      onRevokeOthers!();
}

/// [ImageFilePicker] that returns [next] (null = the user cancelled).
class FakeImagePicker implements ImageFilePicker {
  FakeImagePicker([this.next]);

  PickedImage? next;
  int calls = 0;

  @override
  Future<PickedImage?> pick() async {
    calls++;
    return next;
  }
}

// ------------------------------------------------------------- dashboard

/// A dashboard with [focus] / [projects]; counters default to zero.
Dashboard dashboard({
  List<Task> focus = const [],
  List<DashboardProject> projects = const [],
  Map<String, int> byStatus = const {},
  int overdue = 0,
  int dueToday = 0,
  int completedThisWeek = 0,
  bool allTasks = true,
  DashboardTeam? team,
}) => Dashboard(
  scope: {'tasks': allTasks ? 'all' : 'assigned', 'projects': 'all'},
  tasks: DashboardTaskStats(
    total: byStatus.values.fold(0, (a, b) => a + b),
    byStatus: byStatus,
    overdue: overdue,
    dueToday: dueToday,
    dueThisWeek: 0,
    completedThisWeek: completedThisWeek,
  ),
  projects: DashboardProjectStats(total: projects.length, byStatus: const {}),
  focus: focus,
  activeProjects: projects,
  team: team,
);

/// [DashboardRepository] for widget tests: returns [value] (or throws
/// [error]) and counts the loads.
class FakeDashboardRepository extends DashboardRepository {
  FakeDashboardRepository({Dashboard? value})
    : value = value ?? dashboard(),
      super(_UnusedDashboardApi());

  Dashboard value;
  Object? error;
  var loads = 0;

  @override
  Future<Dashboard> load({DateTime? now}) async {
    loads++;
    if (error case final e?) throw e;
    return value;
  }
}

class _UnusedDashboardApi implements DashboardApi {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

/// Scriptable [DashboardApi] for the repository unit test.
class FakeDashboardApi implements DashboardApi {
  Future<ApiResponse<Dashboard>> Function(String? today)? onGet;

  @override
  Future<ApiResponse<Dashboard>> get({String? today}) => onGet!(today);
}

// ----------------------------------------------------------- attachments

Attachment attachment(
  int id, {
  AttachmentKind kind = AttachmentKind.file,
  String? fileName,
  int? durationMs,
}) => Attachment(
  id: id,
  kind: kind,
  fileName: fileName ?? 'file$id.pdf',
  contentType: kind == AttachmentKind.voice ? 'audio/webm' : 'application/pdf',
  size: 2048,
  durationMs: durationMs,
  url: '/api/v1/files/$id',
);

DraftFile draftFile(String name, {int? size}) => DraftFile(
  name: name,
  bytes: Uint8List.fromList([1, 2, 3]),
  contentType: DraftFile.typeOf(name),
  size: size,
);

/// Records uploads (ids 501, 502, ...) and serves fixed bytes.
class FakeAttachmentsRepository extends AttachmentsRepository {
  FakeAttachmentsRepository() : super(_UnusedAttachmentsApi());

  final uploaded = <DraftFile>[];
  final downloaded = <int>[];

  /// Thrown by the next upload (then cleared).
  Object? failNext;

  @override
  Future<List<int>> uploadAll(List<DraftFile> files) async {
    if (failNext case final error? when files.isNotEmpty) {
      failNext = null;
      throw error;
    }
    for (final f in files) {
      if (f.uploadedId != null) continue;
      uploaded.add(f);
      f.uploadedId = 500 + uploaded.length;
    }
    return [for (final f in files) f.uploadedId!];
  }

  @override
  Future<Uint8List> download(Attachment attachment) async {
    downloaded.add(attachment.id);
    return Uint8List.fromList([9]);
  }
}

class _UnusedAttachmentsApi implements AttachmentsApi {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class FakeAttachmentPicker implements AttachmentPicker {
  FakeAttachmentPicker([this.next = const []]);

  List<DraftFile> next;

  @override
  Future<List<DraftFile>> pick() async => next;
}

/// Always records the same 3 s clip, unless [error] is set.
class FakeVoiceRecorder implements VoiceRecorder {
  VoiceRecorderException? error;
  var recording = false;

  @override
  Future<void> start() async {
    if (error case final e?) throw e;
    recording = true;
  }

  @override
  Future<VoiceRecording?> stop() async {
    recording = false;
    return VoiceRecording(
      bytes: Uint8List.fromList([7]),
      mimeType: 'audio/webm',
      duration: const Duration(seconds: 3),
    );
  }

  @override
  void cancel() => recording = false;
}

/// Records what it plays; [end] finishes the clip.
class FakeClipPlayer implements ClipPlayer {
  final played = <Uint8List>[];
  var paused = false;
  void Function()? _onEnded;

  void end() => _onEnded?.call();

  @override
  Future<void> play(
    Uint8List bytes,
    String mimeType, {
    required void Function(Duration position) onPosition,
    required void Function() onEnded,
  }) async {
    played.add(bytes);
    paused = false;
    _onEnded = onEnded;
  }

  @override
  void pause() => paused = true;

  @override
  Future<void> resume() async => paused = false;

  @override
  void stop() => _onEnded = null;
}

class FakeFileSaver implements FileSaver {
  final saved = <String>[];

  @override
  void save(Uint8List bytes, String fileName) => saved.add(fileName);
}

// -------------------------------------------- calendar, search, reports

Person person(int id, String name, {UserRole role = UserRole.user}) =>
    Person(role: role, id: id, name: name, email: '$name@example.com');

Meeting meeting(
  int id, {
  String title = 'Sync',
  required DateTime startsAt,
  Duration length = const Duration(hours: 1),
  List<Attendee> attendees = const [],
  bool canEdit = true,
  Person? organizer,
  String? location,
}) => Meeting(
  id: id,
  title: title,
  startsAt: startsAt,
  endsAt: startsAt.add(length),
  attendees: attendees,
  canEdit: canEdit,
  organizer: organizer,
  location: location,
);

/// Serves [data] for any month and records what is saved.
class FakeCalendarRepository extends CalendarRepository {
  FakeCalendarRepository({CalendarData? data, this.invitable = const []})
    : data = data ?? CalendarData(),
      super(_UnusedCalendarApi());

  CalendarData data;
  List<Person> invitable;

  /// Thrown by the next save or delete (then cleared).
  Object? failNext;
  final ranges = <(DateTime, DateTime)>[];
  final saved = <(int?, MeetingRequest)>[];
  final deleted = <int>[];

  void _check() {
    if (failNext case final error?) {
      failNext = null;
      throw error;
    }
  }

  @override
  Future<CalendarData> load(DateTime from, DateTime to) async {
    ranges.add((from, to));
    return data;
  }

  @override
  Future<List<Person>> people() async => invitable;

  Meeting _save(int? id, MeetingRequest r) {
    _check();
    saved.add((id, r));
    final m = Meeting(
      id: id ?? 100 + saved.length,
      title: r.title,
      startsAt: r.startsAt,
      endsAt: r.endsAt,
      canEdit: true,
    );
    data = CalendarData(
      projects: data.projects,
      tasks: data.tasks,
      meetings: [
        for (final old in data.meetings)
          if (old.id != id) old,
        m,
      ],
    );
    return m;
  }

  @override
  Future<Meeting> create(MeetingRequest request) async => _save(null, request);

  @override
  Future<Meeting> update(int id, MeetingRequest request) async =>
      _save(id, request);

  @override
  Future<void> delete(int id) async {
    _check();
    deleted.add(id);
  }
}

class _UnusedCalendarApi implements CalendarApi {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class FakeSearchRepository extends SearchRepository {
  FakeSearchRepository([this.results = const SearchResults()])
    : super(_UnusedSearchApi());

  SearchResults results;
  final queries = <String>[];

  @override
  Future<SearchResults> search(String query) async {
    queries.add(query);
    return results;
  }
}

class _UnusedSearchApi implements SearchApi {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class FakeReportsRepository extends ReportsRepository {
  FakeReportsRepository({this.rows = const []}) : super(_UnusedReportsApi());

  List<List<String>> rows;

  /// Thrown by the next download (then cleared).
  Object? failNext;
  final previews = <ReportQuery>[];
  final files = <(ReportQuery, ReportFormat)>[];

  @override
  Future<Report> preview(ReportQuery q) async {
    previews.add(q);
    return Report(
      title: '${q.type.label} report',
      subtitle: 'All dates',
      summary: [ReportFigure(label: 'Rows', value: '${rows.length}')],
      columns: const [
        ReportColumn(label: 'Title', flex: 6),
        ReportColumn(label: 'Status', flex: 4),
      ],
      rows: rows,
    );
  }

  @override
  Future<Uint8List> file(ReportQuery q, ReportFormat format) async {
    if (failNext case final error?) {
      failNext = null;
      throw error;
    }
    files.add((q, format));
    return Uint8List.fromList([1]);
  }
}

class _UnusedReportsApi implements ReportsApi {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}
