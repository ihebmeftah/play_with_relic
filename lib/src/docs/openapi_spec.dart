/// OpenAPI 3.1 description of the HTTP API, served at `GET /openapi.json`
/// and rendered by Swagger UI at `GET /docs`.
///
/// Hand-written: when you add or change an endpoint, update this file too
/// (the integration test in `test/integration/docs_api_test.dart` checks
/// that every documented path exists).
library;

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
  'description': 'User id (integer; a non-integer value returns 400).',
  'schema': {'type': 'integer', 'format': 'int64', 'minimum': 1},
};

/// Any logged-in user (`Authorization: Bearer <token>`).
const _bearer = [
  {'BearerAuth': <String>[]},
];

const _adminOnly = 'Requires an **admin** token (403 otherwise).';

Map<String, Object?> _updateOperation(String method) => {
  'tags': ['Users'],
  'operationId': '${method}User',
  'summary': method == 'put' ? 'Update a user (PUT)' : 'Update a user (PATCH)',
  'description':
      'Partial update: PUT and PATCH behave the same. '
      'Send at least one of `name`, `email`, `password`, `role`. '
      '$_adminOnly Demoting the last admin returns 409.',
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
        'paste the `accessToken`. Every `/api/v1` route except login needs '
        'that bearer token; reads work for any user, writes need an admin.',
  },
  // Relative server: "Try it out" targets whatever host serves the docs.
  'servers': [
    {'url': '/'},
  ],
  'tags': [
    {'name': 'Health', 'description': 'Liveness and database status.'},
    {'name': 'Auth', 'description': 'Login and the current user.'},
    {'name': 'Users', 'description': 'User CRUD.'},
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
        'description': 'Public. Returns a bearer token for the other routes.',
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
          '401': _error(
            401,
            'Wrong email or password.',
            'Invalid email or password',
          ),
          '422': _errorResponse('ValidationFailed'),
        },
      },
    },
    '/api/v1/auth/me': {
      'get': {
        'tags': ['Auth'],
        'operationId': 'me',
        'summary': 'Current user',
        'security': _bearer,
        'responses': {
          '200': {
            'description': 'The user behind the token.',
            'content': _jsonContent(_dataEnvelope(_ref('schemas/User'))),
          },
          '401': _errorResponse('Unauthorized'),
        },
      },
    },
    '/api/v1/auth/register': {
      'post': {
        'tags': ['Auth'],
        'operationId': 'register',
        'summary': 'Register an account',
        'description':
            'Public. Creates an **admin** account and returns a bearer '
            'token for it, like `POST /api/v1/auth/login`.',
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
          '409': _errorResponse('Conflict'),
          '422': _errorResponse('ValidationFailed'),
        },
      },
    },
    '/api/v1/users': {
      'get': {
        'tags': ['Users'],
        'operationId': 'listUsers',
        'summary': 'List users',
        'description': 'All users, ordered by id ascending.',
        'security': _bearer,
        'responses': {
          '200': {
            'description': 'The users.',
            'content': _jsonContent(
              _dataEnvelope({'type': 'array', 'items': _ref('schemas/User')}),
            ),
          },
          '401': _errorResponse('Unauthorized'),
        },
      },
      'post': {
        'tags': ['Users'],
        'operationId': 'createUser',
        'summary': 'Create a user',
        'description': _adminOnly,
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
        'security': _bearer,
        'responses': {
          '200': {
            'description': 'The user.',
            'content': _jsonContent(_dataEnvelope(_ref('schemas/User'))),
          },
          '400': _errorResponse('BadRequest'),
          '401': _errorResponse('Unauthorized'),
          '404': _errorResponse('NotFound'),
        },
      },
      'put': _updateOperation('put'),
      'patch': _updateOperation('patch'),
      'delete': {
        'tags': ['Users'],
        'operationId': 'deleteUser',
        'summary': 'Delete a user',
        'description': '$_adminOnly Deleting the last admin returns 409.',
        'security': _bearer,
        'responses': {
          '204': {'description': 'Deleted. No body.'},
          '400': _errorResponse('BadRequest'),
          '401': _errorResponse('Unauthorized'),
          '403': _errorResponse('Forbidden'),
          '404': _errorResponse('NotFound'),
          '409': _errorResponse('Conflict'),
        },
      },
    },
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
      'User': {
        'type': 'object',
        'required': ['id', 'name', 'email', 'role', 'createdAt', 'updatedAt'],
        'properties': {
          'id': {'type': 'integer', 'format': 'int64', 'example': 1},
          'name': {'type': 'string', 'example': 'Ada'},
          'email': {'type': 'string', 'format': 'email', 'example': 'ada@x.io'},
          'role': _ref('schemas/Role'),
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
          'role': {
            ..._ref('schemas/Role'),
            'description': 'Optional, defaults to `user`.',
          },
        },
      },
      'UpdateUserRequest': {
        'type': 'object',
        'minProperties': 1,
        'description':
            'At least one field. Unknown keys are ignored. '
            'Sending `password` replaces it.',
        'properties': {
          'name': {'type': 'string', 'maxLength': 100, 'example': 'Ada L.'},
          'email': {
            'type': 'string',
            'format': 'email',
            'maxLength': 254,
            'example': 'ada.l@x.io',
          },
          'password': _password,
          'role': _ref('schemas/Role'),
        },
      },
      'Role': {
        'type': 'string',
        'enum': ['user', 'admin'],
        'description': '`user` can read; `admin` can also write.',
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
      'AuthToken': {
        'type': 'object',
        'required': ['accessToken', 'tokenType', 'expiresIn', 'user'],
        'properties': {
          'accessToken': {'type': 'string', 'description': 'A JWT.'},
          'tokenType': {'type': 'string', 'const': 'Bearer'},
          'expiresIn': {
            'type': 'integer',
            'description': 'Seconds until the token expires.',
            'example': 3600,
          },
          'user': _ref('schemas/User'),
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
