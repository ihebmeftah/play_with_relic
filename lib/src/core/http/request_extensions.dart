import 'dart:convert';

import 'package:relic/relic.dart';

import '../exceptions/app_exception.dart';

extension JsonRequest on Request {
  /// Reads the body and decodes it as a JSON object.
  ///
  /// Throws [BadRequestException] on an empty body, invalid JSON, or a JSON
  /// value that is not an object. The body can only be read once.
  Future<Map<String, dynamic>> readJsonObject() async {
    final raw = await readAsString();
    if (raw.trim().isEmpty) {
      throw const BadRequestException('Request body is empty');
    }
    final Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException {
      throw const BadRequestException('Request body is not valid JSON');
    }
    if (decoded is! Map<String, dynamic>) {
      throw const BadRequestException('Request body must be a JSON object');
    }
    return decoded;
  }
}
