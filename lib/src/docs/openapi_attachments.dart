part of 'openapi_spec.dart';

// Attachments section of the OpenAPI spec: spread into `paths` and
// `components.schemas` by `buildOpenApiSpec`.

const _attachmentIdParameter = {
  'name': 'attachmentId',
  'in': 'path',
  'required': true,
  'schema': {'type': 'integer', 'format': 'int64', 'minimum': 1},
};

/// `attachmentIds`-like request property.
Map<String, Object?> _attachmentIds(String description) => {
  'type': 'array',
  'maxItems': 20,
  'items': {'type': 'integer', 'format': 'int64', 'minimum': 1},
  'description': description,
};

/// Properties shared by the update bodies of projects and tasks.
final _attachmentChanges = <String, Object?>{
  'addAttachmentIds': _attachmentIds(
    'Your staged uploads (`POST /attachments`) to attach.',
  ),
  'removeAttachmentIds': _attachmentIds('Its attachments to delete.'),
};

final _attachmentList = <String, Object?>{
  'type': 'array',
  'items': _ref('schemas/Attachment'),
};

/// `GET .../attachments/{attachmentId}` of a project, task or message.
Map<String, Object?> _downloadPath(String tag, String of, String access) => {
  'parameters': [_idParameter, _attachmentIdParameter],
  'get': {
    'tags': [tag],
    'operationId': 'download${of}Attachment',
    'summary': 'Download a file of a ${of.toLowerCase()}',
    'description':
        'The bytes, always as a download (`Content-Disposition: '
        'attachment`). $access',
    'security': _bearer,
    'responses': {
      '200': {
        'description': 'The file.',
        'content': {
          '*/*': {
            'schema': {'type': 'string', 'format': 'binary'},
          },
        },
      },
      '400': _errorResponse('BadRequest'),
      '401': _errorResponse('Unauthorized'),
      '404': _errorResponse('NotFound'),
    },
  },
};

final _attachmentPaths = <String, Object?>{
  '/api/v1/attachments': {
    'post': {
      'tags': ['Attachments'],
      'operationId': 'uploadAttachment',
      'summary': 'Upload a file or voice recording',
      'description':
          'Step 1 of 2. The upload is *staged*: only you can use it, by '
          'sending its id when you create (`attachmentIds`) or update '
          '(`addAttachmentIds`) a project or task, or send a message '
          '(`attachmentIds`). Staged files not attached within a day are '
          'deleted. Any signed-in account.',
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
                  'description': 'Any type, at most 25 MiB.',
                },
                'kind': {
                  'type': 'string',
                  'enum': ['file', 'voice'],
                  'default': 'file',
                  'description':
                      '`voice` must be audio (WebM, Ogg, MP4, WAV or MP3, '
                      'checked from its bytes).',
                },
                'durationMs': {
                  'type': 'integer',
                  'minimum': 0,
                  'description': 'Voice only: its length.',
                },
              },
            },
          },
        },
      },
      'responses': {
        '201': {
          'description': 'The staged attachment (`url` null).',
          'content': _jsonContent(_dataEnvelope(_ref('schemas/Attachment'))),
        },
        '400': _errorResponse('BadRequest'),
        '401': _errorResponse('Unauthorized'),
        '413': _error(413, 'The file is over 25 MiB.', 'File too large.'),
        '415': _error(
          415,
          'Not a multipart/form-data body.',
          'Expected an HTML form request body.',
        ),
        '422': _errorResponse('ValidationFailed'),
      },
    },
  },
  '/api/v1/attachments/{id}': {
    'parameters': [_idParameter],
    'delete': {
      'tags': ['Attachments'],
      'operationId': 'discardAttachment',
      'summary': 'Discard a staged upload',
      'description':
          'Only your own, and only while not attached (404 otherwise).',
      'security': _bearer,
      'responses': {
        '204': {'description': 'Deleted. No body.'},
        '400': _errorResponse('BadRequest'),
        '401': _errorResponse('Unauthorized'),
        '404': _errorResponse('NotFound'),
      },
    },
  },
  '/api/v1/projects/{id}/attachments/{attachmentId}': _downloadPath(
    'Projects',
    'Project',
    'Whoever can see the project.',
  ),
  '/api/v1/tasks/{id}/attachments/{attachmentId}': _downloadPath(
    'Tasks',
    'Task',
    'Whoever can see the task.',
  ),
  '/api/v1/inbox/messages/{id}/attachments/{attachmentId}': _downloadPath(
    'Inbox',
    'Message',
    'Its sender and recipient only; 404 once the message is deleted, 403 '
        'without the `inbox` permission.',
  ),
};

final _attachmentSchemas = <String, Object?>{
  'Attachment': {
    'type': 'object',
    'required': ['id', 'kind', 'fileName', 'contentType', 'size', 'createdAt'],
    'properties': {
      'id': {'type': 'integer', 'format': 'int64', 'example': 31},
      'kind': {
        'type': 'string',
        'enum': ['file', 'voice'],
      },
      'fileName': {'type': 'string', 'example': 'brief.pdf'},
      'contentType': {'type': 'string', 'example': 'application/pdf'},
      'size': {'type': 'integer', 'description': 'Bytes.', 'example': 48213},
      'durationMs': {
        'type': ['integer', 'null'],
        'description': 'Voice only: its length.',
      },
      'url': {
        'type': ['string', 'null'],
        'description':
            'Download path, relative to the API base; needs the bearer '
            'token. `null` while staged.',
        'example': '/api/v1/tasks/12/attachments/31',
      },
      'createdAt': {'type': 'string', 'format': 'date-time'},
    },
  },
};
