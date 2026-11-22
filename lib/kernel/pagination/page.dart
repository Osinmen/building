import 'page_request.dart';

export 'page_request.dart';

/// One loaded slice of a list plus the total count.
final class Page<T> {
  const Page({
    required this.items,
    required this.request,
    required this.total,
  });

  const Page.empty([this.request = const PageRequest()])
      : items = const [],
        total = 0;

  final List<T> items;
  final PageRequest request;

  /// Total rows matching the query, across all pages.
  final int total;

  bool get hasMore => request.offset + items.length < total;

  Page<R> map<R>(R Function(T item) transform) => Page<R>(
        items: [for (final i in items) transform(i)],
        request: request,
        total: total,
      );
}
