//Integer division round half away from zero. [d] must not be 0.

int divideRounded(int n, int d) {
  final negative = (n < 0) != (d < 0);
  final an  = n.abs();
  final ad = d.abs();
  var q = an ~/ ad;
  if((an % ad) *2 >= ad) q++;
  return negative ? -q : q;
}


