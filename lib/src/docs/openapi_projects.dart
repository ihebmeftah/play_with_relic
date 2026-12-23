part of 'openapi_spec.dart';

// Projects section of the OpenAPI spec: spread into `paths` and
// `components.schemas` by `buildOpenApiSpec`.

const _adminOnlyProjects =
    'Admins, or users with the matching permission (`projects.create` / '
    '`projects.update` / `projects.delete`; reads need none): 403 '
    'otherwise. Only the workspace\'s projects are visible (another '
    'admin\'s → 404). A user without `projects.viewAll` sees only the '
    'projects they lead or have a task assigned in; creating one without '
    'a `leadId` makes them its lead.';

const _projectStatuses = [
  'planning',
  'active',
  'onHold',
  'completed',
  'cancelled',
];
const _projectPriorities = ['low', 'medium', 'high', 'urgent'];

Map<String, Object?> _queryEnum(
  String name,
  String description,
  List<String> values,
) => {
  'name': name,
  'in': 'query',
  'required': false,
  'description': description,
  'schema': {'type': 'string', 'enum': values},
};

const _projectResponses = {
  '400': {r'$ref': '#/components/responses/BadRequest'},
  '401': {r'$ref': '#/components/responses/Unauthorized'},
  '403': {r'$ref': '#/components/responses/Forbidden'},
};

Map<String, Object?> _updateProjectOperation(String method) => {
  'tags': ['Projects'],
  'operationId': '${method}Project',
  'summary': method == 'put'
      ? 'Update a project (PUT)'
      : 'Update a project (PATCH)',
  'description':
      'Partial update: PUT and PATCH behave the same. Send at least one '
      'field; `null` clears `description`, `startDate`, `dueDate`, '
      '`departmentId` or `leadId`, an absent key leaves it unchanged. The '
      'resulting `dueDate` may not be before `startDate` (422). '
      '$_adminOnlyProjects',
  'security': _bearer,
  'requestBody': {
    'required': true,
    'content': _jsonContent(_ref('schemas/UpdateProjectRequest')),
  },
  'responses': {
    '200': {
      'description': 'The updated project.',
      'content': _jsonContent(_dataEnvelope(_ref('schemas/Project'))),
    },
    ..._projectResponses,
    '404': _errorResponse('NotFound'),
    '422': _errorResponse('ValidationFailed'),
  },
};

final _projectPaths = <String, Object?>{
  '/api/v1/projects': {
    'get': {
      'tags': ['Projects'],
      'operationId': 'listProjects',
      'summary': 'List my projects (paginated, filterable)',
      'description':
          'One page of the calling admin\'s projects, newest first, with '
          'their department and lead embedded. Filters combine with AND. '
          '$_adminOnlyProjects',
      'security': _bearer,
      'parameters': [
        _queryInt('page', 'Page number, from 1.', minimum: 1, defaultValue: 1),
        _queryInt(
          'pageSize',
          'Projects per page.',
          minimum: 1,
          maximum: 100,
          defaultValue: 20,
        ),
        _queryEnum('status', 'Only this status.', _projectStatuses),
        _queryEnum('priority', 'Only this priority.', _projectPriorities),
        _queryInt(
          'departmentId',
          'Only projects of this department.',
          minimum: 1,
        ),
        {
          'name': 'search',
          'in': 'query',
          'required': false,
          'description': 'Case-insensitive substring of the name.',
          'schema': {'type': 'string'},
        },
      ],
      'responses': {
        '200': {
          'description': 'One page of projects.',
          'content': _jsonContent({
            'type': 'object',
            'required': ['data', 'meta'],
            'properties': {
              'data': {'type': 'array', 'items': _ref('schemas/Project')},
              'meta': _ref('schemas/PageMeta'),
            },
          }),
        },
        ..._projectResponses,
        '422': _errorResponse('ValidationFailed'),
      },
    },
    'post': {
      'tags': ['Projects'],
      'operationId': 'createProject',
      'summary': 'Create a project',
      'description':
          '`departmentId` / `leadId` must be the caller\'s own department / '
          'user, and `dueDate` may not be before `startDate` (422). '
          '$_adminOnlyProjects',
      'security': _bearer,
      'requestBody': {
        'required': true,
        'content': _jsonContent(_ref('schemas/CreateProjectRequest')),
      },
      'responses': {
        '201': {
          'description': 'The created project.',
          'content': _jsonContent(_dataEnvelope(_ref('schemas/Project'))),
        },
        ..._projectResponses,
        '422': _errorResponse('ValidationFailed'),
      },
    },
  },
  '/api/v1/projects/{id}': {
    'parameters': [_idParameter],
    'get': {
      'tags': ['Projects'],
      'operationId': 'getProject',
      'summary': 'Get a project',
      'description': _adminOnlyProjects,
      'security': _bearer,
      'responses': {
        '200': {
          'description': 'The project.',
          'content': _jsonContent(_dataEnvelope(_ref('schemas/Project'))),
        },
        ..._projectResponses,
        '404': _errorResponse('NotFound'),
      },
    },
    'put': _updateProjectOperation('put'),
    'patch': _updateProjectOperation('patch'),
    'delete': {
      'tags': ['Projects'],
      'operationId': 'deleteProject',
      'summary': 'Delete a project',
      'description': _adminOnlyProjects,
      'security': _bearer,
      'responses': {
        '204': {'description': 'Deleted. No body.'},
        ..._projectResponses,
        '404': _errorResponse('NotFound'),
      },
    },
  },
};

const _day = {
  'type': ['string', 'null'],
  'format': 'date',
  'description': 'Calendar day, `YYYY-MM-DD`.',
};

final _projectWriteProperties = <String, Object?>{
  'description': {
    'type': ['string', 'null'],
    'maxLength': 2000,
    'example': 'Land on the moon',
  },
  'status': {
    'type': 'string',
    'enum': _projectStatuses,
    'description': 'Default `planning`.',
  },
  'priority': {
    'type': 'string',
    'enum': _projectPriorities,
    'description': 'Default `medium`.',
  },
  'startDate': {..._day, 'example': '2026-01-10'},
  'dueDate': {
    ..._day,
    'description': '`YYYY-MM-DD`, on or after `startDate`.',
    'example': '2026-03-31',
  },
  'departmentId': {
    'type': ['integer', 'null'],
    'format': 'int64',
    'description': 'One of the caller\'s departments; `null` = none.',
  },
  'leadId': {
    'type': ['integer', 'null'],
    'format': 'int64',
    'description': 'One of the caller\'s users; `null` = none.',
  },
};

final _projectSchemas = <String, Object?>{
  'Project': {
    'type': 'object',
    'required': [
      'id',
      'name',
      'description',
      'status',
      'priority',
      'startDate',
      'dueDate',
      'department',
      'lead',
      'createdAt',
      'updatedAt',
      'attachments',
    ],
    'properties': {
      'id': {'type': 'integer', 'format': 'int64', 'example': 7},
      'name': {'type': 'string', 'example': 'Apollo'},
      'description': {
        'type': ['string', 'null'],
        'example': 'Land on the moon',
      },
      'status': {'type': 'string', 'enum': _projectStatuses},
      'priority': {'type': 'string', 'enum': _projectPriorities},
      'startDate': {..._day, 'example': '2026-01-10'},
      'dueDate': {..._day, 'example': '2026-03-31'},
      'department': {
        'type': ['object', 'null'],
        'required': ['id', 'name'],
        'properties': {
          'id': {'type': 'integer', 'format': 'int64', 'example': 2},
          'name': {'type': 'string', 'example': 'Engineering'},
        },
      },
      'lead': {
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
  'CreateProjectRequest': {
    'type': 'object',
    'required': ['name'],
    'description': 'Unknown keys are ignored.',
    'properties': {
      'name': {
        'type': 'string',
        'maxLength': 150,
        'description': 'Not blank; trimmed.',
        'example': 'Apollo',
      },
      ..._projectWriteProperties,
      'attachmentIds': _attachmentIds(
        'Your staged uploads (`POST /attachments`) to attach.',
      ),
    },
  },
  'UpdateProjectRequest': {
    'type': 'object',
    'minProperties': 1,
    'description':
        'At least one field. `null` clears a nullable field; an absent key '
        'leaves it unchanged.',
    'properties': {
      'name': {'type': 'string', 'maxLength': 150},
      ..._projectWriteProperties,
      ..._attachmentChanges,
    },
  },
};
