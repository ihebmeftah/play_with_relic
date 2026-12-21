import 'package:relic/relic.dart';

/// Shared typed path parameters. Declare once, reuse across routes.
const idParam = IntPathParam(#id);

/// `?departmentId=` filter on `GET /users`.
const departmentIdQueryParam = IntQueryParam('departmentId');

/// `?projectId=` filter on `GET /tasks`.
const projectIdQueryParam = IntQueryParam('projectId');

/// `?assigneeId=` filter on `GET /tasks`.
const assigneeIdQueryParam = IntQueryParam('assigneeId');
