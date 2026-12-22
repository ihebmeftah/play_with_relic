import 'dart:typed_data';

import 'package:json_annotation/json_annotation.dart';

part 'settings_requests.g.dart';

/// Body of `PATCH /auth/me`. Both keys are always sent.
@JsonSerializable(createFactory: false)
class ProfileRequest {
  const ProfileRequest({required this.name, required this.email});

  /// From `ShadFormState.value` (keys: `name`, `email`).
  factory ProfileRequest.fromForm(Map<String, dynamic> form) => ProfileRequest(
    name: (form['name'] as String? ?? '').trim(),
    email: (form['email'] as String? ?? '').trim(),
  );

  final String name;
  final String email;

  Map<String, dynamic> toJson() => _$ProfileRequestToJson(this);
}

/// Body of `POST /auth/me/password`.
@JsonSerializable(createFactory: false)
class ChangePasswordRequest {
  const ChangePasswordRequest({
    required this.currentPassword,
    required this.newPassword,
  });

  /// From `ShadFormState.value` (keys: `currentPassword`, `newPassword`).
  factory ChangePasswordRequest.fromForm(Map<String, dynamic> form) =>
      ChangePasswordRequest(
        currentPassword: form['currentPassword'] as String? ?? '',
        newPassword: form['newPassword'] as String? ?? '',
      );

  final String currentPassword;
  final String newPassword;

  Map<String, dynamic> toJson() => _$ChangePasswordRequestToJson(this);
}

/// An image file chosen by the user, ready to upload as the avatar.
class PickedImage {
  PickedImage({required this.name, required this.bytes, int? size})
    : size = size ?? bytes.length;

  final String name;

  /// The content; left empty for a file over [maxBytes] (never read).
  final Uint8List bytes;

  /// File size in bytes.
  final int size;

  /// Same limit as the API (`PUT /auth/me/avatar`).
  static const maxBytes = 2 * 1024 * 1024;

  static const _types = {
    'png': 'image/png',
    'jpg': 'image/jpeg',
    'jpeg': 'image/jpeg',
    'webp': 'image/webp',
    'gif': 'image/gif',
  };

  /// Extensions the picker offers.
  static List<String> get extensions => _types.keys.toList();

  String get _extension {
    final dot = name.lastIndexOf('.');
    return dot < 0 ? '' : name.substring(dot + 1).toLowerCase();
  }

  /// `image/png`, ... from the file name; `null` if not a supported image.
  String? get mimeType => _types[_extension];

  /// Why the API would refuse this file, or `null` if it looks fine (the
  /// server still checks the content).
  String? get problem {
    if (mimeType == null) return 'Choose a PNG, JPEG, WebP or GIF image.';
    if (size > maxBytes) return 'The image must be 2 MB or smaller.';
    if (bytes.isEmpty) return 'This file is empty.';
    return null;
  }
}
