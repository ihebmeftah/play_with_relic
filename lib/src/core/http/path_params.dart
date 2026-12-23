import 'package:relic/relic.dart';

/// Shared typed path parameters. Declare once, reuse across routes.
const idParam = IntPathParam(#id);

/// `:attachmentId` of a project, task or message.
const attachmentIdParam = IntPathParam(#attachmentId);

/// `?departmentId=` filter on `GET /users`.
const departmentIdQueryParam = IntQueryParam('departmentId');

/// `?projectId=` filter on `GET /tasks`.
const projectIdQueryParam = IntQueryParam('projectId');

/// `?assigneeId=` filter on `GET /tasks`.
const assigneeIdQueryParam = IntQueryParam('assigneeId');

/// `:contactId` of the inbox conversation routes (with `:role`).
const contactIdParam = IntPathParam(#contactId);

/// `?beforeId=` cursor of a conversation's messages.
const beforeIdQueryParam = IntQueryParam('beforeId');

/// `?limit=` page size of a conversation's messages.
const limitQueryParam = IntQueryParam('limit');
