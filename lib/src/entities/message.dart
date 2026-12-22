import 'package:freezed_annotation/freezed_annotation.dart';

import 'account_ref.dart';

part 'message.freezed.dart';

/// Domain entity: a direct message (`messages` table) between two accounts
/// of the workspace owned by [orgAdminId]. [readAt] `null` = not seen yet.
@freezed
abstract class Message with _$Message {
  const factory Message({
    required int id,
    required int orgAdminId,
    required AccountRef sender,
    required AccountRef recipient,
    required String body,
    required DateTime createdAt,
    DateTime? readAt,
  }) = _Message;
}
