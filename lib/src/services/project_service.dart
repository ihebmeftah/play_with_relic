import '../core/exceptions/app_exception.dart';
import '../dtos/project/create_project_dto.dart';
import '../dtos/project/project_schemas.dart';
import '../dtos/project/update_project_dto.dart';
import '../entities/account_ref.dart';
import '../entities/attachment.dart';
import '../entities/department.dart';
import '../entities/page.dart';
import '../entities/project.dart';
import '../entities/user.dart';
import '../repositories/department_repository.dart';
import '../repositories/project_repository.dart';
import '../repositories/user_repository.dart';
import 'attachment_service.dart';

/// A project with its department and lead resolved (both optional) and its
/// files.
typedef ProjectView = ({
  Project project,
  Department? department,
  User? lead,
  List<Attachment> attachments,
});

/// Business logic for projects. Scoped to the calling admin like users and
/// departments: another admin's project is 404, and the department / lead
/// must be one of the caller's own (422). `dueDate` may not be before
/// `startDate` (422). Knows nothing about HTTP.
///
/// `visibleTo` (a user without `projects.viewAll`) narrows every operation
/// to the projects that user leads or has a task in; others are 404. A
/// project they create without a lead gets them as lead, so they keep
/// seeing it.
class ProjectService {
  ProjectService(
    this._projects,
    this._departments,
    this._users,
    this._attachments,
  );

  final ProjectRepository _projects;
  final DepartmentRepository _departments;
  final UserRepository _users;
  final AttachmentService _attachments;

  Future<Page<ProjectView>> list(
    int adminId,
    PageRequest request,
    ProjectFilter filter, {
    int? visibleTo,
  }) async {
    final search = filter.search?.trim();
    final page = await _projects.findPageByAdmin(adminId, request, (
      status: filter.status,
      priority: filter.priority,
      departmentId: filter.departmentId,
      search: (search == null || search.isEmpty) ? null : search,
    ), visibleTo: visibleTo);
    final departments = {
      for (final d in await _departments.findAllByAdmin(adminId)) d.id: d,
    };
    final leads = {
      for (final u in await _users.findByIds({
        for (final p in page.items)
          if (p.leadId != null) p.leadId!,
      }))
        u.id: u,
    };
    final attachments = await _attachments.of(AttachmentTarget.project, [
      for (final p in page.items) p.id,
    ]);
    return page.map(
      (p) => (
        project: p,
        department: departments[p.departmentId],
        lead: leads[p.leadId],
        attachments: attachments[p.id] ?? const [],
      ),
    );
  }

  Future<ProjectView> getById(int adminId, int id, {int? visibleTo}) async =>
      _view(await _owned(adminId, id, visibleTo));

  /// File [attachmentId] of project [id], for a download.
  Future<AttachmentContent> attachment(
    int adminId,
    int id,
    int attachmentId, {
    int? visibleTo,
  }) async {
    await _owned(adminId, id, visibleTo);
    return _attachments.content(AttachmentTarget.project, id, attachmentId);
  }

  /// [by] is the caller: they can attach only what they uploaded.
  Future<ProjectView> create(
    int adminId,
    CreateProjectDto dto, {
    required AccountRef by,
    int? visibleTo,
  }) async {
    final startDate = _day(dto.startDate);
    final dueDate = _day(dto.dueDate);
    _ensureDateOrder(startDate, dueDate);
    final department = await _ownedDepartment(adminId, dto.departmentId);
    final lead = await _ownedLead(adminId, dto.leadId ?? visibleTo);
    final files = await _attachments.staged(by, dto.attachmentIds);
    final project = await _projects.create(
      Project(
        id: 0,
        name: dto.name,
        description: _blankToNull(dto.description),
        status: dto.status,
        priority: dto.priority,
        startDate: startDate,
        dueDate: dueDate,
        departmentId: department?.id,
        leadId: lead?.id,
        adminId: adminId,
        createdAt: DateTime.now(),
      ),
    );
    await _attachments.link(files, AttachmentTarget.project, project.id);
    return _view(project);
  }

  Future<ProjectView> update(
    int adminId,
    int id,
    UpdateProjectDto dto, {
    required AccountRef by,
    int? visibleTo,
  }) async {
    final existing = await _owned(adminId, id, visibleTo);
    final startDate = dto.sent('startDate')
        ? _day(dto.startDate)
        : existing.startDate;
    final dueDate = dto.sent('dueDate') ? _day(dto.dueDate) : existing.dueDate;
    _ensureDateOrder(startDate, dueDate);
    if (dto.sent('departmentId')) {
      await _ownedDepartment(adminId, dto.departmentId);
    }
    if (dto.sent('leadId')) await _ownedLead(adminId, dto.leadId);
    await _attachments.change(
      by,
      AttachmentTarget.project,
      id,
      add: dto.addAttachmentIds,
      remove: dto.removeAttachmentIds,
    );

    final updated = await _projects.update(
      existing.copyWith(
        name: dto.name ?? existing.name,
        description: dto.sent('description')
            ? _blankToNull(dto.description)
            : existing.description,
        status: dto.status ?? existing.status,
        priority: dto.priority ?? existing.priority,
        startDate: startDate,
        dueDate: dueDate,
        departmentId: dto.sent('departmentId')
            ? dto.departmentId
            : existing.departmentId,
        leadId: dto.sent('leadId') ? dto.leadId : existing.leadId,
        updatedAt: DateTime.now(),
      ),
    );
    return _view(updated);
  }

  Future<void> delete(int adminId, int id, {int? visibleTo}) async {
    await _owned(adminId, id, visibleTo);
    final deleted = await _attachments.deletingFiles(
      (repo) => repo.keysOfProject(id),
      () => _projects.delete(id),
    );
    if (!deleted) {
      throw NotFoundException('Project $id not found');
    }
  }

  Future<Project> _owned(int adminId, int id, [int? visibleTo]) async {
    final project = await _projects.findById(id);
    if (project == null ||
        project.adminId != adminId ||
        (visibleTo != null &&
            project.leadId != visibleTo &&
            !(await _projects.idsVisibleTo(adminId, visibleTo)).contains(id))) {
      throw NotFoundException('Project $id not found');
    }
    return project;
  }

  Future<ProjectView> _view(Project p) async => (
    project: p,
    department: p.departmentId == null
        ? null
        : await _departments.findById(p.departmentId!),
    lead: p.leadId == null ? null : await _users.findById(p.leadId!),
    attachments:
        (await _attachments.of(AttachmentTarget.project, [p.id]))[p.id] ??
        const [],
  );

  Future<Department?> _ownedDepartment(int adminId, int? id) async {
    if (id == null) return null;
    final department = await _departments.findById(id);
    if (department == null || department.adminId != adminId) {
      throw ValidationException({'departmentId': 'Department $id not found'});
    }
    return department;
  }

  Future<User?> _ownedLead(int adminId, int? id) async {
    if (id == null) return null;
    final user = await _users.findById(id);
    if (user == null || user.adminId != adminId) {
      throw ValidationException({'leadId': 'User $id not found'});
    }
    return user;
  }

  static void _ensureDateOrder(DateTime? start, DateTime? due) {
    if (start != null && due != null && due.isBefore(start)) {
      throw ValidationException({
        'dueDate': 'Due date must be on or after the start date',
      });
    }
  }

  /// Schemas already checked the format; `null` stays `null`.
  static DateTime? _day(String? value) =>
      value == null ? null : parseDay(value);

  static String? _blankToNull(String? s) =>
      (s == null || s.trim().isEmpty) ? null : s.trim();
}
