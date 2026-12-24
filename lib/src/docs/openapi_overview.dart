part of 'openapi_spec.dart';

// Calendar, meetings, search and reports sections of the OpenAPI spec:
// spread into `paths` and `components.schemas` by `buildOpenApiSpec`.

const _meetingAccess =
    'The admin sees and edits every meeting. A user sees those they '
    'organise or are invited to (others → 404) and, with '
    '`meetings.create`, creates meetings and edits their own (403 for the '
    'rest).';

Map<String, Object?> _queryDay(
  String name,
  String description, {
  bool required = false,
}) => {
  'name': name,
  'in': 'query',
  'required': required,
  'description': description,
  'schema': {'type': 'string', 'format': 'date'},
  'example': '2026-12-01',
};

Map<String, Object?> _array(Map<String, Object?> items) => {
  'type': 'array',
  'items': items,
};

const _nullableString = {
  'type': ['string', 'null'],
};

const _instantSchema = {
  'type': 'string',
  'format': 'date-time',
  'description': 'With an offset (`Z` or `+01:00`).',
  'example': '2026-12-24T09:00:00Z',
};

Map<String, Object?> _updateMeetingOperation(String method) => {
  'tags': ['Calendar'],
  'operationId': '${method}Meeting',
  'summary': 'Update a meeting (${method.toUpperCase()})',
  'description':
      'Partial update: PUT and PATCH behave the same. `null` clears '
      '`description`, `location` or `projectId`; `attendees` replaces the '
      'whole list. $_meetingAccess',
  'security': _bearer,
  'requestBody': {
    'required': true,
    'content': _jsonContent(_ref('schemas/UpdateMeetingRequest')),
  },
  'responses': {
    '200': {
      'description': 'The updated meeting.',
      'content': _jsonContent(_dataEnvelope(_ref('schemas/Meeting'))),
    },
    ..._projectResponses,
    '404': _errorResponse('NotFound'),
    '422': _errorResponse('ValidationFailed'),
  },
};

final _overviewPaths = <String, Object?>{
  '/api/v1/calendar': {
    'get': {
      'tags': ['Calendar'],
      'operationId': 'getCalendar',
      'summary': 'Everything dated between two days',
      'description':
          'Projects that start or are due, tasks that are due, and meetings, '
          'from `from` to `to` (both included, at most 100 days). Any '
          'signed-in account, scoped like the lists: tasks and projects '
          'follow `tasks.viewAll` / `projects.viewAll`. Meetings are instants '
          'and cover these days **in every time zone**: place them in the '
          'viewer\'s own and drop the ones outside.',
      'security': _bearer,
      'parameters': [
        _queryDay('from', 'First day.', required: true),
        _queryDay('to', 'Last day.', required: true),
      ],
      'responses': {
        '200': {
          'description': 'The calendar.',
          'content': _jsonContent(_dataEnvelope(_ref('schemas/Calendar'))),
        },
        '401': _errorResponse('Unauthorized'),
        '422': _errorResponse('ValidationFailed'),
      },
    },
  },
  '/api/v1/meetings': {
    'post': {
      'tags': ['Calendar'],
      'operationId': 'createMeeting',
      'summary': 'Schedule a meeting',
      'description':
          'The caller becomes the organizer. Attendees must be active people '
          'of the workspace, listed once, without the organizer (422 on '
          '`attendees`). $_meetingAccess',
      'security': _bearer,
      'requestBody': {
        'required': true,
        'content': _jsonContent(_ref('schemas/CreateMeetingRequest')),
      },
      'responses': {
        '201': {
          'description': 'The meeting.',
          'content': _jsonContent(_dataEnvelope(_ref('schemas/Meeting'))),
        },
        ..._projectResponses,
        '422': _errorResponse('ValidationFailed'),
      },
    },
  },
  '/api/v1/meetings/people': {
    'get': {
      'tags': ['Calendar'],
      'operationId': 'listInvitablePeople',
      'summary': 'Who can be invited',
      'description':
          'The active people of the workspace, the admin first. Needs '
          '`meetings.create`.',
      'security': _bearer,
      'responses': {
        '200': {
          'description': 'The people.',
          'content': _jsonContent(
            _dataEnvelope(_array(_ref('schemas/Person'))),
          ),
        },
        '401': _errorResponse('Unauthorized'),
        '403': _errorResponse('Forbidden'),
      },
    },
  },
  '/api/v1/meetings/{id}': {
    'parameters': [_idParameter],
    'get': {
      'tags': ['Calendar'],
      'operationId': 'getMeeting',
      'summary': 'Get a meeting',
      'description': _meetingAccess,
      'security': _bearer,
      'responses': {
        '200': {
          'description': 'The meeting.',
          'content': _jsonContent(_dataEnvelope(_ref('schemas/Meeting'))),
        },
        '400': _errorResponse('BadRequest'),
        '401': _errorResponse('Unauthorized'),
        '404': _errorResponse('NotFound'),
      },
    },
    'put': _updateMeetingOperation('put'),
    'patch': _updateMeetingOperation('patch'),
    'delete': {
      'tags': ['Calendar'],
      'operationId': 'deleteMeeting',
      'summary': 'Delete a meeting',
      'description': _meetingAccess,
      'security': _bearer,
      'responses': {
        '204': {'description': 'Deleted.'},
        ..._projectResponses,
        '404': _errorResponse('NotFound'),
      },
    },
  },
  '/api/v1/search': {
    'get': {
      'tags': ['Search'],
      'operationId': 'search',
      'summary': 'Search tasks, projects, people and meetings',
      'description':
          'Case-insensitive substring of titles and names (people: also '
          'emails), up to 6 of each kind, only what the caller can see. '
          'Open tasks come first, meetings nearest to now first. `people` is '
          'empty for a user who sees nobody elsewhere (no `inbox`, team, '
          'picker or `meetings.create` permission). A blank `q` finds '
          'nothing.',
      'security': _bearer,
      'parameters': [
        {
          'name': 'q',
          'in': 'query',
          'required': false,
          'description': 'What to look for, at most 100 characters.',
          'schema': {'type': 'string', 'maxLength': 100},
        },
      ],
      'responses': {
        '200': {
          'description': 'The results.',
          'content': _jsonContent(_dataEnvelope(_ref('schemas/SearchResults'))),
        },
        '401': _errorResponse('Unauthorized'),
        '422': _errorResponse('ValidationFailed'),
      },
    },
  },
  '/api/v1/reports/{type}': {
    'parameters': [
      {
        'name': 'type',
        'in': 'path',
        'required': true,
        'description': 'Anything else is 404.',
        'schema': {
          'type': 'string',
          'enum': ['tasks', 'projects', 'team', 'meetings'],
        },
      },
    ],
    'get': {
      'tags': ['Reports'],
      'operationId': 'getReport',
      'summary': 'A report, on screen or as a file',
      'description':
          'Without `format` (or `json`): the content as JSON. Otherwise the '
          'same content as a file rendered by the server (`csv`, `docx` = '
          'Word, `pdf`). Any signed-in account, scoped to what they can see; '
          '`team` needs a `users.*` permission (403).\n\n'
          'The period keeps tasks **due** in it, projects **running** in it '
          '(those without dates are left out) and meetings **starting** in '
          'it.',
      'security': _bearer,
      'parameters': [
        _queryEnum('format', 'Default: `json`.', [
          'json',
          'csv',
          'docx',
          'pdf',
        ]),
        _queryDay('from', 'First day of the period (default: no limit).'),
        _queryDay('to', 'Last day of the period (default: no limit).'),
        _queryInt(
          'projectId',
          'Only this project. 404 if the caller can\'t see it.',
          minimum: 1,
        ),
        _queryInt(
          'utcOffset',
          'The caller\'s minutes east of UTC, for clock times and "overdue".',
          minimum: -840,
          maximum: 840,
          defaultValue: 0,
        ),
      ],
      'responses': {
        '200': {
          'description': 'The report.',
          'content': {
            ..._jsonContent(_dataEnvelope(_ref('schemas/Report'))),
            for (final type in [
              'text/csv',
              'application/pdf',
              'application/vnd.openxmlformats-officedocument'
                  '.wordprocessingml.document',
            ])
              type: {
                'schema': {'type': 'string', 'format': 'binary'},
              },
          },
        },
        ..._projectResponses,
        '404': _errorResponse('NotFound'),
        '422': _errorResponse('ValidationFailed'),
      },
    },
  },
};

final _meetingFields = <String, Object?>{
  'title': {'type': 'string', 'maxLength': 200, 'example': 'Sprint planning'},
  'description': {..._nullableString, 'maxLength': 2000},
  'location': {
    ..._nullableString,
    'maxLength': 300,
    'description': 'A room or a link.',
  },
  'startsAt': _instantSchema,
  'endsAt': _instantSchema,
  'projectId': {
    'type': ['integer', 'null'],
  },
  'attendees': {
    'type': 'array',
    'maxItems': 100,
    'items': {
      'type': 'object',
      'required': ['role', 'id'],
      'properties': {
        'role': {
          'type': 'string',
          'enum': ['admin', 'user'],
        },
        'id': {'type': 'integer'},
        'required': {
          'type': 'boolean',
          'default': true,
          'description': '`false` = optional.',
        },
      },
    },
  },
};

final _overviewSchemas = <String, Object?>{
  'Person': {
    'type': 'object',
    'required': ['role', 'id', 'name', 'email', 'avatarUrl'],
    'properties': {
      'role': {
        'type': 'string',
        'enum': ['admin', 'user'],
      },
      'id': {'type': 'integer'},
      'name': {'type': 'string'},
      'email': {'type': 'string'},
      'avatarUrl': _nullableString,
    },
  },
  'ProjectSummary': {
    'type': 'object',
    'required': ['id', 'name', 'status', 'priority', 'startDate', 'dueDate'],
    'properties': {
      'id': {'type': 'integer'},
      'name': {'type': 'string'},
      'status': {'type': 'string', 'enum': _projectStatuses},
      'priority': {'type': 'string', 'enum': _projectPriorities},
      'startDate': _day,
      'dueDate': _day,
    },
  },
  'CreateMeetingRequest': {
    'type': 'object',
    'required': ['title', 'startsAt', 'endsAt'],
    'properties': _meetingFields,
  },
  'UpdateMeetingRequest': {
    'type': 'object',
    'minProperties': 1,
    'properties': _meetingFields,
  },
  'Meeting': {
    'type': 'object',
    'required': [
      'id',
      'title',
      'description',
      'location',
      'startsAt',
      'endsAt',
      'project',
      'organizer',
      'attendees',
      'canEdit',
      'createdAt',
      'updatedAt',
    ],
    'properties': {
      'id': {'type': 'integer'},
      'title': {'type': 'string'},
      'description': _nullableString,
      'location': _nullableString,
      'startsAt': _instantSchema,
      'endsAt': _instantSchema,
      'project': {
        'type': ['object', 'null'],
        'properties': {
          'id': {'type': 'integer'},
          'name': {'type': 'string'},
        },
      },
      'organizer': {
        'description': '`null` if their account was deleted.',
        'oneOf': [
          _ref('schemas/Person'),
          {'type': 'null'},
        ],
      },
      'attendees': _array({
        'type': 'object',
        'required': ['person', 'required'],
        'properties': {
          'person': _ref('schemas/Person'),
          'required': {'type': 'boolean'},
        },
      }),
      'canEdit': {
        'type': 'boolean',
        'description': 'Whether the caller may change or delete it.',
      },
      'createdAt': {'type': 'string', 'format': 'date-time'},
      'updatedAt': {
        'type': ['string', 'null'],
        'format': 'date-time',
      },
    },
  },
  'Calendar': {
    'type': 'object',
    'required': ['projects', 'tasks', 'meetings'],
    'properties': {
      'projects': _array(_ref('schemas/ProjectSummary')),
      'tasks': _array(_ref('schemas/Task')),
      'meetings': _array(_ref('schemas/Meeting')),
    },
  },
  'SearchResults': {
    'type': 'object',
    'required': ['tasks', 'projects', 'people', 'meetings'],
    'properties': {
      'tasks': _array(_ref('schemas/Task')),
      'projects': _array(_ref('schemas/ProjectSummary')),
      'people': _array({
        'type': 'object',
        'required': ['person', 'canMessage'],
        'properties': {
          'person': _ref('schemas/Person'),
          'canMessage': {'type': 'boolean'},
        },
      }),
      'meetings': _array(_ref('schemas/Meeting')),
    },
  },
  'Report': {
    'type': 'object',
    'required': [
      'type',
      'title',
      'subtitle',
      'generatedAt',
      'summary',
      'columns',
      'rows',
    ],
    'properties': {
      'type': {'type': 'string'},
      'title': {'type': 'string', 'example': 'Tasks report'},
      'subtitle': {'type': 'string', 'example': 'All dates'},
      'generatedAt': {'type': 'string', 'example': '2026-12-24 09:30 UTC'},
      'summary': _array({
        'type': 'object',
        'properties': {
          'label': {'type': 'string'},
          'value': {'type': 'string'},
        },
      }),
      'columns': _array({
        'type': 'object',
        'properties': {
          'label': {'type': 'string'},
          'flex': {'type': 'integer', 'description': 'Relative width.'},
          'numeric': {'type': 'boolean'},
        },
      }),
      'rows': _array(_array({'type': 'string'})),
    },
  },
};
