import '../math/rounding.dart';
import 'currency.dart';

export 'currency.dart';

/// An exact amount of money stored as an integer count of minor units
/// (kobo, cents). Never uses [double]. Android/Windows only (64-bit int).
/// Mixing currencies is a programming error and throws [ArgumentError].
final class Money implements Comparable<Money> {
  const Money.minor(this.minorUnits, this.currency);

  const Money.zero(this.currency) : minorUnits = 0;

  /// Parses a plain decimal string such as "1250.50" or "-3".
  factory Money.parse(String input, Currency currency) {
    final m = RegExp(r'^(-)?(\d+)(?:\.(\d+))?$').firstMatch(input.trim());
    if (m == null) {
      throw FormatException('Invalid money amount', input);
    }
    final frac = m.group(3) ?? '';
    if (frac.length > currency.decimals) {
      throw FormatException(
        '${currency.code} allows at most ${currency.decimals} decimals',
        input,
      );
    }
    final whole = int.parse(m.group(2)!);
    final fracMinor =
        frac.isEmpty ? 0 : int.parse(frac.padRight(currency.decimals, '0'));
    final minor = whole * currency.scale + fracMinor;
    return Money.minor(m.group(1) == null ? minor : -minor, currency);
  }

  final int minorUnits;
  final Currency currency;

  bool get isZero => minorUnits == 0;
  bool get isNegative => minorUnits < 0;
  bool get isPositive => minorUnits > 0;

  Money operator +(Money other) {
    _same(other);
    return Money.minor(minorUnits + other.minorUnits, currency);
  }

  Money operator -(Money other) {
    _same(other);
    return Money.minor(minorUnits - other.minorUnits, currency);
  }

  Money operator -() => Money.minor(-minorUnits, currency);

  /// Multiplies by a whole number (unit price × 3 pieces).
  Money times(int factor) => Money.minor(minorUnits * factor, currency);

  /// Multiplies by [numerator]/[denominator], rounding half away from zero.
  Money scaledBy(int numerator, int denominator) {
    if (denominator == 0) throw ArgumentError('denominator must not be 0');
    return Money.minor(
      divideRounded(minorUnits * numerator, denominator),
      currency,
    );
  }

  /// Percentage in basis points (1% = 100, 7.5% = 750). For tax/discounts.
  Money percentBp(int basisPoints) => scaledBy(basisPoints, 10000);

  /// Splits this amount by [ratios]; parts always sum to the original.
  /// 100 split [1,1,1] -> 34, 33, 33.
  List<Money> allocate(List<int> ratios) {
    if (ratios.isEmpty || ratios.any((r) => r < 0)) {
      throw ArgumentError('ratios must be non-empty and non-negative');
    }
    final totalRatio = ratios.fold<int>(0, (a, b) => a + b);
    if (totalRatio == 0) throw ArgumentError('ratios must not all be zero');

    final negative = minorUnits < 0;
    final total = minorUnits.abs();
    final shares = [for (final r in ratios) total * r ~/ totalRatio];
    var remainder = total - shares.fold<int>(0, (a, b) => a + b);
    for (var i = 0; remainder > 0; i = (i + 1) % shares.length) {
      if (ratios[i] > 0) {
        shares[i]++;
        remainder--;
      }
    }
    return [
      for (final s in shares) Money.minor(negative ? -s : s, currency),
    ];
  }

  /// Plain decimal string for storage/APIs: "1250.50".
  String toDecimalString() {
    final abs = minorUnits.abs();
    final scale = currency.scale;
    final whole = abs ~/ scale;
    final sign = minorUnits < 0 ? '-' : '';
    if (currency.decimals == 0) return '$sign$whole';
    final frac = (abs % scale).toString().padLeft(currency.decimals, '0');
    return '$sign$whole.$frac';
  }

  @override
  int compareTo(Money other) {
    _same(other);
    return minorUnits.compareTo(other.minorUnits);
  }

  bool operator <(Money other) => compareTo(other) < 0;
  bool operator <=(Money other) => compareTo(other) <= 0;
  bool operator >(Money other) => compareTo(other) > 0;
  bool operator >=(Money other) => compareTo(other) >= 0;

  @override
  bool operator ==(Object other) =>
      other is Money &&
      other.minorUnits == minorUnits &&
      other.currency == currency;

  @override
  int get hashCode => Object.hash(minorUnits, currency);

  @override
  String toString() => '${currency.code} ${toDecimalString()}';

  void _same(Money other) {
    if (other.currency != currency) {
      throw ArgumentError(
        'Currency mismatch: ${currency.code} vs ${other.currency.code}',
      );
    }
  }
}