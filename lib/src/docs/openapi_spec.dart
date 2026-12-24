/// OpenAPI 3.1 description of the HTTP API, served at `GET /openapi.json`
/// and rendered by Swagger UI at `GET /docs`.
///
/// Hand-written: when you add or change an endpoint, update this file too
/// (the integration test in `test/integration/docs_api_test.dart` checks
/// that every documented path exists).
library;

part 'openapi_attachments.dart';
part 'openapi_projects.dart';
part 'openapi_tasks.dart';
part 'openapi_inbox.dart';
part 'openapi_settings.dart';
part 'openapi_dashboard.dart';
part 'openapi_overview.dart';

const _json = 'application/json';

Map<String, Object?> _ref(String name) => {r'$ref': '#/components/$name'};

Map<String, Object?> _jsonContent(Map<String, Object?> schema) => {
  _json: {'schema': schema},
};

/// `{"data": <schema>}` success envelope.
Map<String, Object?> _dataEnvelope(Map<String, Object?> schema) => {
  'type': 'object',
  'required': ['data'],
  'properties': {'data': schema},
};

Map<String, Object?> _errorResponse(String name) => _ref('responses/$name');

const _idParameter = {
  'name': 'id',
  'in': 'path',
  'required': true,
  'description': 'Resource id (integer; a non-integer value returns 400).',
  'schema': {'type': 'integer', 'format': 'int64', 'minimum': 1},
};

Map<String, Object?> _queryInt(
  String name,
  String description, {
  int? minimum,
  int? maximum,
  int? defaultValue,
}) => {
  'name': name,
  'in': 'query',
  'required': false,
  'description': description,
  'schema': {
    'type': 'integer',
    'minimum': ?minimum,
    'maximum': ?maximum,
    'default': ?defaultValue,
  },
};

/// Departments CRUD operation (PUT and PATCH share one shape).
Map<String, Object?> _updateDepartmentOperation(String method) => {
  'tags': ['Departments'],
  'operationId': '${method}Department',
  'summary': method == 'put'
      ? 'Update a department (PUT)'
      : 'Update a department (PATCH)',
  'description':
      'Partial update: PUT and PATCH behave the same. Send at least one of '
      '`name`, `description` (`null` clears it). $_adminOnlyDepartments',
  'security': _bearer,
  'requestBody': {
    'required': true,
    'content': _jsonContent(_ref('schemas/UpdateDepartmentRequest')),
  },
  'responses': {
    '200': {
      'description': 'The updated department.',
      'content': _jsonContent(_dataEnvelope(_ref('schemas/Department'))),
    },
    '400': _errorResponse('BadRequest'),
    '401': _errorResponse('Unauthorized'),
    '403': _errorResponse('Forbidden'),
    '404': _errorResponse('NotFound'),
    '409': _errorResponse('Conflict'),
    '422': _errorResponse('ValidationFailed'),
  },
};

const _adminOnlyDepartments =
    'Writes require an **admin** token; reads are also open to users '
    'with any `users.*` permission or `projects.create|update` / '
    '`tasks.create|update` (pickers). 403 otherwise. Only the caller\'s '
    'workspace is visible: another admin\'s department returns 404.';

/// Any logged-in admin or user (`Authorization: Bearer <token>`).
const _bearer = [
  {'BearerAuth': <String>[]},
];

const _adminOnly =
    'Admins, or users with the matching permission: reads need any '
    '`users.*` permission (or `projects.create|update` / '
    '`tasks.create|update`, for pickers), create `users.create`, update '
    '`users.update`, delete `users.delete`. 403 otherwise, and also when '
    'a user sends `permissions` (admin only) or targets themselves (use '
    '`/auth/me`). Only the workspace\'s users are visible: another '
    'admin\'s user returns 404.';

Map<String, Object?> _updateOperation(String method) => {
  'tags': ['Users'],
  'operationId': '${method}User',
  'summary': method == 'put' ? 'Update a user (PUT)' : 'Update a user (PATCH)',
  'description':
      'Partial update: PUT and PATCH behave the same. '
      'Send at least one of `name`, `email`, `password`, `departmentId` '
      '(`null` removes the user from their department). $_adminOnly',
  'security': _bearer,
  'requestBody': {
    'required': true,
    'content': _jsonContent(_ref('schemas/UpdateUserRequest')),
  },
  'responses': {
    '200': {
      'description': 'The updated user.',
      'content': _jsonContent(_dataEnvelope(_ref('schemas/User'))),
    },
    '400': _errorResponse('BadRequest'),
    '401': _errorResponse('Unauthorized'),
    '403': _errorResponse('Forbidden'),
    '404': _errorResponse('NotFound'),
    '409': _errorResponse('Conflict'),
    '422': _errorResponse('ValidationFailed'),
  },
};

/// Builds the OpenAPI document. [version] is shown as the API version.
Map<String, Object?> buildOpenApiSpec({String version = '1.0.0'}) => {
  'openapi': '3.1.0',
  'info': {
    'title': 'play_with_relic API',
    'version': version,
    'description':
        'REST API built on Relic. Successful payloads are wrapped as '
        '`{"data": ...}`; errors as `{"error": {status, message, details?}}`. '
        'Log in with `POST /api/v1/auth/login`, then click **Authorize** and '
        'paste the `accessToken`. Admins and users live in separate tables; '
        'the token\'s `role` claim (`admin` / `user`) says which. Every '
        '`/api/v1` route except login and register needs that bearer token. '
        'Each admin owns a workspace (departments, users, projects, tasks). '
        'Admins can do everything in it; users get a list of `permissions` '
        '(see the `Permission` schema) set by their admin.',
  },
  // Relative server: "Try it out" targets whatever host serves the docs.
  'servers': [
    {'url': '/'},
  ],
  'tags': [
    {'name': 'Health', 'description': 'Liveness and database status.'},
    {
      'name': 'Auth',
      'description':
          'Admin sign-up, login (admins and users), current account.',
    },
    {
      'name': 'Attachments',
      'description': 'Uploads for projects, tasks and messages.',
    },
    {'name': 'Users', 'description': 'CRUD on the calling admin\'s users.'},
    {
      'name': 'Departments',
      'description': 'CRUD on the calling admin\'s departments.',
    },
    {
      'name': 'Projects',
      'description': 'CRUD on the calling admin\'s projects.',
    },
    {
      'name': 'Tasks',
      'description':
          'CRUD on the calling admin\'s tasks, with or without a project. '
          'Status = board column.',
    },
    {
      'name': 'Calendar',
      'description': 'The calendar, and meetings with their attendees.',
    },
    {'name': 'Search', 'description': 'The search bar.'},
    {
      'name': 'Reports',
      'description': 'Reports, downloadable as CSV, Word or PDF.',
    },
    {
      'name': 'Dashboard',
      'description': 'Overview of the caller\'s workspace (admins and users).',
    },
    {
      'name': 'Settings',
      'description':
          'The caller\'s own account: profile, password, photo and '
          'signed-in devices (admins and users).',
    },
    {
      'name': 'Inbox',
      'description':
          'Direct messages inside a workspace (admins and users), unread '
          'counts, "seen" receipts and a realtime WebSocket.',
    },
  ],
  'paths': {
    '/health': {
      'get': {
        'tags': ['Health'],
        'operationId': 'healthCheck',
        'summary': 'Health check',
        'description':
            'Checks that the server is up and PostgreSQL answers. '
            'This body is not wrapped in `data`.',
        'responses': {
          '200': {
            'description': 'Server and database are up.',
            'content': _jsonContent(_ref('schemas/Health')),
          },
          '503': {
            'description': 'Database unreachable.',
            'content': _jsonContent(_ref('schemas/Error')),
          },
        },
      },
    },
    '/api/v1/auth/login': {
      'post': {
        'tags': ['Auth'],
        'operationId': 'login',
        'summary': 'Log in',
        'description':
            'Public. Works for admins and users (emails are unique across '
            'both). Returns a bearer token for the other routes. Rate '
            'limited: 20 attempts per IP per 15 min, and an email is locked '
            'for 15 min after 5 failed logins (429, even with the right '
            'password).',
        'security': <Object>[],
        'requestBody': {
          'required': true,
          'content': _jsonContent(_ref('schemas/LoginRequest')),
        },
        'responses': {
          '200': {
            'description': 'Logged in.',
            'content': _jsonContent(_dataEnvelope(_ref('schemas/AuthToken'))),
          },
          '400': _errorResponse('BadRequest'),
          '429': _tooManyRequests,
          '401': _error(
            401,
            'Wrong email or password.',
            'Invalid email or password',
          ),
          '403': _error(
            403,
            'Right password, but the user was deactivated by their admin.',
            'This account has been deactivated. Contact your admin.',
          ),
          '422': _errorResponse('ValidationFailed'),
        },
      },
    },
    '/api/v1/auth/me': {
      'get': {
        'tags': ['Auth'],
        'operationId': 'me',
        'summary': 'Current account',
        'description': 'The admin or user behind the token.',
        'security': _bearer,
        'responses': {
          '200': {
            'description': 'The account behind the token.',
            'content': _jsonContent(_dataEnvelope(_ref('schemas/Account'))),
          },
          '401': _errorResponse('Unauthorized'),
        },
      },
      'patch': {
        'tags': ['Settings'],
        'operationId': 'updateMe',
        'summary': 'Update my name or email',
        'description': _settingsScope,
        'security': _bearer,
        'requestBody': {
          'required': true,
          'content': _jsonContent(_ref('schemas/UpdateProfileRequest')),
        },
        'responses': {
          '200': {
            'description': 'The updated account.',
            'content': _jsonContent(_dataEnvelope(_ref('schemas/Account'))),
          },
          '400': _errorResponse('BadRequest'),
          '401': _errorResponse('Unauthorized'),
          '409': _errorResponse('Conflict'),
          '422': _errorResponse('ValidationFailed'),
        },
      },
    },
    '/api/v1/auth/register': {
      'post': {
        'tags': ['Auth'],
        'operationId': 'register',
        'summary': 'Register an account',
        'description':
            'Public. Creates an **admin** (in the `admins` table) and returns '
            'a bearer token for it, like `POST /api/v1/auth/login`. 409 if '
            'the email is used by any admin or user.',
        'security': <Object>[],
        'requestBody': {
          'required': true,
          'content': _jsonContent(_ref('schemas/RegisterRequest')),
        },
        'responses': {
          '200': {
            'description': 'Registered and logged in.',
            'content': _jsonContent(_dataEnvelope(_ref('schemas/AuthToken'))),
          },
          '400': _errorResponse('BadRequest'),
          '429': _tooManyRequests,
          '409': _errorResponse('Conflict'),
          '422': _errorResponse('ValidationFailed'),
        },
      },
    },
    '/api/v1/auth/refresh': {
      'post': {
        'tags': ['Auth'],
        'operationId': 'refreshToken',
        'summary': 'Refresh the access token',
        'description':
            'Public (the access token may already be expired). Swaps a '
            'refresh token for a new access token **and a new refresh '
            'token**: each refresh token works once (rotation). Clients '
            'call this when a request returns 401, and on app start; if it '
            'fails, log the user out.',
        'security': <Object>[],
        'requestBody': {
          'required': true,
          'content': _jsonContent(_ref('schemas/RefreshRequest')),
        },
        'responses': {
          '200': {
            'description': 'New token pair.',
            'content': _jsonContent(_dataEnvelope(_ref('schemas/AuthToken'))),
          },
          '400': _errorResponse('BadRequest'),
          '429': _tooManyRequests,
          '401': _error(
            401,
            'Unknown, already used, revoked or expired refresh token, or '
                'the account was deleted.',
            'Invalid refresh token',
          ),
          '422': _errorResponse('ValidationFailed'),
        },
      },
    },
    '/api/v1/auth/logout': {
      'post': {
        'tags': ['Auth'],
        'operationId': 'logout',
        'summary': 'Log out',
        'description':
            'Public. Revokes the refresh token. Unknown or already revoked '
            'tokens are ignored. The access token stays valid until it '
            'expires: the client must forget it.',
        'security': <Object>[],
        'requestBody': {
          'required': true,
          'content': _jsonContent(_ref('schemas/RefreshRequest')),
        },
        'responses': {
          '204': {'description': 'Logged out. No body.'},
          '400': _errorResponse('BadRequest'),
          '422': _errorResponse('ValidationFailed'),
        },
      },
    },
    '/api/v1/users': {
      'get': {
        'tags': ['Users'],
        'operationId': 'listUsers',
        'summary': 'List my users (paginated)',
        'description':
            'One page of the users owned by the calling admin, ordered by id '
            'ascending. `meta` gives the page, page size, total and number '
            'of pages. $_adminOnly',
        'security': _bearer,
        'parameters': [
          _queryInt(
            'page',
            'Page number, from 1.',
            minimum: 1,
            defaultValue: 1,
          ),
          _queryInt(
            'pageSize',
            'Users per page.',
            minimum: 1,
            maximum: 100,
            defaultValue: 20,
          ),
          _queryInt(
            'departmentId',
            'Only users in this department.',
            minimum: 1,
          ),
        ],
        'responses': {
          '200': {
            'description': 'One page of users.',
            'content': _jsonContent({
              'type': 'object',
              'required': ['data', 'meta'],
              'properties': {
                'data': {'type': 'array', 'items': _ref('schemas/User')},
                'meta': _ref('schemas/PageMeta'),
              },
            }),
          },
          '400': _errorResponse('BadRequest'),
          '401': _errorResponse('Unauthorized'),
          '403': _errorResponse('Forbidden'),
          '422': _errorResponse('ValidationFailed'),
        },
      },
      'post': {
        'tags': ['Users'],
        'operationId': 'createUser',
        'summary': 'Create a user',
        'description':
            'Creates a user owned by the calling admin, optionally in one of '
            'their departments. $_adminOnly 409 if the email is used by any '
            'admin or user; 422 if `departmentId` is not one of the caller\'s '
            'departments.',
        'security': _bearer,
        'requestBody': {
          'required': true,
          'content': _jsonContent(_ref('schemas/CreateUserRequest')),
        },
        'responses': {
          '201': {
            'description': 'The created user.',
            'content': _jsonContent(_dataEnvelope(_ref('schemas/User'))),
          },
          '400': _errorResponse('BadRequest'),
          '401': _errorResponse('Unauthorized'),
          '403': _errorResponse('Forbidden'),
          '409': _errorResponse('Conflict'),
          '422': _errorResponse('ValidationFailed'),
        },
      },
    },
    '/api/v1/users/{id}': {
      'parameters': [_idParameter],
      'get': {
        'tags': ['Users'],
        'operationId': 'getUser',
        'summary': 'Get a user',
        'description': _adminOnly,
        'security': _bearer,
        'responses': {
          '200': {
            'description': 'The user.',
            'content': _jsonContent(_dataEnvelope(_ref('schemas/User'))),
          },
          '400': _errorResponse('BadRequest'),
          '401': _errorResponse('Unauthorized'),
          '403': _errorResponse('Forbidden'),
          '404': _errorResponse('NotFound'),
        },
      },
      'put': _updateOperation('put'),
      'patch': _updateOperation('patch'),
      'delete': {
        'tags': ['Users'],
        'operationId': 'deleteUser',
        'summary': 'Delete a user',
        'description': _adminOnly,
        'security': _bearer,
        'responses': {
          '204': {'description': 'Deleted. No body.'},
          '400': _errorResponse('BadRequest'),
          '401': _errorResponse('Unauthorized'),
          '403': _errorResponse('Forbidden'),
          '404': _errorResponse('NotFound'),
        },
      },
    },
    '/api/v1/departments': {
      'get': {
        'tags': ['Departments'],
        'operationId': 'listDepartments',
        'summary': 'List my departments',
        'description':
            'All departments of the calling admin, ordered by name, each '
            'with its `userCount`. $_adminOnlyDepartments',
        'security': _bearer,
        'responses': {
          '200': {
            'description': 'The departments.',
            'content': _jsonContent(
              _dataEnvelope({
                'type': 'array',
                'items': _ref('schemas/Department'),
              }),
            ),
          },
          '401': _errorResponse('Unauthorized'),
          '403': _errorResponse('Forbidden'),
        },
      },
      'post': {
        'tags': ['Departments'],
        'operationId': 'createDepartment',
        'summary': 'Create a department',
        'description':
            'Names are unique per admin (409). $_adminOnlyDepartments',
        'security': _bearer,
        'requestBody': {
          'required': true,
          'content': _jsonContent(_ref('schemas/CreateDepartmentRequest')),
        },
        'responses': {
          '201': {
            'description': 'The created department.',
            'content': _jsonContent(_dataEnvelope(_ref('schemas/Department'))),
          },
          '400': _errorResponse('BadRequest'),
          '401': _errorResponse('Unauthorized'),
          '403': _errorResponse('Forbidden'),
          '409': _errorResponse('Conflict'),
          '422': _errorResponse('ValidationFailed'),
        },
      },
    },
    '/api/v1/departments/{id}': {
      'parameters': [_idParameter],
      'get': {
        'tags': ['Departments'],
        'operationId': 'getDepartment',
        'summary': 'Get a department',
        'description': _adminOnlyDepartments,
        'security': _bearer,
        'responses': {
          '200': {
            'description': 'The department.',
            'content': _jsonContent(_dataEnvelope(_ref('schemas/Department'))),
          },
          '400': _errorResponse('BadRequest'),
          '401': _errorResponse('Unauthorized'),
          '403': _errorResponse('Forbidden'),
          '404': _errorResponse('NotFound'),
        },
      },
      'put': _updateDepartmentOperation('put'),
      'patch': _updateDepartmentOperation('patch'),
      'delete': {
        'tags': ['Departments'],
        'operationId': 'deleteDepartment',
        'summary': 'Delete a department',
        'description':
            'Its users are kept, with `departmentId` set to `null`. '
            '$_adminOnlyDepartments',
        'security': _bearer,
        'responses': {
          '204': {'description': 'Deleted. No body.'},
          '400': _errorResponse('BadRequest'),
          '401': _errorResponse('Unauthorized'),
          '403': _errorResponse('Forbidden'),
          '404': _errorResponse('NotFound'),
        },
      },
    },
    ..._attachmentPaths,
    ..._projectPaths,
    ..._taskPaths,
    ..._inboxPaths,
    ..._settingsPaths,
    ..._dashboardPaths,
    ..._overviewPaths,
  },
  'components': {
    'securitySchemes': {
      'BearerAuth': {
        'type': 'http',
        'scheme': 'bearer',
        'bearerFormat': 'JWT',
        'description': 'The `accessToken` from `POST /api/v1/auth/login`.',
      },
    },
    'schemas': {
      ..._attachmentSchemas,
      ..._projectSchemas,
      ..._taskSchemas,
      ..._inboxSchemas,
      ..._settingsSchemas,
      ..._dashboardSchemas,
      ..._overviewSchemas,
      'Permission': {
        'type': 'string',
        'description':
            'What a user may do (admins implicitly have all). New users get '
            '`["inbox"]`. `*.viewAll`: see every project/task of the '
            'workspace instead of only their own.',
        'enum': [
          'projects.viewAll',
          'projects.create',
          'projects.update',
          'projects.delete',
          'tasks.viewAll',
          'tasks.create',
          'tasks.update',
          'tasks.delete',
          'users.view',
          'users.create',
          'users.update',
          'users.delete',
          'inbox',
          'meetings.create',
        ],
      },
      'User': {
        'type': 'object',
        'description': 'A row of `users`, owned by one admin.',
        'required': [
          'id',
          'name',
          'email',
          'adminId',
          'departmentId',
          'createdAt',
          'updatedAt',
          'isActive',
          'lastSeenAt',
          'online',
        ],
        'properties': {
          'id': {'type': 'integer', 'format': 'int64', 'example': 1},
          'name': {'type': 'string', 'example': 'Ada'},
          'email': {'type': 'string', 'format': 'email', 'example': 'ada@x.io'},
          'adminId': {
            'type': 'integer',
            'format': 'int64',
            'description': 'The owning admin.',
            'example': 1,
          },
          'departmentId': {
            'type': ['integer', 'null'],
            'format': 'int64',
            'description': 'The user\'s department, or `null`.',
            'example': 2,
          },
          'createdAt': {
            'type': 'string',
            'format': 'date-time',
            'example': '2026-12-06T17:35:47.171741Z',
          },
          'updatedAt': {
            'type': ['string', 'null'],
            'format': 'date-time',
            'example': null,
          },
          'isActive': {
            'type': 'boolean',
            'description':
                '`false` = deactivated: can\'t sign in, all sessions ended.',
          },
          'lastSeenAt': {
            'type': ['string', 'null'],
            'format': 'date-time',
            'description':
                'Last time the user was connected to the app; `null` = never.',
          },
          'online': {
            'type': 'boolean',
            'description': 'Connected right now (open realtime socket).',
          },
          'permissions': {
            'type': 'array',
            'items': {r'$ref': '#/components/schemas/Permission'},
            'example': ['inbox', 'tasks.create'],
          },
          'avatarUrl': {
            'type': ['string', 'null'],
            'description':
                'Profile photo path, relative to the API base. Null = none.',
          },
        },
      },
      'Account': {
        'type': 'object',
        'description':
            'The signed-in admin or user. `role` is not stored: it says '
            'which table the account is in, and `id` is a row id there.',
        'required': ['id', 'name', 'email', 'role', 'createdAt', 'updatedAt'],
        'properties': {
          'id': {'type': 'integer', 'format': 'int64', 'example': 1},
          'name': {'type': 'string', 'example': 'Ada'},
          'email': {'type': 'string', 'format': 'email', 'example': 'ada@x.io'},
          'role': _ref('schemas/Role'),
          'adminId': {
            'type': 'integer',
            'format': 'int64',
            'description': 'Only for users: the owning admin.',
            'example': 1,
          },
          'createdAt': {
            'type': 'string',
            'format': 'date-time',
            'example': '2026-12-06T17:35:47.171741Z',
          },
          'updatedAt': {
            'type': ['string', 'null'],
            'format': 'date-time',
            'example': null,
          },
          'avatarUrl': {
            'type': ['string', 'null'],
            'description':
                'Profile photo path, relative to the API base '
                '(`GET /api/v1/avatars/{file}`). Null = none.',
            'example': '/api/v1/avatars/3f9c2a…e1.png',
          },
          'permissions': {
            'type': 'array',
            'items': {r'$ref': '#/components/schemas/Permission'},
            'description': 'Admins: every permission.',
          },
        },
      },
      'CreateUserRequest': {
        'type': 'object',
        'required': ['name', 'email', 'password'],
        'description': 'Unknown keys are ignored.',
        'properties': {
          'name': {
            'type': 'string',
            'maxLength': 100,
            'description': 'Not blank; surrounding whitespace is trimmed.',
            'example': 'Ada',
          },
          'email': {
            'type': 'string',
            'format': 'email',
            'maxLength': 254,
            'description': 'Stored in lowercase; must be unique.',
            'example': 'ada@x.io',
          },
          'password': _password,
          'departmentId': {
            'type': ['integer', 'null'],
            'minimum': 1,
            'description':
                'Optional. One of the caller\'s departments; `null` = none.',
            'example': 2,
          },
          'permissions': {
            'type': 'array',
            'items': {r'$ref': '#/components/schemas/Permission'},
            'maxItems': 26,
            'description':
                'Admin only (403 for a user caller). Replaces the set; '
                'unknown keys → 422. Defaults to `["inbox"]`.',
          },
        },
      },
      'UpdateUserRequest': {
        'type': 'object',
        'minProperties': 1,
        'description':
            'At least one field. Unknown keys are ignored. '
            'Sending `password` replaces it. `isActive: false` deactivates '
            'the user: their refresh tokens are revoked, their access token '
            'stops working, and every open app logs out at once (socket '
            '`deactivated`, close 4403).',
        'properties': {
          'name': {'type': 'string', 'maxLength': 100, 'example': 'Ada L.'},
          'email': {
            'type': 'string',
            'format': 'email',
            'maxLength': 254,
            'example': 'ada.l@x.io',
          },
          'password': _password,
          'departmentId': {
            'type': ['integer', 'null'],
            'minimum': 1,
            'description':
                'Optional. One of the caller\'s departments; `null` = none.',
            'example': 2,
          },
          'permissions': {
            'type': 'array',
            'items': {r'$ref': '#/components/schemas/Permission'},
            'maxItems': 26,
            'description':
                'Admin only (403 for a user caller). Replaces the set; '
                'unknown keys → 422.',
          },
          'isActive': {
            'type': 'boolean',
            'description': '`false` deactivates, `true` reactivates.',
            'example': false,
          },
        },
      },
      'PageMeta': {
        'type': 'object',
        'required': ['page', 'pageSize', 'total', 'totalPages'],
        'properties': {
          'page': {'type': 'integer', 'example': 1},
          'pageSize': {'type': 'integer', 'example': 20},
          'total': {
            'type': 'integer',
            'description': 'Matching items across all pages.',
            'example': 42,
          },
          'totalPages': {
            'type': 'integer',
            'description': 'At least 1.',
            'example': 3,
          },
        },
      },
      'Department': {
        'type': 'object',
        'required': [
          'id',
          'name',
          'description',
          'userCount',
          'createdAt',
          'updatedAt',
        ],
        'properties': {
          'id': {'type': 'integer', 'format': 'int64', 'example': 2},
          'name': {'type': 'string', 'example': 'Engineering'},
          'description': {
            'type': ['string', 'null'],
            'example': 'Builds the product',
          },
          'userCount': {
            'type': 'integer',
            'description': 'Users in this department.',
            'example': 5,
          },
          'createdAt': {
            'type': 'string',
            'format': 'date-time',
            'example': '2026-12-06T17:35:47.171741Z',
          },
          'updatedAt': {
            'type': ['string', 'null'],
            'format': 'date-time',
            'example': null,
          },
        },
      },
      'CreateDepartmentRequest': {
        'type': 'object',
        'required': ['name'],
        'description': 'Unknown keys are ignored.',
        'properties': {
          'name': {
            'type': 'string',
            'maxLength': 100,
            'description':
                'Not blank; trimmed; unique among the caller\'s departments.',
            'example': 'Engineering',
          },
          'description': {
            'type': ['string', 'null'],
            'maxLength': 500,
            'example': 'Builds the product',
          },
        },
      },
      'UpdateDepartmentRequest': {
        'type': 'object',
        'minProperties': 1,
        'description': 'At least one field. `"description": null` clears it.',
        'properties': {
          'name': {'type': 'string', 'maxLength': 100, 'example': 'R&D'},
          'description': {
            'type': ['string', 'null'],
            'maxLength': 500,
          },
        },
      },
      'Role': {
        'type': 'string',
        'enum': ['user', 'admin'],
        'description':
            'Which table the account is in (JWT `role` claim). `admin` '
            'manages their own users; `user` can only read their profile.',
      },
      'LoginRequest': {
        'type': 'object',
        'required': ['email', 'password'],
        'properties': {
          'email': {
            'type': 'string',
            'format': 'email',
            'example': 'admin@example.com',
          },
          'password': {
            'type': 'string',
            'format': 'password',
            'minLength': 1,
            'maxLength': 72,
          },
        },
      },
      'RegisterRequest': {
        'type': 'object',
        'required': ['name', 'email', 'password'],
        'description': 'Unknown keys (including `role`) are ignored.',
        'properties': {
          'name': {
            'type': 'string',
            'maxLength': 100,
            'description': 'Not blank; surrounding whitespace is trimmed.',
            'example': 'Ada',
          },
          'email': {
            'type': 'string',
            'format': 'email',
            'maxLength': 254,
            'description': 'Stored in lowercase; must be unique.',
            'example': 'ada@x.io',
          },
          'password': _password,
        },
      },
      'RefreshRequest': {
        'type': 'object',
        'required': ['refreshToken'],
        'properties': {
          'refreshToken': {
            'type': 'string',
            'minLength': 1,
            'maxLength': 200,
            'description': 'From login, register or a previous refresh.',
          },
        },
      },
      'AuthToken': {
        'type': 'object',
        'required': [
          'accessToken',
          'tokenType',
          'expiresIn',
          'refreshToken',
          'refreshExpiresIn',
          'user',
        ],
        'properties': {
          'accessToken': {'type': 'string', 'description': 'A JWT.'},
          'tokenType': {'type': 'string', 'const': 'Bearer'},
          'expiresIn': {
            'type': 'integer',
            'description': 'Seconds until the access token expires.',
            'example': 3600,
          },
          'refreshToken': {
            'type': 'string',
            'description':
                'Opaque, single-use. Send it to `POST /api/v1/auth/refresh` '
                'for a new pair. Store it securely.',
          },
          'refreshExpiresIn': {
            'type': 'integer',
            'description': 'Seconds until the refresh token expires.',
            'example': 2592000,
          },
          'user': _ref('schemas/Account'),
        },
      },
      'Health': {
        'type': 'object',
        'required': ['status', 'database', 'uptimeSeconds'],
        'properties': {
          'status': {
            'type': 'string',
            'enum': ['ok', 'degraded'],
          },
          'database': {
            'type': 'string',
            'enum': ['up', 'down'],
          },
          'uptimeSeconds': {'type': 'integer', 'example': 42},
        },
      },
      'Error': {
        'type': 'object',
        'required': ['error'],
        'properties': {
          'error': {
            'type': 'object',
            'required': ['status', 'message'],
            'properties': {
              'status': {'type': 'integer'},
              'message': {'type': 'string'},
              'details': {
                'type': 'object',
                'additionalProperties': true,
                'description': 'For 422: field name → message.',
              },
            },
          },
        },
      },
    },
    'responses': {
      'BadRequest': _error(
        400,
        'Empty body, invalid JSON, body not an object, or non-integer id.',
        'Request body is not valid JSON',
      ),
      'Unauthorized': _error(
        401,
        'Missing, invalid or expired bearer token.',
        'Missing bearer token',
      ),
      'Forbidden': _error(
        403,
        'Logged in, but not an admin.',
        'Requires the admin role',
      ),
      'NotFound': _error(404, 'User not found.', 'User 7 not found'),
      'Conflict': _error(
        409,
        'Email already in use, or the change would remove the last admin.',
        'Email ada@x.io is already in use',
      ),
      'ValidationFailed': {
        'description': 'Validation failed; `details` maps field → message.',
        'content': {
          _json: {
            'schema': _ref('schemas/Error'),
            'example': {
              'error': {
                'status': 422,
                'message': 'Validation failed',
                'details': {
                  'name': 'Field name is required',
                  'email': 'Value must be a valid email address',
                },
              },
            },
          },
        },
      },
    },
  },
};

const _password = {
  'type': 'string',
  'format': 'password',
  'minLength': 8,
  'maxLength': 72,
  'description': 'Stored as a bcrypt hash; never returned.',
};

Map<String, Object?> _error(int status, String description, String message) => {
  'description': description,
  'content': {
    _json: {
      'schema': _ref('schemas/Error'),
      'example': {
        'error': {'status': status, 'message': message},
      },
    },
  },
};

/// 429 of the rate-limited sign-in routes.
final _tooManyRequests = <String, Object?>{
  'description':
      'Too many attempts (per IP: login 20 / 15 min, register 10 / hour, '
      'refresh 60 / min). Wait `Retry-After` seconds.',
  'headers': {
    'Retry-After': {
      'description': 'Seconds until the limit resets.',
      'schema': {'type': 'integer'},
    },
  },
  'content': {
    _json: {
      'schema': _ref('schemas/Error'),
      'example': {
        'error': {
          'status': 429,
          'message': 'Too many attempts, try again later',
          'details': {'retryAfter': 840},
        },
      },
    },
  },
};
