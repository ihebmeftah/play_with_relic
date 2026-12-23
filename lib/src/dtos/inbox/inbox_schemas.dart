import 'package:acanthis/acanthis.dart';

import '../attachment/attachment_schemas.dart';

/// Longest message body, in characters.
const maxMessageLength = 4000;

/// `POST .../messages`: `body` is trimmed, and may be blank only with at
/// least one attachment.
final sendMessageSchema =
    object({
          'body': string().max(maxMessageLength).transform((v) => v.trim()),
          'attachmentIds': attachmentIdsSchema,
        })
        .optionals(['body', 'attachmentIds'])
        .refine(
          onCheck: (m) =>
              (m['body'] as String? ?? '').trim().isNotEmpty ||
              (m['attachmentIds'] as List? ?? const []).isNotEmpty,
          error: 'Message must not be blank',
          name: 'notBlank',
        );
