import 'dart:io';

import '../config/app_config.dart';
import '../core/security/password_hasher.dart';
import '../core/storage/file_attachment_storage.dart';
import '../database/connection.dart';
import '../dtos/department/create_department_dto.dart';
import '../dtos/project/create_project_dto.dart';
import '../dtos/project/project_schemas.dart' show formatDay;
import '../dtos/task/create_task_dto.dart';
import '../dtos/user/create_user_dto.dart';
import '../dtos/meeting/meeting_request_dtos.dart';
import '../entities/account.dart';
import '../entities/admin.dart';
import '../repositories/meeting_repository.dart';
import '../services/meeting_service.dart';
import '../services/workspace.dart';
import '../entities/account_ref.dart';
import '../entities/permission.dart';
import '../entities/role.dart';
import '../repositories/admin_repository.dart';
import '../repositories/attachment_repository.dart';
import '../repositories/department_repository.dart';
import '../repositories/project_repository.dart';
import '../repositories/task_repository.dart';
import '../repositories/user_repository.dart';
import '../services/attachment_service.dart';
import '../services/department_service.dart';
import '../services/email_rules.dart';
import '../services/project_service.dart';
import '../services/task_service.dart';
import '../services/user_service.dart';
import 'demo_data.dart';

/// Creates the demo workspace of `demo_data.dart`: an admin, 5 departments,
/// 5 users with different permissions, 4 projects of 10 tasks, 10
/// standalone tasks and 11 meetings. For development only: the password is
/// public.
///
/// Goes through the DTO validation and the services, like the API does.
/// When [demoAdminEmail] already exists, only a workspace without any
/// meeting gets them (it was seeded before they existed); the rest is left
/// alone. A failure half-way removes what was created.
Future<SeedOutcome> seedDemo(
  AppConfig config,
  AppDatabase database, {
  DateTime? today,
}) async {
  final admins = OrmAdminRepository(database);
  final users = OrmUserRepository(database);
  if (await admins.findByEmail(demoAdminEmail) case final existing?) {
    return _topUp(database, existing, today ?? DateTime.now());
  }
  // Check every email first, so a clash is reported before any write.
  for (final email in [demoAdminEmail, for (final u in demoUsers) u.email]) {
    await ensureEmailFree(email, admins: admins, users: users);
  }

  final hasher = BcryptPasswordHasher(cost: config.auth.bcryptCost);
  final admin = await admins.create(
    name: 'Admin',
    email: demoAdminEmail,
    passwordHash: hasher.hash(demoPassword),
  );
  try {
    final day = today ?? DateTime.now();
    await _fill(config, database, admin.id, hasher, day);
    await _addMeetings(database, admin, day);
  } catch (_) {
    await database.admins.delete(admin.id); // cascades to everything else
    rethrow;
  }
  return SeedOutcome.created;
}

/// What [seedDemo] did.
enum SeedOutcome { created, meetingsAdded, unchanged }

/// Adds what an older seed didn't have: the meetings, and the permission to
/// schedule them for the users who now have it.
Future<SeedOutcome> _topUp(
  AppDatabase database,
  Admin admin,
  DateTime today,
) async {
  if ((await OrmMeetingRepository(database).findAllByAdmin(admin.id))
      .isNotEmpty) {
    return SeedOutcome.unchanged;
  }
  await _addMeetings(database, admin, today);
  final users = OrmUserRepository(database);
  for (final demo in demoUsers) {
    final user = await users.findByEmail(demo.email);
    if (user == null ||
        user.adminId != admin.id ||
        !demo.permissions.contains(Permission.meetingsCreate)) {
      continue;
    }
    await users.update(
      user.copyWith(
        permissions: {...user.permissions, Permission.meetingsCreate},
      ),
    );
  }
  return SeedOutcome.meetingsAdded;
}

/// People and projects that no longer exist are skipped.
Future<void> _addMeetings(
  AppDatabase database,
  Admin admin,
  DateTime today,
) async {
  final users = OrmUserRepository(database);
  final projects = OrmProjectRepository(database);
  final service = MeetingService(
    OrmMeetingRepository(database),
    Workspace(OrmAdminRepository(database), users),
    projects,
  );
  final people = <int, Account>{adminPerson: AdminAccount(admin)};
  for (final (i, demo) in demoUsers.indexed) {
    final user = await users.findByEmail(demo.email);
    if (user != null && user.adminId == admin.id && user.isActive) {
      people[i + 1] = UserAccount(user);
    }
  }
  final projectIds = {
    for (final p in await projects.findAllByAdmin(admin.id)) p.name: p.id,
  };
  for (final m in demoMeetings) {
    final organizer = people[m.organizer] ?? people[adminPerson]!;
    // Local time: a 9:30 stand-up is at 9:30 where the seed runs.
    final start = DateTime(
      today.year,
      today.month,
      today.day + m.day,
      m.hour,
      m.minute,
    );
    await service.create(
      organizer,
      CreateMeetingDto.validated({
        'title': m.title,
        'description': m.description,
        'location': m.location,
        'startsAt': start.toUtc().toIso8601String(),
        'endsAt': start
            .add(Duration(minutes: m.minutes))
            .toUtc()
            .toIso8601String(),
        'projectId': projectIds[m.project],
        'attendees': [
          for (final (required, list) in [
            (true, m.required),
            (false, m.optional),
          ])
            for (final n in list)
              if (people[n] case final a? when a.ref != organizer.ref)
                {'role': a.role.name, 'id': a.id, 'required': required},
        ],
      }),
    );
  }
}

Future<void> _fill(
  AppConfig config,
  AppDatabase database,
  int adminId,
  PasswordHasher hasher,
  DateTime today,
) async {
  final users = OrmUserRepository(database);
  final departments = OrmDepartmentRepository(database);
  final projects = OrmProjectRepository(database);
  final attachments = AttachmentService(
    OrmAttachmentRepository(database),
    FileAttachmentStorage(Directory('${config.uploadsDir}/attachments')),
  );
  final departmentService = DepartmentService(departments);
  final userService = UserService(
    users,
    OrmAdminRepository(database),
    departments,
    hasher,
    attachments: attachments,
  );
  final projectService = ProjectService(
    projects,
    departments,
    users,
    attachments,
  );
  final taskService = TaskService(
    OrmTaskRepository(database),
    projects,
    users,
    attachments,
  );
  final by = AccountRef(role: Role.admin, id: adminId);

  String day(int offset) =>
      formatDay(DateTime.utc(today.year, today.month, today.day + offset));

  final departmentIds = <int>[];
  for (final d in demoDepartments) {
    final created = await departmentService.create(
      adminId,
      CreateDepartmentDto.validated({
        'name': d.name,
        'description': d.description,
      }),
    );
    departmentIds.add(created.department.id);
  }

  final userIds = <int>[];
  for (final u in demoUsers) {
    final user = await userService.create(
      adminId,
      CreateUserDto.validated({
        'name': u.name,
        'email': u.email,
        'password': demoPassword,
        'departmentId': departmentIds[u.department],
        'permissions': Permission.keysOf(u.permissions),
      }),
    );
    userIds.add(user.id);
  }

  Future<void> addTask(DemoTask t, [int? projectId]) => taskService.create(
    adminId,
    CreateTaskDto.validated({
      'title': t.title,
      'description': t.description,
      'status': t.status.name,
      'priority': t.priority.name,
      'dueDate': t.due == null ? null : day(t.due!),
      'projectId': projectId,
      'assigneeId': t.user == null ? null : userIds[t.user! - 1],
    }),
    by: by,
  );

  for (final p in demoProjects) {
    final created = await projectService.create(
      adminId,
      CreateProjectDto.validated({
        'name': p.name,
        'description': p.description,
        'status': p.status.name,
        'priority': p.priority.name,
        'startDate': day(p.start),
        'dueDate': day(p.due),
        'departmentId': departmentIds[p.department],
        'leadId': userIds[p.lead - 1],
      }),
      by: by,
    );
    for (final t in p.tasks) {
      await addTask(t, created.project.id);
    }
  }
  for (final t in demoStandaloneTasks) {
    await addTask(t);
  }
}
