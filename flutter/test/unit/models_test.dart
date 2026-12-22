import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/network/api_response.dart';
import 'package:taskflow/features/auth/models/auth_requests.dart';
import 'package:taskflow/features/auth/models/auth_token.dart';
import 'package:taskflow/features/auth/models/permission.dart';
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

  test('account permissions: parsed, unknown keys ignored, admin can all', () {
    final member = User.fromJson({
      'id': 2,
      'name': 'Bob',
      'email': 'b@x.io',
      'role': 'user',
      'adminId': 1,
      'createdAt': '2026-12-21T09:01:50Z',
      'permissions': ['inbox', 'tasks.update', 'future.thing'],
    });
    expect(member.can(Permission.inbox), isTrue);
    expect(member.can(Permission.tasksUpdate), isTrue);
    expect(member.can(Permission.tasksDelete), isFalse);
    expect(member.canSeeTeam, isFalse);
    expect(member.canPickPeople, isTrue); // tasks.update needs the picker
    expect(Permission.parseAll(member.permissions), {
      Permission.inbox,
      Permission.tasksUpdate,
    });

    final old = User.fromJson({
      'id': 3,
      'name': 'Cy',
      'email': 'c@x.io',
      'role': 'user',
      'createdAt': '2026-12-21T09:01:50Z',
    });
    expect(old.permissions, isEmpty); // older API: no key

    final admin = User.fromJson({
      'id': 1,
      'name': 'Ada',
      'email': 'a@x.io',
      'role': 'admin',
      'createdAt': '2026-12-21T09:01:50Z',
    });
    expect(Permission.values.every(admin.can), isTrue);
    expect(admin.accessKey, 'admin');
    expect(
      member.accessKey,
      User.fromJson({
        ...member.toJson(),
        'permissions': ['tasks.update', 'future.thing', 'inbox'],
      }).accessKey,
    );
  });

  test('Permission.keysOf keeps declaration order', () {
    expect(Permission.keysOf({Permission.inbox, Permission.projectsViewAll}), [
      'projects.viewAll',
      'inbox',
    ]);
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
