import 'dart:math';
import 'dart:typed_data';

/// Identifier for any record. Generated on the device (no server needed,
/// which offline-first sync requires) as a UUID v7: the first 48 bits are
/// the creation time, so ids sort roughly in creation order and are
/// friendlier to database indexes than random v4 ids.
/// Android/Windows only (uses 64-bit int).
final class EntityId implements Comparable<EntityId> {
  const EntityId._(this.value);

  /// Makes a new id. Pass [now] (e.g. from a Clock) and [random] in tests.
  factory EntityId.generate({DateTime? now, Random? random}) {
    final rng = random ?? _secure;
    final ms = (now ?? DateTime.now()).toUtc().millisecondsSinceEpoch;
    final b = Uint8List(16);
    for (var i = 0; i < 16; i++) {
      b[i] = rng.nextInt(256);
    }
    b[0] = (ms >> 40) & 0xff;
    b[1] = (ms >> 32) & 0xff;
    b[2] = (ms >> 24) & 0xff;
    b[3] = (ms >> 16) & 0xff;
    b[4] = (ms >> 8) & 0xff;
    b[5] = ms & 0xff;
    b[6] = (b[6] & 0x0f) | 0x70; // version 7
    b[8] = (b[8] & 0x3f) | 0x80; // RFC 4122 variant
    return EntityId._(_format(b));
  }

  /// Accepts any well-formed UUID string (lower-cased on the way in).
  /// Throws [FormatException] otherwise.
  factory EntityId.parse(String input) {
    final s = input.trim().toLowerCase();
    if (!_pattern.hasMatch(s)) {
      throw FormatException('Not a valid id', input);
    }
    return EntityId._(s);
  }

  final String value;

  static final Random _secure = Random.secure();
  static final RegExp _pattern = RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
  );

  static String _format(Uint8List b) {
    final h = [for (final x in b) x.toRadixString(16).padLeft(2, '0')];
    return '${h.sublist(0, 4).join()}-${h.sublist(4, 6).join()}-'
        '${h.sublist(6, 8).join()}-${h.sublist(8, 10).join()}-'
        '${h.sublist(10, 16).join()}';
  }

  @override
  int compareTo(EntityId other) => value.compareTo(other.value);

  @override
  bool operator ==(Object other) => other is EntityId && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => value;
}
