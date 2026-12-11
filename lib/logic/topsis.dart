// TOPSIS (Khalidzah dkk. 2025, diadaptasi ke jurusan): normalisasi
// vektor, matriks terbobot, solusi ideal A+/A-, nilai preferensi Vi,
// peringkat. Bobot adaptif mengikuti orientasi & minat pengguna.
// Tujuan: lib/logic/topsis.dart
import 'dart:math';

import '../data/knowledge_base.dart';
import '../models/models.dart';

/// K1..K5 benefit, K6 cost. Matriks sama dengan seed
/// penilaian_jurusan_kriteria di SQL 11 (rancangan kelompok).
const Map<String, List<double>> _matriks = {
  'SMA_IPA': [5, 4, 5, 3, 4, 3],
  'SMA_IPS': [4, 4, 4, 4, 4, 2],
  'SMA_BAHASA': [4, 3, 4, 4, 5, 2],
  'SMK_TKJ': [4, 5, 5, 4, 3, 3],
  'SMK_DKV': [3, 5, 4, 4, 5, 3],
  'SMK_AKUNTANSI': [4, 4, 4, 4, 3, 2],
  'SMK_TEKNOLOGI': [4, 5, 5, 3, 3, 4],
};
const List<bool> _benefit = [true, true, true, true, true, false];

/// Bobot adaptif: basis [0.25,0.25,0.15,0.15,0.10,0.10] digeser
/// mengikuti minat praktik/teori dan orientasi, lalu dinormalisasi.
List<double> bobotAdaptif(InputSiswa input) {
  final w = [0.25, 0.25, 0.15, 0.15, 0.10, 0.10];
  if (input.minatPraktik > input.minatTeori) w[1] += 0.05;
  if (input.minatTeori > input.minatPraktik) w[0] += 0.05;
  if (input.orientasi == 'Langsung kerja') w[2] += 0.05;
  if (input.orientasi == 'Kuliah dulu') w[3] += 0.05;
  final total = w.reduce((a, b) => a + b);
  return w.map((e) => e / total).toList();
}

List<PeringkatTopsis> hitungTopsis(InputSiswa input) {
  final bobot = bobotAdaptif(input);
  final kode = _matriks.keys.toList();
  // Normalisasi vektor per kriteria.
  final pembagi = List.generate(6, (j) {
    var s = 0.0;
    for (final k in kode) {
      s += pow(_matriks[k]![j], 2);
    }
    return sqrt(s);
  });
  final terbobot = {
    for (final k in kode)
      k: List.generate(6, (j) => _matriks[k]![j] / pembagi[j] * bobot[j]),
  };
  final idealPositif = List.generate(6, (j) {
    final nilai = kode.map((k) => terbobot[k]![j]);
    return _benefit[j] ? nilai.reduce(max) : nilai.reduce(min);
  });
  final idealNegatif = List.generate(6, (j) {
    final nilai = kode.map((k) => terbobot[k]![j]);
    return _benefit[j] ? nilai.reduce(min) : nilai.reduce(max);
  });
  final hasil = <PeringkatTopsis>[];
  for (final k in kode) {
    var dPos = 0.0, dNeg = 0.0;
    for (var j = 0; j < 6; j++) {
      dPos += pow(terbobot[k]![j] - idealPositif[j], 2);
      dNeg += pow(terbobot[k]![j] - idealNegatif[j], 2);
    }
    final vi = sqrt(dNeg) / (sqrt(dPos) + sqrt(dNeg));
    final jurusan = daftarJurusan.firstWhere((j) => j.kode == k);
    hasil.add(PeringkatTopsis(
        kode: k, nama: jurusan.nama, nilaiVi: vi, peringkat: 0));
  }
  hasil.sort((a, b) => b.nilaiVi.compareTo(a.nilaiVi));
  return [
    for (var i = 0; i < hasil.length; i++)
      PeringkatTopsis(
          kode: hasil[i].kode,
          nama: hasil[i].nama,
          nilaiVi: hasil[i].nilaiVi,
          peringkat: i + 1),
  ];
}
