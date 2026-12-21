/// Which page of a list to load (1-based [page]).
typedef PageRequest = ({int page, int pageSize});

/// One page of a list plus the total number of matching items.
final class Page<T> {
  const Page({
    required this.items,
    required this.total,
    required this.page,
    required this.pageSize,
  });

  final List<T> items;
  final int total;
  final int page;
  final int pageSize;

  /// At least 1, so an empty list still has "page 1 of 1".
  int get totalPages => total == 0 ? 1 : (total + pageSize - 1) ~/ pageSize;

  Page<R> map<R>(R Function(T) f) => Page(
    items: items.map(f).toList(),
    total: total,
    page: page,
    pageSize: pageSize,
  );
}
