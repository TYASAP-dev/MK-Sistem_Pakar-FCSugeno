import '../data/knowledge_base.dart';
import '../models/models.dart';

// ============================================================================
// MESIN INFERENSI FORWARD CHAINING
// Cara kerja:
// 1. Input pengguna diubah menjadi FAKTA AWAL (ubahInputJadiFakta).
// 2. Mesin memeriksa semua aturan berulang-ulang (data-driven):
//    kalau semua premis sebuah aturan ada di kumpulan fakta dan
//    kesimpulannya belum ada, kesimpulan itu DITAMBAHKAN sebagai fakta baru
//    dan aturannya dicatat sebagai "terpicu".
// 3. Proses berhenti saat satu putaran penuh tidak menghasilkan fakta baru.
// 4. Fakta akhir yang berupa kode jurusan menjadi rekomendasi.
// ============================================================================

// ============================================================================
// LANDASAN KATEGORI NILAI (kenapa batasnya 80?)
// Kategorisasi nilai rapor pada sistem ini:
//   80-100 = Tinggi | 60 - <80 = Sedang | 0 - <60 = Rendah
// Sumber utama:
//   Astin, La Rudi, & Nurlansi (2026). "Efektivitas Modul Ajar Berbasis
//   Deep Learning dengan Model Pembelajaran Project Based Learning (PjBL)
//   pada Siswa Kelas XI SMAN 8 Kendari Materi Asam Basa." Pendas: Jurnal
//   Ilmiah Pendidikan Dasar, Vol. 11 No. 02, Juni 2026. Di bagian Metode,
//   mengacu pada pedoman Penilaian Acuan Patokan (PAP) sekolah: "rentang
//   nilai 80 hingga 100 dikategorikan Tinggi, rentang nilai 60 hingga
//   kurang dari 80 dikategorikan Sedang, dan rentang nilai 0 hingga kurang
//   dari 60 dikategorikan Rendah."
//   Link: https://journal.unpas.ac.id/index.php/pendas/article/download/53131/29319/189953
// Penguat dari jurnal yang dikaji dalam penelitian ini:
//   Irawan & Herviana (2018), Jurnal Teknologi Informasi Vol. 2 No. 2,
//   hal. 129-137, Tabel 4 (hal. 133-134): himpunan nilai Sangat Baik
//   berdomain [70-100] untuk IPA, Matematika, B. Indonesia, dan
//   B. Inggris - nilai 80 berada di dalam domain Sangat Baik tersebut,
//   konsisten dengan kategori Tinggi.
//   Link: https://doi.org/10.36294/jurti.v2i2.427
// Ambang minat >= 4 (dari skala 1-5):
//   Sholiha & Alfian (2026), CHAIN: Journal of Computer Technology,
//   Computer Engineering and Informatics, Vol. 4 No. 4, hal. 502: jawaban
//   skor 4 (Sesuai) dan 5 (Sangat Sesuai) dikonversi menjadi fakta TRUE,
//   sedangkan skor 1-3 menjadi FALSE.
//   Link: https://doi.org/10.58602/chain.v4i4.370
// CATATAN: jangan mencampur skema ini dengan PAP Tipe II (Masidjo) atau
// rumus mean +/- SD (Azwar) - keduanya menghasilkan batas Tinggi yang
// berbeda (mulai 66), jadi bukan landasan angka 80 di sistem ini.
// ============================================================================

const int batasNilaiTinggi = 80;

/// Kategori nilai menurut PAP pada Astin, La Rudi, & Nurlansi (2026).
String kategoriNilai(int nilai) {
  if (nilai >= batasNilaiTinggi) return 'Tinggi';
  if (nilai >= 60) return 'Sedang';
  return 'Rendah';
}

Set<String> ubahInputJadiFakta(InputSiswa i) {
  final fakta = <String>{};

  // --- Fakta dari angka (nilai rapor diubah jadi kategori) ---
  if (i.nilaiMatematika >= batasNilaiTinggi) fakta.add('MTK_TINGGI');
  if (i.nilaiIpa >= batasNilaiTinggi) fakta.add('IPA_TINGGI');
  if (i.nilaiIps >= batasNilaiTinggi) fakta.add('IPS_TINGGI');
  if (i.nilaiBahasaIndonesia >= batasNilaiTinggi ||
      i.nilaiBahasaInggris >= batasNilaiTinggi) {
    fakta.add('BAHASA_TINGGI');
  }
  if (i.nilaiInformatika >= batasNilaiTinggi) fakta.add('INFORMATIKA_TINGGI');
  if (i.nilaiSeni >= batasNilaiTinggi) fakta.add('SENI_TINGGI');

  // --- Fakta dari skor minat (skala 1-5, >=4 = TRUE, lihat landasan di atas) ---
  if (i.minatTeori >= 4) fakta.add('MINAT_TEORI_TINGGI');
  if (i.minatPraktik >= 4) fakta.add('MINAT_PRAKTIK_TINGGI');

  // --- Fakta dari pilihan (mapel favorit, hobi, orientasi) ---
  if (i.mapelFavorit == 'Bahasa Indonesia' ||
      i.mapelFavorit == 'Bahasa Inggris') {
    fakta.add('MAPEL_FAVORIT_BAHASA');
  }
  if (i.mapelFavorit == 'IPS / Ekonomi') fakta.add('MINAT_EKONOMI');
  if (i.hobi == 'Teknis / ngoprek') fakta.add('HOBI_TEKNIS');
  if (i.hobi == 'Menggambar / desain') fakta.add('HOBI_GAMBAR');
  if (i.hobi == 'Diskusi / membaca') fakta.add('SUKA_DISKUSI');
  if (i.hobi == 'Menghitung / jualan') fakta.add('MINAT_EKONOMI');
  if (i.orientasi == 'Langsung kerja') fakta.add('ORIENTASI_KERJA');
  if (i.orientasi == 'Kuliah dulu') fakta.add('ORIENTASI_KULIAH');

  return fakta;
}

HasilKonsultasi jalankanForwardChaining(InputSiswa input) {
  final fakta = ubahInputJadiFakta(input);
  final terpicu = <Aturan>[];

  bool adaFaktaBaru = true;
  while (adaFaktaBaru) {
    adaFaktaBaru = false;
    for (final aturan in daftarAturan) {
      final semuaPremisTerpenuhi =
          aturan.premis.every((p) => fakta.contains(p));
      if (semuaPremisTerpenuhi && !fakta.contains(aturan.kesimpulan)) {
        fakta.add(aturan.kesimpulan);
        terpicu.add(aturan);
        adaFaktaBaru = true;
      }
    }
  }

  // Kumpulkan kesimpulan yang berupa jurusan, urutkan sesuai urutan aturan
  // terpicu: yang pertama terpicu = rekomendasi utama, sisanya alternatif.
  final hasil = <Jurusan>[];
  for (final aturan in terpicu) {
    final j = jurusanByKode(aturan.kesimpulan);
    if (j != null && !hasil.contains(j)) hasil.add(j);
  }

  return HasilKonsultasi(
    namaSiswa: input.nama,
    rekomendasiUtama: hasil.isEmpty ? null : hasil.first,
    alternatif: hasil.length <= 1 ? [] : hasil.sublist(1),
    faktaAkhir: fakta,
    aturanTerpicu: terpicu,
    waktu: DateTime.now(),
  );
}
