import '../math/rounding.dart';
import '../money/money.dart';

/// An exact amount of a product in ONE unit, stored as integer thousandths
/// (3 decimals). Never uses [double]. The [unit] is a code such as "kg",
/// "bag", "m3", "pcs". Stock is always held in the product's base unit.
final class Quantity implements Comparable<Quantity> {
  const Quantity.thousandths(this.thousandths, this.unit);

  const Quantity.zero(this.unit) : thousandths = 0;

  /// Whole units: Quantity.units(3, 'bag') = 3.000 bag.
  const Quantity.units(int whole, this.unit) : thousandths = whole * scale;

  /// Parses "2.5", "10", "-0.125". At most 3 decimals.
  factory Quantity.parse(String input, String unit) {
    final m = RegExp(r'^(-)?(\d+)(?:\.(\d{1,3}))?$').firstMatch(input.trim());
    if (m == null) {
      throw FormatException('Invalid quantity (max 3 decimals)', input);
    }
    final whole = int.parse(m.group(2)!);
    final frac = int.parse((m.group(3) ?? '').padRight(3, '0'));
    final t = whole * scale + frac;
    return Quantity.thousandths(m.group(1) == null ? t : -t, unit);
  }

  static const scale = 1000;

  final int thousandths;
  final String unit;

  bool get isZero => thousandths == 0;
  bool get isNegative => thousandths < 0;
  bool get isPositive => thousandths > 0;

  Quantity operator +(Quantity other) {
    _same(other);
    return Quantity.thousandths(thousandths + other.thousandths, unit);
  }

  Quantity operator -(Quantity other) {
    _same(other);
    return Quantity.thousandths(thousandths - other.thousandths, unit);
  }

  Quantity operator -() => Quantity.thousandths(-thousandths, unit);

  /// Price for this quantity at [unitPrice] per ONE [unit].
  /// 2.5 bag at 4800.00/bag = 12000.00.
  Money priceAt(Money unitPrice) => unitPrice.scaledBy(thousandths, scale);

  String toDecimalString() {
    final abs = thousandths.abs();
    final sign = thousandths < 0 ? '-' : '';
    final frac = (abs % scale).toString().padLeft(3, '0');
    return '$sign${abs ~/ scale}.$frac';
  }

  @override
  int compareTo(Quantity other) {
    _same(other);
    return thousandths.compareTo(other.thousandths);
  }

  bool operator <(Quantity other) => compareTo(other) < 0;
  bool operator <=(Quantity other) => compareTo(other) <= 0;
  bool operator >(Quantity other) => compareTo(other) > 0;
  bool operator >=(Quantity other) => compareTo(other) >= 0;

  @override
  bool operator ==(Object other) =>
      other is Quantity &&
      other.thousandths == thousandths &&
      other.unit == unit;

  @override
  int get hashCode => Object.hash(thousandths, unit);

  @override
  String toString() => '${toDecimalString()} $unit';

  void _same(Quantity other) {
    if (other.unit != unit) {
      throw ArgumentError('Unit mismatch: $unit vs ${other.unit}');
    }
  }
}

/// A fixed conversion rule: 1 [fromUnit] = [numerator]/[denominator] [toUnit].
///   1 bag = 50 kg   -> UnitConversion('bag', 'kg', 50, 1)
///   1 ton = 1000 kg -> UnitConversion('ton', 'kg', 1000, 1)
///   1 kg  = 1/50 bag-> UnitConversion('kg', 'bag', 1, 50)
/// Convert at data entry (bags -> base kg) so stock is stored in base units.
final class UnitConversion {
  const UnitConversion(
    this.fromUnit,
    this.toUnit,
    this.numerator,
    this.denominator,
  )   : assert(numerator > 0, 'numerator must be positive'),
        assert(denominator > 0, 'denominator must be positive');

  final String fromUnit;
  final String toUnit;
  final int numerator;
  final int denominator;

  UnitConversion get inverse =>
      UnitConversion(toUnit, fromUnit, denominator, numerator);

  /// Converts [q] (must be in [fromUnit]) to [toUnit], rounded to 3 decimals.
  Quantity convert(Quantity q) {
    if (q.unit != fromUnit) {
      throw ArgumentError('Expected $fromUnit but got ${q.unit}');
    }
    return Quantity.thousandths(
      divideRounded(q.thousandths * numerator, denominator),
      toUnit,
    );
  }
}