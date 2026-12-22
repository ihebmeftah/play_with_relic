import 'package:acanthis/acanthis.dart';

/// Longest message body, in characters.
const maxMessageLength = 4000;

/// `POST .../messages`: `body` is trimmed and may not be blank.
final sendMessageSchema = object({
  'body': string()
      .max(maxMessageLength)
      .refine(
        onCheck: (v) => v.trim().isNotEmpty,
        error: 'Message must not be blank',
        name: 'notBlank',
      )
      .transform((v) => v.trim()),
});
