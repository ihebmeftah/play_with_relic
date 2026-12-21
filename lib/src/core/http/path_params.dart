import 'package:relic/relic.dart';

/// Shared typed path parameters. Declare once, reuse across routes.
const idParam = IntPathParam(#id);

/// `?departmentId=` filter on `GET /users`.
const departmentIdQueryParam = IntQueryParam('departmentId');
