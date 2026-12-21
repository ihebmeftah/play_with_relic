import 'package:json_annotation/json_annotation.dart';

part 'paged_response.g.dart';

/// A paginated list: `{"data": [<T>...], "meta": {page, pageSize, total,
/// totalPages}}` (e.g. `GET /api/v1/users`).
@JsonSerializable(genericArgumentFactories: true, createToJson: false)
class PagedResponse<T> {
  const PagedResponse({required this.data, required this.meta});

  factory PagedResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Object? json) fromJsonT,
  ) => _$PagedResponseFromJson(json, fromJsonT);

  final List<T> data;
  final PageMeta meta;
}

@JsonSerializable(createToJson: false)
class PageMeta {
  const PageMeta({
    required this.page,
    required this.pageSize,
    required this.total,
    required this.totalPages,
  });

  factory PageMeta.fromJson(Map<String, dynamic> json) =>
      _$PageMetaFromJson(json);

  final int page;
  final int pageSize;
  final int total;
  final int totalPages;

  bool get hasPrevious => page > 1;
  bool get hasNext => page < totalPages;

  /// 1-based index of the first item on this page (0 when empty).
  int get firstItem => total == 0 ? 0 : (page - 1) * pageSize + 1;

  /// 1-based index of the last item on this page.
  int get lastItem =>
      total == 0 ? 0 : (firstItem + pageSize - 1).clamp(0, total);
}
