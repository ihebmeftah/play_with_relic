import 'package:json_annotation/json_annotation.dart';

part 'auth_requests.g.dart';

/// Body of `POST /auth/login`.
@JsonSerializable(createFactory: false)
class LoginRequest {
  const LoginRequest({required this.email, required this.password});

  /// From `ShadFormState.value` (keys: `email`, `password`).
  factory LoginRequest.fromForm(Map<String, dynamic> form) => LoginRequest(
    email: (form['email'] as String? ?? '').trim(),
    password: form['password'] as String? ?? '',
  );

  final String email;
  final String password;

  Map<String, dynamic> toJson() => _$LoginRequestToJson(this);
}

/// Body of `POST /auth/refresh` and `POST /auth/logout`.
@JsonSerializable(createFactory: false)
class RefreshRequest {
  const RefreshRequest({required this.refreshToken});

  final String refreshToken;

  Map<String, dynamic> toJson() => _$RefreshRequestToJson(this);
}

/// Body of `POST /auth/register`.
@JsonSerializable(createFactory: false)
class RegisterRequest {
  const RegisterRequest({
    required this.name,
    required this.email,
    required this.password,
  });

  /// From `ShadFormState.value` (keys: `name`, `email`, `password`).
  factory RegisterRequest.fromForm(Map<String, dynamic> form) =>
      RegisterRequest(
        name: (form['name'] as String? ?? '').trim(),
        email: (form['email'] as String? ?? '').trim(),
        password: form['password'] as String? ?? '',
      );

  final String name;
  final String email;
  final String password;

  Map<String, dynamic> toJson() => _$RegisterRequestToJson(this);
}
