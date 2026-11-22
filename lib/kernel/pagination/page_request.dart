/// Which slice of a list to load.
final class PageRequest {
  const PageRequest({this.limit = 50, this.offset = 0})
      : assert(limit > 0, 'limit must be positive'),
        assert(offset >= 0, 'offset must not be negative');

  final int limit;
  final int offset;

  PageRequest get next => PageRequest(limit: limit, offset: offset + limit);

  @override
  bool operator ==(Object other) =>
      other is PageRequest && other.limit == limit && other.offset == offset;

  @override
  int get hashCode => Object.hash(limit, offset);

  @override
  String toString() => 'PageRequest(limit: $limit, offset: $offset)';
}
