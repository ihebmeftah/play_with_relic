part of 'openapi_spec.dart';

// Tasks section of the OpenAPI spec: spread into `paths` and
// `components.schemas` by `buildOpenApiSpec`.

const _adminOnlyTasks =
    'Admins, or users with the matching permission (`tasks.create` / '
    '`tasks.update` / `tasks.delete`; reads need none): 403 otherwise. '
    'Only the workspace\'s tasks are visible (another admin\'s → 404). A '
    'user without `tasks.viewAll` sees only the tasks assigned to them; '
    'creating one without an `assigneeId` assigns it to them.';

const _taskStatuses = ['todo', 'inProgress', 'inReview', 'done'];
const _taskPriorities = ['low', 'medium', 'high', 'urgent'];

Map<String, Object?> _updateTaskOperation(String method) => {
  'tags': ['Tasks'],
  'operationId': '${method}Task',
  'summary': method == 'put' ? 'Update a task (PUT)' : 'Update a task (PATCH)',
  'description':
      'Partial update: PUT and PATCH behave the same. Send at least one '
      'field; `null` clears `description`, `dueDate`, `projectId` or '
      '`assigneeId`, an absent key leaves it unchanged. Moving a card to '
      'another board column is `{"status": "inProgress"}`. '
      '$_adminOnlyTasks',
  'security': _bearer,
  'requestBody': {
    'required': true,
    'content': _jsonContent(_ref('schemas/UpdateTaskRequest')),
  },
  'responses': {
    '200': {
      'description': 'The updated task.',
      'content': _jsonContent(_dataEnvelope(_ref('schemas/Task'))),
    },
    ..._projectResponses,
    '404': _errorResponse('NotFound'),
    '422': _errorResponse('ValidationFailed'),
  },
};

final _taskPaths = <String, Object?>{
  '/api/v1/tasks': {
    'get': {
      'tags': ['Tasks'],
      'operationId': 'listTasks',
      'summary': 'List my tasks (board, filterable)',
      'description':
          'Every matching task of the calling admin, **not paginated** (a '
          'board shows all its cards), with project and assignee embedded. '
          'Board order: priority (urgent first), due date (earliest first, '
          'none last), then newest. Filters combine with AND. A `projectId` '
          'that is not the caller\'s returns 404. $_adminOnlyTasks',
      'security': _bearer,
      'parameters': [
        _queryInt('projectId', 'Only tasks of this project.', minimum: 1),
        {
          'name': 'withoutProject',
          'in': 'query',
          'required': false,
          'description':
              '`true` = only standalone tasks (no project). Ignored when '
              '`projectId` is set.',
          'schema': {'type': 'boolean', 'default': false},
        },
        _queryEnum('status', 'Only this status.', _taskStatuses),
        _queryInt('assigneeId', 'Only tasks of this user.', minimum: 1),
        {
          'name': 'search',
          'in': 'query',
          'required': false,
          'description': 'Case-insensitive substring of the title.',
          'schema': {'type': 'string'},
        },
      ],
      'responses': {
        '200': {
          'description': 'The tasks.',
          'content': _jsonContent({
            'type': 'object',
            'required': ['data'],
            'properties': {
              'data': {'type': 'array', 'items': _ref('schemas/Task')},
            },
          }),
        },
        ..._projectResponses,
        '404': _errorResponse('NotFound'),
        '422': _errorResponse('ValidationFailed'),
      },
    },
    'post': {
      'tags': ['Tasks'],
      'operationId': 'createTask',
      'summary': 'Create a task',
      'description':
          'Without `projectId` the task stands alone. `projectId` / '
          '`assigneeId` must be the caller\'s own project / user (422). '
          '$_adminOnlyTasks',
      'security': _bearer,
      'requestBody': {
        'required': true,
        'content': _jsonContent(_ref('schemas/CreateTaskRequest')),
      },
      'responses': {
        '201': {
          'description': 'The created task.',
          'content': _jsonContent(_dataEnvelope(_ref('schemas/Task'))),
        },
        ..._projectResponses,
        '422': _errorResponse('ValidationFailed'),
      },
    },
  },
  '/api/v1/tasks/{id}': {
    'parameters': [_idParameter],
    'get': {
      'tags': ['Tasks'],
      'operationId': 'getTask',
      'summary': 'Get a task',
      'description': _adminOnlyTasks,
      'security': _bearer,
      'responses': {
        '200': {
          'description': 'The task.',
          'content': _jsonContent(_dataEnvelope(_ref('schemas/Task'))),
        },
        ..._projectResponses,
        '404': _errorResponse('NotFound'),
      },
    },
    'put': _updateTaskOperation('put'),
    'patch': _updateTaskOperation('patch'),
    'delete': {
      'tags': ['Tasks'],
      'operationId': 'deleteTask',
      'summary': 'Delete a task',
      'description': _adminOnlyTasks,
      'security': _bearer,
      'responses': {
        '204': {'description': 'Deleted. No body.'},
        ..._projectResponses,
        '404': _errorResponse('NotFound'),
      },
    },
  },
};

final _taskWriteProperties = <String, Object?>{
  'description': {
    'type': ['string', 'null'],
    'maxLength': 2000,
    'example': 'Mobile and desktop variants',
  },
  'status': {
    'type': 'string',
    'enum': _taskStatuses,
    'description': 'Board column. Default `todo`.',
  },
  'priority': {
    'type': 'string',
    'enum': _taskPriorities,
    'description': 'Default `medium`.',
  },
  'dueDate': {..._day, 'example': '2026-03-31'},
  'projectId': {
    'type': ['integer', 'null'],
    'format': 'int64',
    'description':
        'One of the caller\'s projects; `null` = standalone task. Deleting '
        'the project deletes its tasks.',
  },
  'assigneeId': {
    'type': ['integer', 'null'],
    'format': 'int64',
    'description': 'One of the caller\'s users; `null` = unassigned.',
  },
};

final _taskSchemas = <String, Object?>{
  'Task': {
    'type': 'object',
    'required': [
      'id',
      'title',
      'description',
      'status',
      'priority',
      'dueDate',
      'project',
      'assignee',
      'createdAt',
      'updatedAt',
      'attachments',
    ],
    'properties': {
      'id': {'type': 'integer', 'format': 'int64', 'example': 12},
      'title': {'type': 'string', 'example': 'Design the landing page'},
      'description': {
        'type': ['string', 'null'],
        'example': 'Mobile and desktop variants',
      },
      'status': {'type': 'string', 'enum': _taskStatuses},
      'priority': {'type': 'string', 'enum': _taskPriorities},
      'dueDate': {..._day, 'example': '2026-03-31'},
      'project': {
        'type': ['object', 'null'],
        'description': '`null` for a standalone task.',
        'required': ['id', 'name'],
        'properties': {
          'id': {'type': 'integer', 'format': 'int64', 'example': 7},
          'name': {'type': 'string', 'example': 'Apollo'},
        },
      },
      'assignee': {
        'type': ['object', 'null'],
        'required': ['id', 'name', 'email'],
        'properties': {
          'id': {'type': 'integer', 'format': 'int64', 'example': 3},
          'name': {'type': 'string', 'example': 'Ada Lovelace'},
          'email': {'type': 'string', 'format': 'email'},
        },
      },
      'createdAt': {'type': 'string', 'format': 'date-time'},
      'attachments': _attachmentList,
      'updatedAt': {
        'type': ['string', 'null'],
        'format': 'date-time',
      },
    },
  },
  'CreateTaskRequest': {
    'type': 'object',
    'required': ['title'],
    'description': 'Unknown keys are ignored.',
    'properties': {
      'title': {
        'type': 'string',
        'maxLength': 200,
        'description': 'Not blank; trimmed.',
        'example': 'Design the landing page',
      },
      ..._taskWriteProperties,
      'attachmentIds': _attachmentIds(
        'Your staged uploads (`POST /attachments`) to attach.',
      ),
    },
  },
  'UpdateTaskRequest': {
    'type': 'object',
    'minProperties': 1,
    'description':
        'At least one field. `null` clears a nullable field; an absent key '
        'leaves it unchanged.',
    'properties': {
      'title': {'type': 'string', 'maxLength': 200},
      ..._taskWriteProperties,
      ..._attachmentChanges,
    },
  },
};
