import 'package:relic/relic.dart';

import '../../entities/page.dart';
import '../exceptions/app_exception.dart';

const pageParam = IntQueryParam('page');
const pageSizeParam = IntQueryParam('pageSize');

/// Default and maximum `pageSize` for paginated lists.
const defaultPageSize = 20;
const maxPageSize = 100;

extension RequestPaginationX on Request {
  /// `?page=` (1-based, default 1) and `?pageSize=` (default
  /// [defaultPageSize], at most [maxPageSize]). A non-integer value is 400
  /// (`FormatException`); an out-of-range one is 422.
  PageRequest readPageRequest() {
    final page = queryParameters(pageParam) ?? 1;
    final pageSize = queryParameters(pageSizeParam) ?? defaultPageSize;
    final errors = {
      if (page < 1) 'page': 'Must be at least 1',
      if (pageSize < 1 || pageSize > maxPageSize)
        'pageSize': 'Must be between 1 and $maxPageSize',
    };
    if (errors.isNotEmpty) throw ValidationException(errors);
    return (page: page, pageSize: pageSize);
  }
}

/// `meta` object sent next to `data` for a paginated list.
Map<String, int> pageMeta(Page<Object?> page) => {
  'page': page.page,
  'pageSize': page.pageSize,
  'total': page.total,
  'totalPages': page.totalPages,
};
