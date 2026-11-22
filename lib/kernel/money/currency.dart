// a curreny: a code and how many decimal places one major unit hs

final class Currency {
  const Currency(this.code, this.decimals)
    : assert(decimals >= 0 && decimals <= 6, 'unsupported decimals');
  static const ngn = Currency('NGN', 2);
  static const usd = Currency('USD', 2);

  final String code;
  final int decimals;

  //MINORS UNITS in one major unit (100 for NGN)

  int get scale {
    var s = 1;
    for (var i = 0; i < decimals; i++) {
      s *= 10;
    }
    return s;
  }

  @override
  bool operator ==(Object other) =>
      other is Currency && other.code == code && other.decimals == decimals;
  @override
  int get hashCode => Object.hash(code, decimals);


 @override 
 String toString() => code;
}
