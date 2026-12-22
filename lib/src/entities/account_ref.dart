import 'package:freezed_annotation/freezed_annotation.dart';

import 'role.dart';

part 'account_ref.freezed.dart';

/// Points at one account: ids repeat across `admins` and `users`, so an
/// account is always [role] + [id]. [key] (`admin:1`, `user:5`) is its
/// stable string form.
@freezed
abstract class AccountRef with _$AccountRef {
  const AccountRef._();

  const factory AccountRef({required Role role, required int id}) = _AccountRef;

  String get key => '${role.name}:$id';

  /// The key of the conversation between [a] and [b], the same whichever
  /// way round: the two account keys, sorted, joined by `|`.
  static String conversationKey(AccountRef a, AccountRef b) {
    final keys = [a.key, b.key]..sort();
    return keys.join('|');
  }
}
