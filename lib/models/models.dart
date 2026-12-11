// Model data untuk Sistem Pakar Pemilihan Jalur dan Jurusan SMA/SMK.
// Nama field Dart tetap bahasa Indonesia; kunci JSON mengikuti nama
// kolom database bahasa Indonesia (jurusan_sma_smk.kode_jurusan, dst).

class Jurusan {
  final String kode;
  final String jalur; // SMA / SMK
  final String nama;
  final String rumpun;
  final String deskripsi;
  final String prospek; // orientasi kuliah / karir

  const Jurusan({
    required this.kode,
    required this.jalur,
    required this.nama,
    required this.rumpun,
    required this.deskripsi,
    required this.prospek,
  });

  factory Jurusan.fromJson(Map<String, dynamic> json) => Jurusan(
        kode: json['kode_jurusan'] ?? json['code'] ?? '',
        jalur: json['jalur_pendidikan'] ?? json['education_track'] ?? '',
        nama: json['nama_jurusan'] ?? json['name'] ?? '',
        rumpun: json['rumpun_ilmu'] ?? json['field_of_study'] ?? '',
        deskripsi: json['deskripsi_jurusan'] ?? json['description'] ?? '',
        prospek: json['prospek_karier'] ?? json['career_prospects'] ?? '',
      );
}

/// Satu aturan Forward Chaining: IF semua [premis] terpenuhi THEN [kesimpulan].
/// Kesimpulan bisa berupa fakta lanjutan (rantai) atau kode jurusan akhir.
class Aturan {
  final String id;
  final List<String> premis;
  final String kesimpulan;
  final String penjelasan;

  const Aturan({
    required this.id,
    required this.premis,
    required this.kesimpulan,
    required this.penjelasan,
  });
}

/// Hasil satu kali konsultasi.
/// Satu baris peringkat TOPSIS (Khalidzah dkk. 2025).
class PeringkatTopsis {
  final String kode;
  final String nama;
  final double nilaiVi; // 0..1, makin besar makin dekat solusi ideal
  final int peringkat;
  const PeringkatTopsis(
      {required this.kode,
      required this.nama,
      required this.nilaiVi,
      required this.peringkat});
}

class HasilKonsultasi {
  final String namaSiswa;
  final Jurusan? rekomendasiUtama;
  final List<Jurusan> alternatif;
  final Set<String> faktaAkhir;
  final List<Aturan>
      aturanTerpicu; // jejak penalaran (buat ditampilkan ke dosen)
  final DateTime waktu;
  final double? skorSugeno; // 0..1, Fuzzy Sugeno (Heri dkk. 2026)
  final String? kategoriSugeno;
  final List<PeringkatTopsis> peringkatTopsis;

  HasilKonsultasi({
    required this.namaSiswa,
    required this.rekomendasiUtama,
    required this.alternatif,
    required this.faktaAkhir,
    required this.aturanTerpicu,
    required this.waktu,
    this.skorSugeno,
    this.kategoriSugeno,
    this.peringkatTopsis = const [],
  });
}

/// Input mentah dari pengguna, sebelum diubah menjadi fakta.
class InputSiswa {
  String nama = '';
  // Nilai rapor 0-100
  int nilaiMatematika = 70;
  int nilaiIpa = 70;
  int nilaiIps = 70;
  int nilaiBahasaIndonesia = 70;
  int nilaiBahasaInggris = 70;
  int nilaiInformatika = 70;
  int nilaiSeni = 70;
  // Skor minat 1-5 (1 = sangat rendah, 5 = sangat tinggi)
  int minatTeori = 3;
  int minatPraktik = 3;
  // Fakta pilihan
  String mapelFavorit = 'Matematika';
  String hobi = 'Teknis / ngoprek';
  String orientasi = 'Kuliah dulu'; // Kuliah dulu / Langsung kerja / Belum tahu
}
