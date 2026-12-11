// Fuzzy Sugeno orde-nol (Heri dkk. 2026): fuzzifikasi 3 variabel x
// 3 himpunan, 27 aturan, alpha-predikat = MIN, konsekuen konstanta
// 0 / 0.5 / 1, defuzzifikasi Weighted Average.
// Tujuan: lib/logic/fuzzy_sugeno.dart
import 'dart:math';

class HasilSugeno {
  final double skor; // 0..1
  final String kategori; // Rendah / Sedang / Tinggi
  const HasilSugeno(this.skor, this.kategori);
  double get persen => skor * 100;
}

double _trapesium(double x, double a, double b, double c, double d) {
  if (x <= a || x >= d) return (x == a && a == b) || (x == d && c == d) ? 1 : 0;
  if (x >= b && x <= c) return 1;
  if (x < b) return (x - a) / (b - a);
  return (d - x) / (d - c);
}

double _segitiga(double x, double a, double b, double c) {
  if (x <= a || x >= c) return 0;
  if (x == b) return 1;
  return x < b ? (x - a) / (b - a) : (c - x) / (c - b);
}

/// Derajat keanggotaan [Rendah, Sedang, Tinggi] untuk nilai 0-100.
/// Parameter sama persis dengan seed himpunan_fuzzy_sugeno di SQL 11.
List<double> _derajat(double x) => [
      _trapesium(x, 0, 0, 40, 60),
      _segitiga(x, 40, 60, 80),
      _trapesium(x, 60, 80, 100, 100),
    ];

/// [nilaiRataRata] 0-100, [minatTeori]/[minatPraktik] skala 1-5.
HasilSugeno hitungSugeno({
  required double nilaiRataRata,
  required int minatTeori,
  required int minatPraktik,
}) {
  final variabel = [
    _derajat(nilaiRataRata.clamp(0, 100)),
    _derajat((minatTeori - 1) / 4 * 100),
    _derajat((minatPraktik - 1) / 4 * 100),
  ];
  var pembilang = 0.0, penyebut = 0.0;
  for (var a = 0; a < 3; a++) {
    for (var b = 0; b < 3; b++) {
      for (var c = 0; c < 3; c++) {
        final alpha = min(variabel[0][a], min(variabel[1][b], variabel[2][c]));
        if (alpha == 0) continue;
        final total = a + b + c;
        final z = total >= 5 ? 1.0 : (total >= 3 ? 0.5 : 0.0);
        pembilang += alpha * z;
        penyebut += alpha;
      }
    }
  }
  final skor = penyebut == 0 ? 0.0 : pembilang / penyebut;
  final kategori =
      skor >= 0.75 ? 'Tinggi' : (skor >= 0.4 ? 'Sedang' : 'Rendah');
  return HasilSugeno(skor, kategori);
}
