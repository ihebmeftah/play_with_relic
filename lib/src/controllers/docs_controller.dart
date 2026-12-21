import 'package:relic/relic.dart';

import '../core/http/json_response.dart';
import '../docs/openapi_spec.dart';

/// Serves the OpenAPI document and a Swagger UI page that renders it.
class DocsController {
  DocsController({String specPath = '/openapi.json'})
    : _html = _swaggerUiHtml(specPath),
      _spec = buildOpenApiSpec();

  final String _html;
  final Map<String, Object?> _spec;

  /// GET /openapi.json — the raw spec (not wrapped in `data`).
  Response spec(Request req) => JsonResponse.ok(_spec);

  /// GET /docs — Swagger UI (assets loaded from the jsDelivr CDN).
  Response ui(Request req) =>
      Response.ok(body: Body.fromString(_html, mimeType: MimeType.html));
}

const _swaggerUiVersion = '5.17.14';
const _cdn = 'https://cdn.jsdelivr.net/npm/swagger-ui-dist@$_swaggerUiVersion';

String _swaggerUiHtml(String specPath) =>
    '''
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <title>play_with_relic API docs</title>
  <link rel="stylesheet" href="$_cdn/swagger-ui.css" />
</head>
<body>
  <div id="swagger-ui"></div>
  <script src="$_cdn/swagger-ui-bundle.js" crossorigin></script>
  <script>
    window.ui = SwaggerUIBundle({
      url: '$specPath',
      dom_id: '#swagger-ui',
      deepLinking: true,
      persistAuthorization: true,
    });
  </script>
</body>
</html>
''';
