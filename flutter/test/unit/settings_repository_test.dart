import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/network/api_exception.dart';
import 'package:taskflow/core/network/api_response.dart';
import 'package:taskflow/features/auth/models/user.dart';
import 'package:taskflow/features/settings/data/settings_repository.dart';
import 'package:taskflow/features/settings/models/session.dart';
import 'package:taskflow/features/settings/models/settings_requests.dart';

import '../support/fakes.dart';

DioException _error(int status, Map<String, Object?> details) {
  final o = RequestOptions(path: '/api/v1/auth/me/password');
  return DioException.badResponse(
    statusCode: status,
    requestOptions: o,
    response: Response<Object?>(
      requestOptions: o,
      statusCode: status,
      data: {
        'error': {
          'status': status,
          'message': 'Validation failed',
          'details': details,
        },
      },
    ),
  );
}

void main() {
  late FakeSettingsApi api;
  late SettingsRepository repo;

  setUp(() {
    api = FakeSettingsApi();
    repo = SettingsRepository(api);
  });

  test('updateProfile sends name + email, returns the account', () async {
    late ProfileRequest sent;
    api.onUpdateProfile = (body) async {
      sent = body;
      return ApiResponse(data: testUser);
    };
    final user = await repo.updateProfile(
      ProfileRequest.fromForm({'name': '  Ada  ', 'email': ' a@x.io '}),
    );
    expect(sent.toJson(), {'name': 'Ada', 'email': 'a@x.io'});
    expect(user.id, testUser.id);
  });

  test('wrong current password → 422 field error', () async {
    api.onChangePassword = (_) async =>
        throw _error(422, {'currentPassword': 'Current password is incorrect'});
    await expectLater(
      repo.changePassword(
        const ChangePasswordRequest(
          currentPassword: 'nope',
          newPassword: 'new-pass-123',
        ),
      ),
      throwsA(
        isA<ApiException>()
            .having((e) => e.kind, 'kind', ApiErrorKind.validation)
            .having(
              (e) => e.fieldErrors['currentPassword'],
              'currentPassword',
              'Current password is incorrect',
            ),
      ),
    );
  });

  test('uploadAvatar sends one file part with its content type', () async {
    late MultipartFile sent;
    api.onUploadAvatar = (file) async {
      sent = file;
      return ApiResponse(
        data: User.fromJson({
          ...testUser.toJson(),
          'avatarUrl': '/api/v1/avatars/admin-1-abc.png',
        }),
      );
    };
    final user = await repo.uploadAvatar(
      PickedImage(name: 'me.PNG', bytes: Uint8List.fromList([1, 2, 3])),
    );
    expect(sent.filename, 'me.PNG');
    expect(sent.contentType?.mimeType, 'image/png');
    expect(sent.length, 3);
    expect(
      user.avatarUri('http://localhost:8080/').toString(),
      'http://localhost:8080/api/v1/avatars/admin-1-abc.png',
    );
  });

  test(
    'uploadAvatar refuses a bad type or a big file without a request',
    () async {
      api.onUploadAvatar = (_) async => fail('must not upload');
      await expectLater(
        repo.uploadAvatar(
          PickedImage(name: 'notes.pdf', bytes: Uint8List.fromList([1])),
        ),
        throwsA(
          isA<ApiException>().having(
            (e) => e.fieldErrors['file'],
            'file',
            contains('PNG'),
          ),
        ),
      );
      await expectLater(
        repo.uploadAvatar(
          PickedImage(
            name: 'big.jpg',
            bytes: Uint8List(0),
            size: PickedImage.maxBytes + 1,
          ),
        ),
        throwsA(
          isA<ApiException>().having(
            (e) => e.message,
            'message',
            contains('2 MB'),
          ),
        ),
      );
    },
  );

  test('sessions parse device, location and flags', () async {
    api.onSessions = () async => ApiResponse(
      data: [
        Session.fromJson({
          'id': 3,
          'current': true,
          'online': true,
          'device': {
            'label': 'Safari on iOS',
            'browser': 'Safari',
            'os': 'iOS',
            'type': 'mobile',
          },
          'ipAddress': '203.0.113.7',
          'location': 'Tunis, Tunisia',
          'createdAt': '2026-12-01T10:00:00.000Z',
          'lastActiveAt': '2026-12-22T09:00:00.000Z',
        }),
        Session.fromJson({
          'id': 4,
          'device': {'label': 'Unknown device', 'type': 'smart-fridge'},
          'createdAt': '2026-12-01T10:00:00.000Z',
          'lastActiveAt': '2026-12-02T09:00:00.000Z',
        }),
      ],
    );
    final [first, second] = await repo.sessions();
    expect(first.current, isTrue);
    expect(first.online, isTrue);
    expect(first.device.type, DeviceType.mobile);
    expect(first.location, 'Tunis, Tunisia');
    expect(second.current, isFalse);
    expect(second.device.type, DeviceType.unknown);
    expect(second.location, isNull);
  });

  test('revokeSession and revokeOtherSessions', () async {
    final revoked = <int>[];
    api.onRevokeSession = (id) async {
      revoked.add(id);
    };
    api.onRevokeOthers = () async =>
        const ApiResponse(data: RevokedSessions(revoked: 2));
    await repo.revokeSession(7);
    expect(revoked, [7]);
    expect(await repo.revokeOtherSessions(), 2);
  });
}
