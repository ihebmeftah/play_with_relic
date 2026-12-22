part of 'openapi_spec.dart';

// Dashboard section of the OpenAPI spec: spread into `paths` and
// `components.schemas` by `buildOpenApiSpec`.

Map<String, Object?> _counts(List<String> keys) => {
  'type': 'object',
  'required': keys,
  'properties': {
    for (final k in keys) k: {'type': 'integer', 'minimum': 0},
  },
};

final _dashboardPaths = <String, Object?>{
  '/api/v1/dashboard': {
    'get': {
      'tags': ['Dashboard'],
      'operationId': 'getDashboard',
      'summary': 'Workspace overview',
      'description':
          'Counters, the caller\'s focus list and open projects, in one '
          'call. Any signed-in account; scoped like the lists: a user '
          'without `tasks.viewAll` counts only the tasks assigned to them '
          '(`scope.tasks = assigned`), without `projects.viewAll` only the '
          'projects they lead or work on (`scope.projects = own`). `team` '
          'is present for admins and users with a `users.*` permission.\n\n'
          '`focus`: up to 8 open tasks that are urgent/high priority or due '
          'within 7 days (overdue included), earliest due first. '
          '`activeProjects`: up to 6 projects not completed/cancelled '
          '(active first, then nearest due date), with task progress. '
          '`completedThisWeek` = tasks done and last updated since Monday.',
      'security': _bearer,
      'parameters': [
        {
          'name': 'today',
          'in': 'query',
          'required': false,
          'description':
              'The caller\'s calendar day, for overdue / due today / this '
              'week (default: today in UTC). 422 if not `YYYY-MM-DD`.',
          'schema': {'type': 'string', 'format': 'date'},
          'example': '2026-12-22',
        },
      ],
      'responses': {
        '200': {
          'description': 'The overview.',
          'content': _jsonContent(_dataEnvelope(_ref('schemas/Dashboard'))),
        },
        '401': _errorResponse('Unauthorized'),
        '422': _errorResponse('ValidationFailed'),
      },
    },
  },
};

final _dashboardSchemas = <String, Object?>{
  'Dashboard': {
    'type': 'object',
    'required': [
      'today',
      'scope',
      'tasks',
      'projects',
      'focus',
      'activeProjects',
    ],
    'properties': {
      'today': {'type': 'string', 'format': 'date', 'example': '2026-12-22'},
      'scope': {
        'type': 'object',
        'required': ['tasks', 'projects'],
        'properties': {
          'tasks': {
            'type': 'string',
            'enum': ['all', 'assigned'],
          },
          'projects': {
            'type': 'string',
            'enum': ['all', 'own'],
          },
        },
      },
      'tasks': {
        'type': 'object',
        'required': [
          'total',
          'byStatus',
          'overdue',
          'dueToday',
          'dueThisWeek',
          'completedThisWeek',
        ],
        'properties': {
          'total': {'type': 'integer', 'example': 24},
          'byStatus': _counts(_taskStatuses),
          'overdue': {
            'type': 'integer',
            'description': 'Open, due before `today`.',
          },
          'dueToday': {'type': 'integer'},
          'dueThisWeek': {
            'type': 'integer',
            'description': 'Open, due from `today` to `today + 6`.',
          },
          'completedThisWeek': {'type': 'integer'},
        },
      },
      'projects': {
        'type': 'object',
        'required': ['total', 'byStatus'],
        'properties': {
          'total': {'type': 'integer', 'example': 5},
          'byStatus': _counts(_projectStatuses),
        },
      },
      'focus': {'type': 'array', 'items': _ref('schemas/Task')},
      'activeProjects': {
        'type': 'array',
        'items': {
          'type': 'object',
          'required': [
            'id',
            'name',
            'status',
            'priority',
            'dueDate',
            'taskCount',
            'doneCount',
          ],
          'properties': {
            'id': {'type': 'integer', 'format': 'int64'},
            'name': {'type': 'string'},
            'status': {'type': 'string', 'enum': _projectStatuses},
            'priority': {'type': 'string', 'enum': _projectPriorities},
            'dueDate': {
              'type': ['string', 'null'],
              'format': 'date',
            },
            'taskCount': {
              'type': 'integer',
              'description': 'Tasks in the project the caller can see.',
            },
            'doneCount': {'type': 'integer'},
          },
        },
      },
      'team': {
        'type': 'object',
        'description': 'Only for admins and user managers.',
        'required': ['members', 'active', 'online'],
        'properties': {
          'members': {'type': 'integer'},
          'active': {'type': 'integer'},
          'online': {'type': 'integer'},
        },
      },
    },
  },
};
