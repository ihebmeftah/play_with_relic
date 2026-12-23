import 'package:acanthis/acanthis.dart';

/// Most attachments one request may add (or remove).
const maxAttachmentsPerRequest = 20;

/// A list of attachment ids (`attachmentIds`, `addAttachmentIds`, ...).
final attachmentIdsSchema = number().integer().positive().list().max(
  maxAttachmentsPerRequest,
  message: 'At most $maxAttachmentsPerRequest files at once',
);
