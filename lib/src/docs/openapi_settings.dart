part of 'openapi_spec.dart';

// Account settings section of the OpenAPI spec (profile, password, photo,
// signed-in sessions): spread into `paths` and `components.schemas` by
// `buildOpenApiSpec`.

const _settingsScope = 'Any signed-in account (admin or user), on itself.';

const _settingsResponses = {
  '401': {r'$ref': '#/components/responses/Unauthorized'},
};

Map<String, Object?> _accountResponse(String description) => {
  'description': description,
  'content': _jsonContent(_dataEnvelope(_ref('schemas/Account'))),
};

final _settingsPaths = <String, Object?>{
  '/api/v1/auth/me/password': {
    'post': {
      'tags': ['Settings'],
      'operationId': 'changePassword',
      'summary': 'Change my password',
      'description':
          'Checks the current password, stores the new one and signs out '
          'every **other** session of the account (their access tokens get '
          '401, their refresh tokens stop working, their sockets close with '
          '4410). The calling session stays signed in. $_settingsScope',
      'security': _bearer,
      'requestBody': {
        'required': true,
        'content': _jsonContent(_ref('schemas/ChangePasswordRequest')),
      },
      'responses': {
        '204': {'description': 'Changed.'},
        '400': _errorResponse('BadRequest'),
        ..._settingsResponses,
        '422': {
          'description':
              '`currentPassword` is wrong, or `newPassword` is invalid or '
              'the same as the current one.',
          'content': {
            _json: {
              'schema': _ref('schemas/Error'),
              'example': {
                'error': {
                  'status': 422,
                  'message': 'Validation failed',
                  'details': {
                    'currentPassword': 'Current password is incorrect',
                  },
                },
              },
            },
          },
        },
      },
    },
  },
  '/api/v1/auth/me/avatar': {
    'put': {
      'tags': ['Settings'],
      'operationId': 'uploadAvatar',
      'summary': 'Upload my profile photo',
      'description':
          'Replaces the photo (the old file is deleted). The format is '
          'checked from the file\'s bytes, not its name or content type. '
          '$_settingsScope',
      'security': _bearer,
      'requestBody': {
        'required': true,
        'content': {
          'multipart/form-data': {
            'schema': {
              'type': 'object',
              'required': ['file'],
              'properties': {
                'file': {
                  'type': 'string',
                  'format': 'binary',
                  'description': 'PNG, JPEG, WebP or GIF, at most 2 MiB.',
                },
              },
            },
          },
        },
      },
      'responses': {
        '200': _accountResponse('The account, with its new `avatarUrl`.'),
        '400': _errorResponse('BadRequest'),
        ..._settingsResponses,
        '413': _error(413, 'The file is over 2 MiB.', 'File too large.'),
        '415': _error(
          415,
          'Not a multipart/form-data body.',
          'Expected an HTML form request body.',
        ),
        '422': _errorResponse('ValidationFailed'),
      },
    },
    'delete': {
      'tags': ['Settings'],
      'operationId': 'removeAvatar',
      'summary': 'Remove my profile photo',
      'description': 'Fine if there is none. $_settingsScope',
      'security': _bearer,
      'responses': {
        '200': _accountResponse('The account, `avatarUrl` null.'),
        ..._settingsResponses,
      },
    },
  },
  '/api/v1/avatars/{file}': {
    'get': {
      'tags': ['Settings'],
      'operationId': 'getAvatar',
      'summary': 'A profile photo',
      'description':
          'Public: the path comes from an account\'s `avatarUrl`. File '
          'names are random and change on every upload, so responses are '
          'cacheable forever.',
      'parameters': [
        {
          'name': 'file',
          'in': 'path',
          'required': true,
          'schema': {'type': 'string', 'example': '3f9c….png'},
        },
      ],
      'responses': {
        '200': {
          'description': 'The image.',
          'content': {
            'image/*': {
              'schema': {'type': 'string', 'format': 'binary'},
            },
          },
        },
        '404': _error(404, 'No such photo.', 'Avatar not found'),
      },
    },
  },
  '/api/v1/auth/sessions': {
    'get': {
      'tags': ['Settings'],
      'operationId': 'listSessions',
      'summary': 'My signed-in devices',
      'description':
          'Every active session of the account (one per sign-in: browser '
          'or device): the calling one first, then the most recently '
          'active. $_settingsScope',
      'security': _bearer,
      'responses': {
        '200': {
          'description': 'Active sessions.',
          'content': _jsonContent({
            'type': 'object',
            'required': ['data'],
            'properties': {
              'data': {'type': 'array', 'items': _ref('schemas/Session')},
            },
          }),
        },
        ..._settingsResponses,
      },
    },
    'delete': {
      'tags': ['Settings'],
      'operationId': 'revokeOtherSessions',
      'summary': 'Sign out every other device',
      'description':
          'Ends every session except the calling one. $_settingsScope',
      'security': _bearer,
      'responses': {
        '200': {
          'description': 'How many sessions were ended.',
          'content': _jsonContent(
            _dataEnvelope({
              'type': 'object',
              'required': ['revoked'],
              'properties': {
                'revoked': {'type': 'integer', 'example': 2},
              },
            }),
          ),
        },
        ..._settingsResponses,
      },
    },
  },
  '/api/v1/auth/sessions/{id}': {
    'delete': {
      'tags': ['Settings'],
      'operationId': 'revokeSession',
      'summary': 'Sign out one device',
      'description':
          'Force logout: that device\'s access token gets 401 on its next '
          'request, its refresh token stops working, and its realtime '
          'socket gets `{"type": "sessionRevoked"}` then closes with '
          '**4410**. $_settingsScope',
      'security': _bearer,
      'parameters': [_idParameter],
      'responses': {
        '204': {'description': 'Signed out.'},
        '400': _error(
          400,
          'The calling session (use `POST /auth/logout`).',
          'Use sign out to end the current session',
        ),
        ..._settingsResponses,
        '404': _error(
          404,
          'Not one of the caller\'s active sessions.',
          'Session 7 not found',
        ),
      },
    },
  },
};

final _settingsSchemas = <String, Object?>{
  'UpdateProfileRequest': {
    'type': 'object',
    'minProperties': 1,
    'description': 'At least one key. Unknown keys are ignored.',
    'properties': {
      'name': {
        'type': 'string',
        'maxLength': 100,
        'description': 'Not blank; surrounding whitespace is trimmed.',
        'example': 'Ada Lovelace',
      },
      'email': {
        'type': 'string',
        'format': 'email',
        'maxLength': 254,
        'description':
            'Lowercased. Unique across admins and users (409 otherwise).',
        'example': 'ada@x.io',
      },
    },
  },
  'ChangePasswordRequest': {
    'type': 'object',
    'required': ['currentPassword', 'newPassword'],
    'properties': {
      'currentPassword': {
        'type': 'string',
        'format': 'password',
        'maxLength': 72,
      },
      'newPassword': _password,
    },
  },
  'Session': {
    'type': 'object',
    'description': 'One signed-in browser or device.',
    'required': [
      'id',
      'current',
      'online',
      'device',
      'ipAddress',
      'location',
      'createdAt',
      'lastActiveAt',
    ],
    'properties': {
      'id': {'type': 'integer', 'format': 'int64', 'example': 12},
      'current': {
        'type': 'boolean',
        'description': 'The session making this request.',
      },
      'online': {
        'type': 'boolean',
        'description': 'Has the realtime socket open right now.',
      },
      'device': {
        'type': 'object',
        'description':
            'Parsed from the user agent (display only: easy to fake).',
        'required': ['label', 'browser', 'os', 'type'],
        'properties': {
          'label': {'type': 'string', 'example': 'Chrome on macOS'},
          'browser': {
            'type': ['string', 'null'],
            'example': 'Chrome',
          },
          'os': {
            'type': ['string', 'null'],
            'example': 'macOS',
          },
          'type': {
            'type': 'string',
            'enum': ['desktop', 'mobile', 'tablet', 'unknown'],
          },
        },
      },
      'ipAddress': {
        'type': ['string', 'null'],
        'description': 'Of the latest sign-in or refresh.',
        'example': '203.0.113.7',
      },
      'location': {
        'type': ['string', 'null'],
        'description':
            '"City, Country" from the IP (when `GEOIP_LOOKUP` is on), '
            '"Local network" for private IPs, null when unknown.',
        'example': 'Paris, France',
      },
      'createdAt': {'type': 'string', 'format': 'date-time'},
      'lastActiveAt': {
        'type': 'string',
        'format': 'date-time',
        'description': 'Last request (to the minute) or refresh.',
      },
    },
  },
};
