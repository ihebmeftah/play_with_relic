import 'package:freezed_annotation/freezed_annotation.dart';

import 'account_ref.dart';
import 'attachment.dart';

part 'message.freezed.dart';

/// Domain entity: a direct message (`messages` table) between two accounts
/// of the workspace owned by [orgAdminId]. [readAt] `null` = not seen yet.
/// [body] may be empty when there are [attachments]. [deletedAt] set = its
/// sender deleted it: only the marker may be shown.
@freezed
abstract class Message with _$Message {
  const Message._();

  const factory Message({
    required int id,
    required int orgAdminId,
    required AccountRef sender,
    required AccountRef recipient,
    required String body,
    required DateTime createdAt,
    DateTime? readAt,
    DateTime? deletedAt,
    @Default(<Attachment>[]) List<Attachment> attachments,
  }) = _Message;

  bool get isDeleted => deletedAt != null;
}
