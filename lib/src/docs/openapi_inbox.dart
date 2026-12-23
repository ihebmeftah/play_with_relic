part of 'openapi_spec.dart';

// Inbox section of the OpenAPI spec: spread into `paths` and
// `components.schemas` by `buildOpenApiSpec`.

const _inboxScope =
    'Any signed-in admin, or a user with the `inbox` permission (403 '
    'otherwise). Contacts are the caller\'s workspace: its admin and that '
    'admin\'s users. Anyone else, or the caller themselves, is 404. Users '
    'without `inbox` are listed (presence, past messages) with '
    '`canMessage` false.';

const _threadParameters = [
  {
    'name': 'role',
    'in': 'path',
    'required': true,
    'description': 'The contact\'s role (ids repeat across roles).',
    'schema': {
      'type': 'string',
      'enum': ['admin', 'user'],
    },
  },
  {
    'name': 'contactId',
    'in': 'path',
    'required': true,
    'schema': {'type': 'integer', 'format': 'int64', 'minimum': 1},
  },
];

const _inboxResponses = {
  '400': {r'$ref': '#/components/responses/BadRequest'},
  '401': {r'$ref': '#/components/responses/Unauthorized'},
};

final _inboxPaths = <String, Object?>{
  '/api/v1/inbox/conversations': {
    'get': {
      'tags': ['Inbox'],
      'operationId': 'listConversations',
      'summary': 'My conversations',
      'description':
          'One row per contact, with the last message exchanged and how '
          'many of their messages the caller hasn\'t seen. Most recent '
          'conversation first, then contacts never messaged, by name. '
          '$_inboxScope',
      'security': _bearer,
      'responses': {
        '200': {
          'description': 'Every contact.',
          'content': _jsonContent({
            'type': 'object',
            'required': ['data'],
            'properties': {
              'data': {'type': 'array', 'items': _ref('schemas/Conversation')},
            },
          }),
        },
        ..._inboxResponses,
      },
    },
  },
  '/api/v1/inbox/unread-count': {
    'get': {
      'tags': ['Inbox'],
      'operationId': 'getUnreadCount',
      'summary': 'Unread messages (badge)',
      'description':
          'How many messages sent to the caller are not seen yet. '
          '$_inboxScope',
      'security': _bearer,
      'responses': {
        '200': {
          'description': 'The count.',
          'content': _jsonContent(
            _dataEnvelope({
              'type': 'object',
              'required': ['count'],
              'properties': {
                'count': {'type': 'integer', 'example': 3},
              },
            }),
          ),
        },
        ..._inboxResponses,
      },
    },
  },
  '/api/v1/inbox/conversations/{role}/{contactId}/messages': {
    'parameters': _threadParameters,
    'get': {
      'tags': ['Inbox'],
      'operationId': 'listMessages',
      'summary': 'Messages with a contact',
      'description':
          'Oldest first: the newest `limit` messages, or those older than '
          '`beforeId` (load more upwards). `meta.hasMore` says whether older '
          'ones exist. $_inboxScope',
      'security': _bearer,
      'parameters': [
        _queryInt('beforeId', 'Only messages older than this id.', minimum: 1),
        _queryInt(
          'limit',
          'Messages per page.',
          minimum: 1,
          maximum: 100,
          defaultValue: 50,
        ),
      ],
      'responses': {
        '200': {
          'description': 'One page of the conversation.',
          'content': _jsonContent({
            'type': 'object',
            'required': ['data', 'meta'],
            'properties': {
              'data': {'type': 'array', 'items': _ref('schemas/Message')},
              'meta': {
                'type': 'object',
                'required': ['hasMore'],
                'properties': {
                  'hasMore': {'type': 'boolean'},
                },
              },
            },
          }),
        },
        ..._inboxResponses,
        '404': _errorResponse('NotFound'),
        '422': _errorResponse('ValidationFailed'),
      },
    },
    'post': {
      'tags': ['Inbox'],
      'operationId': 'sendMessage',
      'summary': 'Send a message',
      'description':
          'Also pushed over the WebSocket to the recipient and to the '
          'sender\'s other tabs (`{"type": "message"}`). A deactivated '
          'contact, or one without the `inbox` permission, can\'t be '
          'messaged (409). Files and voice recordings: upload them first '
          '(`POST /attachments`), then send their ids. $_inboxScope',
      'security': _bearer,
      'requestBody': {
        'required': true,
        'content': _jsonContent({
          'type': 'object',
          'description': '`body`, `attachmentIds` or both.',
          'properties': {
            'body': {
              'type': 'string',
              'maxLength': 4000,
              'description': 'Trimmed; may be blank only with attachments.',
              'example': 'Can you review the brief today?',
            },
            'attachmentIds': _attachmentIds('Your staged uploads to send.'),
          },
        }),
      },
      'responses': {
        '201': {
          'description': 'The message.',
          'content': _jsonContent(_dataEnvelope(_ref('schemas/Message'))),
        },
        ..._inboxResponses,
        '404': _errorResponse('NotFound'),
        '409': _errorResponse('Conflict'),
        '422': _errorResponse('ValidationFailed'),
      },
    },
  },
  '/api/v1/inbox/conversations/{role}/{contactId}/read': {
    'parameters': _threadParameters,
    'post': {
      'tags': ['Inbox'],
      'operationId': 'markConversationRead',
      'summary': 'Mark a conversation as seen',
      'description':
          'Sets `readAt` on every unseen message the contact sent to the '
          'caller. If any changed, the contact gets a "seen" receipt over '
          'the WebSocket (`{"type": "read"}`). No body. $_inboxScope',
      'security': _bearer,
      'responses': {
        '200': {
          'description': 'The ids now marked seen (possibly none).',
          'content': _jsonContent(
            _dataEnvelope({
              'type': 'object',
              'required': ['messageIds', 'readAt'],
              'properties': {
                'messageIds': {
                  'type': 'array',
                  'items': {'type': 'integer', 'format': 'int64'},
                },
                'readAt': {'type': 'string', 'format': 'date-time'},
              },
            }),
          ),
        },
        ..._inboxResponses,
        '404': _errorResponse('NotFound'),
      },
    },
  },
  '/api/v1/inbox/messages/{id}': {
    'parameters': [_idParameter],
    'delete': {
      'tags': ['Inbox'],
      'operationId': 'deleteMessage',
      'summary': 'Delete one of my messages',
      'description':
          'For both sides. The message stays in the conversation as a '
          'marker: `deletedAt` set, empty `body`, no `attachments` (also '
          'pushed as `{"type": "messageDeleted"}`). Deleting it again '
          'changes nothing. 403 for a message you received, 404 for any '
          'other.',
      'security': _bearer,
      'responses': {
        '200': {
          'description': 'The deleted marker.',
          'content': _jsonContent(_dataEnvelope(_ref('schemas/Message'))),
        },
        ..._inboxResponses,
        '403': _errorResponse('Forbidden'),
        '404': _errorResponse('NotFound'),
      },
    },
  },
  '/api/v1/inbox/ws': {
    'get': {
      'tags': ['Inbox'],
      'operationId': 'inboxSocket',
      'summary': 'Realtime socket (WebSocket)',
      'description':
          'WebSocket upgrade (any origin). Not usable from Swagger UI. '
          'An account is **online** while it has an open, authenticated '
          'socket.\n\n'
          '1. Send `{"type": "auth", "token": "<accessToken>"}` within 10 s '
          '→ `{"type": "ready", "data": {role, id}}`. A missing, invalid or '
          'expired token closes the socket with code **4401**: refresh the '
          'token and reconnect. The server re-checks the token every 30 s. '
          'A deactivated user is closed with **4403**: sign out, don\'t '
          'reconnect. A token whose session was ended (signed out from '
          'another device, password changed) is closed with **4410**: '
          'sign out, don\'t reconnect.\n'
          '2. Server pushes `{"type": "message", "data": <Message>}`, '
          '`{"type": "messageDeleted", "data": <Message>}`, '
          '`{"type": "read", "data": {reader, sender, messageIds, readAt}}`, '
          '`{"type": "presence", "data": {account, online, lastSeenAt}}` (to '
          'the workspace; `lastSeenAt` for users only) and '
          '`{"type": "deactivated"}` followed by close 4403, '
          '`{"type": "sessions", "data": {reason, device, location}}` (the '
          'account\'s session list changed: `created` = new sign-in on '
          'another device, `revoked` = one ended) and '
          '`{"type": "sessionRevoked"}` followed by close 4410, and '
          '`{"type": "account"}` (the admin changed this user\'s account, '
          'e.g. permissions: reload `GET /auth/me`).\n'
          '3. `{"type": "ping"}` → `{"type": "pong"}`.',
      'responses': {
        '101': {'description': 'Switching protocols.'},
      },
    },
  },
};

const _accountRefSchema = {
  'type': 'object',
  'required': ['role', 'id'],
  'properties': {
    'role': {
      'type': 'string',
      'enum': ['admin', 'user'],
    },
    'id': {'type': 'integer', 'format': 'int64'},
  },
};

final _inboxSchemas = <String, Object?>{
  'Message': {
    'type': 'object',
    'required': ['id', 'sender', 'recipient', 'body', 'createdAt', 'readAt'],
    'properties': {
      'id': {'type': 'integer', 'format': 'int64', 'example': 42},
      'sender': _accountRefSchema,
      'recipient': _accountRefSchema,
      'body': {'type': 'string', 'example': 'Can you review the brief?'},
      'createdAt': {'type': 'string', 'format': 'date-time'},
      'readAt': {
        'type': ['string', 'null'],
        'format': 'date-time',
        'description': 'When the recipient saw it; `null` = not seen.',
      },
      'deletedAt': {
        'type': ['string', 'null'],
        'format': 'date-time',
        'description':
            'When its sender deleted it: `body` is then empty and '
            '`attachments` too.',
      },
      'attachments': _attachmentList,
    },
  },
  'Conversation': {
    'type': 'object',
    'required': ['contact', 'lastMessage', 'unreadCount'],
    'properties': {
      'contact': {
        'type': 'object',
        'required': ['role', 'id', 'name', 'email'],
        'properties': {
          ...(_accountRefSchema['properties']! as Map<String, Object?>),
          'name': {'type': 'string', 'example': 'Ada Lovelace'},
          'email': {'type': 'string', 'format': 'email'},
          'online': {'type': 'boolean', 'description': 'Connected right now.'},
          'lastSeenAt': {
            'type': ['string', 'null'],
            'format': 'date-time',
            'description': 'Users only: last time connected; `null` = never.',
          },
          'isActive': {
            'type': 'boolean',
            'description': '`false` = deactivated user: can\'t be messaged.',
          },
          'canMessage': {
            'type': 'boolean',
            'description':
                '`false` = deactivated, or without the `inbox` permission: '
                'sending is 409.',
          },
          'avatarUrl': {
            'type': ['string', 'null'],
            'description':
                'Profile photo path, relative to the API base. Null = none.',
          },
        },
      },
      'lastMessage': {
        'oneOf': [
          _ref('schemas/Message'),
          {'type': 'null'},
        ],
      },
      'unreadCount': {'type': 'integer', 'example': 2},
    },
  },
};
