import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/network/api_response.dart';
import 'package:taskflow/features/auth/models/auth_requests.dart';
import 'package:taskflow/features/auth/models/auth_token.dart';
import 'package:taskflow/features/auth/models/user.dart';

/// Fixtures copied from real Relic API responses (see the Swagger UI at `/docs`).
void main() {
  const loginJson = {
    'data': {
      'accessToken': 'eyJ...',
      'tokenType': 'Bearer',
      'expiresIn': 3600,
      'user': {
        'id': 1,
        'name': 'Admin',
        'email': 'admin@example.com',
        'role': 'admin',
        'createdAt': '2026-12-21T09:01:50.761545Z',
        'updatedAt': null,
      },
    },
  };

  test('parses POST /auth/login', () {
    final res = ApiResponse.fromJson(
      loginJson,
      (j) => AuthToken.fromJson(j! as Map<String, dynamic>),
    );
    expect(res.data.accessToken, 'eyJ...');
    expect(res.data.expiresIn, 3600);
    expect(res.data.refreshToken, isNull);
    expect(res.data.user.role, UserRole.admin);
    expect(res.data.user.createdAt.isUtc, isTrue);
    expect(res.data.user.updatedAt, isNull);
  });

  test('unknown roles do not crash parsing', () {
    final user = User.fromJson({
      'id': 2,
      'name': 'Grace Hopper',
      'email': 'g@x.io',
      'role': 'owner',
      'createdAt': '2026-12-21T09:01:50Z',
    });
    expect(user.role, UserRole.unknown);
    expect(user.initials, 'GH');
    expect(user.firstName, 'Grace');
  });

  test('request bodies use the API keys and trim form input', () {
    final login = LoginRequest.fromForm({
      'email': '  ada@x.io ',
      'password': ' pw ',
    });
    expect(login.toJson(), {'email': 'ada@x.io', 'password': ' pw '});

    final register = RegisterRequest.fromForm({
      'name': ' Ada ',
      'email': 'ada@x.io',
      'password': 'secret-pass',
      'confirmPassword': 'secret-pass', // UI-only, not sent
    });
    expect(register.toJson(), {
      'name': 'Ada',
      'email': 'ada@x.io',
      'password': 'secret-pass',
    });
  });
}
