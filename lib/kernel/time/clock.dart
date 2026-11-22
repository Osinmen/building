/// Source of "now". Always inject this instead of calling DateTime.now(),
/// so tests and sync/audit logic are deterministic. Always returns UTC;
/// convert to local time only when displaying.
abstract interface class Clock {
  DateTime now();
}

final class SystemClock implements Clock {
  const SystemClock();

  @override
  DateTime now() => DateTime.now().toUtc();
}

/// For tests: time only moves when you move it.
final class FixedClock implements Clock {
  FixedClock(DateTime start) : _now = start.toUtc();

  DateTime _now;

  @override
  DateTime now() => _now;

  void advance(Duration by) => _now = _now.add(by);
  void set(DateTime value) => _now = value.toUtc();
}
