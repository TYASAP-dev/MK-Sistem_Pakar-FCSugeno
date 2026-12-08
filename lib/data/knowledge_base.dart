import '../models/models.dart';

// ============================================================================
// BASIS PENGETAHUAN (KNOWLEDGE BASE)
// Bagian ini yang paling gampang direvisi: tambah jurusan / ubah aturan
// cukup edit file ini, tidak perlu utak-atik halaman aplikasi.
// Isinya juga dicerminkan di database MySQL (folder database/).
// ============================================================================

const List<Jurusan> daftarJurusan = [
  Jurusan(
    kode: 'SMA_IPA',
    jalur: 'SMA',
    nama: 'SMA - Peminatan MIPA (IPA)',
    rumpun: 'Matematika dan Sains',
    deskripsi:
        'Fokus pada Matematika, Fisika, Kimia, dan Biologi. Cara belajarnya banyak teori, hitungan, dan analisis.',
    prospek: 'Kuliah ke Teknik, Kedokteran, MIPA, Informatika, dan bidang sains lainnya.',
  ),
  Jurusan(
    kode: 'SMA_IPS',
    jalur: 'SMA',
    nama: 'SMA - Peminatan IPS',
    rumpun: 'Sosial dan Ekonomi',
    deskripsi:
        'Fokus pada Ekonomi, Sosiologi, Geografi, dan Sejarah. Banyak diskusi, membaca, dan memahami masyarakat.',
    prospek: 'Kuliah ke Ekonomi, Hukum, Manajemen, Ilmu Sosial, dan bidang bisnis.',
  ),
  Jurusan(
    kode: 'SMA_BAHASA',
    jalur: 'SMA',
    nama: 'SMA - Peminatan Bahasa',
    rumpun: 'Bahasa dan Sosial',
    deskripsi:
        'Fokus pada Bahasa Indonesia, Bahasa Inggris, dan bahasa asing lain serta sastra. Banyak membaca dan berkomunikasi.',
    prospek: 'Kuliah ke Sastra, Pendidikan Bahasa, Hubungan Internasional, dan Komunikasi.',
  ),
  Jurusan(
    kode: 'SMK_TKJ',
    jalur: 'SMK',
    nama: 'SMK - Teknik Komputer dan Jaringan (TKJ)',
    rumpun: 'Keterampilan Teknis / Teknologi',
    deskripsi:
        'Fokus praktik komputer, jaringan, dan perangkat keras/lunak. Cara belajarnya dominan praktik langsung.',
    prospek: 'Langsung kerja sebagai teknisi jaringan / IT support, atau kuliah ke Informatika.',
  ),
  Jurusan(
    kode: 'SMK_DKV',
    jalur: 'SMK',
    nama: 'SMK - Desain Komunikasi Visual (DKV)',
    rumpun: 'Grafis dan Seni',
    deskripsi:
        'Fokus pada desain grafis, ilustrasi, dan media visual. Banyak praktik berkarya dan membuat portofolio.',
    prospek: 'Langsung kerja sebagai desainer grafis / konten kreator, atau kuliah ke DKV / Seni Rupa.',
  ),
  Jurusan(
    kode: 'SMK_AKUNTANSI',
    jalur: 'SMK',
    nama: 'SMK - Akuntansi dan Bisnis',
    rumpun: 'Ekonomi',
    deskripsi:
        'Fokus pada pembukuan, keuangan, dan administrasi bisnis. Praktik hitungan yang rapi dan teliti.',
    prospek: 'Langsung kerja di bidang administrasi / keuangan, atau kuliah ke Akuntansi / Manajemen.',
  ),
  Jurusan(
    kode: 'SMK_TEKNOLOGI',
    jalur: 'SMK',
    nama: 'SMK - Teknik Mesin / Otomotif',
    rumpun: 'Keterampilan Teknis / Prakarya',
    deskripsi:
        'Fokus pada mesin, kendaraan, dan pekerjaan teknis lapangan. Dominan praktik memakai alat dan tangan.',
    prospek: 'Langsung kerja sebagai teknisi / mekanik, atau kuliah ke Teknik Mesin / Otomotif.',
  ),
];

Jurusan? jurusanByKode(String kode) {
  for (final j in daftarJurusan) {
    if (j.kode == kode) return j;
  }
  return null;
}

// ----------------------------------------------------------------------------
// ATURAN FORWARD CHAINING (disusun ulang berdasarkan jurnal, v2)
//
// DASAR PENYUSUNAN (detail + contoh studi kasus: lihat BASIS_PENGETAHUAN.md):
// 1. Sholiha & Alfian (2026), CHAIN Vol. 4 No. 4, hal. 501-502 (Tabel 4-5):
//    aturan rekomendasi jurusan dibentuk dari KOMBINASI data mata pelajaran,
//    minat, dan bakat hasil akuisisi pengetahuan dari guru BK, dan satu
//    jurusan dicapai lewat LEBIH DARI SATU aturan (di jurnal itu R1 dan R2
//    sama-sama menghasilkan TKJ). Karena itu di sini setiap kekuatan bidang
//    dan setiap jurusan punya beberapa jalur aturan.
//    Link: https://doi.org/10.58602/chain.v4i4.370
// 2. Mulyani, Hidayat, & Ulfa (2018), CSRID Journal Vol. 10 No. 2, hal. 89:
//    rekomendasi diambil dari kekuatan/kecerdasan yang DOMINAN. Karena itu
//    ada Tahap 3: satu kekuatan bidang yang berdiri sendiri pun cukup untuk
//    menghasilkan rekomendasi (sebagai jalur cadangan), supaya tidak ada
//    konsultasi yang berakhir tanpa kesimpulan.
//    Link: https://doi.org/10.22303/csrid.10.2.2018.80-92
// 3. Kategori nilai "tinggi" (>= 80) dan konversi minat (skor >= 4 = TRUE):
//    lihat landasan lengkap di forward_chaining.dart (Astin dkk., 2026;
//    Irawan & Herviana, 2018).
// 4. Pembedaan jalur SMA (orientasi kuliah) vs SMK (orientasi kerja):
//    mengikuti fungsi kedua jalur pada Sholiha & Alfian (2026), hal. 496 -
//    SMK menyiapkan siswa untuk bekerja maupun melanjutkan studi.
//
// URUTAN ATURAN PENTING: mesin menjalankan aturan sesuai urutan daftar ini.
// Tahap 2 (kombinasi) sengaja diletakkan SEBELUM Tahap 3 (kekuatan dominan)
// supaya rekomendasi utama berasal dari kombinasi fakta yang paling kaya,
// dan hasil Tahap 3 menjadi alternatifnya.
//
// Tahap 1: fakta dasar -> fakta kekuatan bidang (fakta lanjutan)
// Tahap 2: kombinasi kekuatan + minat/orientasi -> jurusan (prioritas)
// Tahap 3: satu kekuatan dominan -> jurusan (jalur cadangan)
// ----------------------------------------------------------------------------

const List<Aturan> daftarAturan = [
  // --- Tahap 1: membentuk fakta kekuatan bidang ---
  Aturan(
    id: 'R01',
    premis: ['MTK_TINGGI', 'IPA_TINGGI'],
    kesimpulan: 'SAINS_KUAT',
    penjelasan: 'Nilai Matematika & IPA sama-sama tinggi -> kekuatan di bidang sains.',
  ),
  Aturan(
    id: 'R02',
    premis: ['IPA_TINGGI', 'MINAT_TEORI_TINGGI'],
    kesimpulan: 'SAINS_KUAT',
    penjelasan: 'Nilai IPA tinggi dan minat belajar teori tinggi -> kekuatan di bidang sains.',
  ),
  Aturan(
    id: 'R03',
    premis: ['IPS_TINGGI', 'SUKA_DISKUSI'],
    kesimpulan: 'SOSIAL_KUAT',
    penjelasan: 'Nilai IPS tinggi dan suka diskusi/membaca isu sosial -> kekuatan di bidang sosial.',
  ),
  Aturan(
    id: 'R04',
    premis: ['IPS_TINGGI', 'MINAT_EKONOMI'],
    kesimpulan: 'SOSIAL_KUAT',
    penjelasan: 'Nilai IPS tinggi dan minat ekonomi/bisnis -> kekuatan di bidang sosial-ekonomi.',
  ),
  Aturan(
    id: 'R05',
    premis: ['IPS_TINGGI', 'MINAT_TEORI_TINGGI'],
    kesimpulan: 'SOSIAL_KUAT',
    penjelasan: 'Nilai IPS tinggi dan minat teori tinggi -> kekuatan di bidang sosial.',
  ),
  Aturan(
    id: 'R06',
    premis: ['BAHASA_TINGGI', 'MAPEL_FAVORIT_BAHASA'],
    kesimpulan: 'BAHASA_KUAT',
    penjelasan: 'Nilai bahasa tinggi dan mapel favorit bahasa -> kekuatan di bidang bahasa.',
  ),
  Aturan(
    id: 'R07',
    premis: ['BAHASA_TINGGI', 'SUKA_DISKUSI'],
    kesimpulan: 'BAHASA_KUAT',
    penjelasan: 'Nilai bahasa tinggi dan hobi membaca/diskusi -> kekuatan di bidang bahasa.',
  ),
  Aturan(
    id: 'R08',
    premis: ['MINAT_PRAKTIK_TINGGI', 'HOBI_TEKNIS'],
    kesimpulan: 'TEKNIS_KUAT',
    penjelasan: 'Minat praktik tinggi dan hobi teknis/ngoprek -> kekuatan di bidang teknis.',
  ),
  Aturan(
    id: 'R09',
    premis: ['INFORMATIKA_TINGGI', 'MINAT_PRAKTIK_TINGGI'],
    kesimpulan: 'KOMPUTER_KUAT',
    penjelasan: 'Nilai Informatika tinggi dan minat praktik tinggi -> kekuatan di bidang komputer.',
  ),
  Aturan(
    id: 'R10',
    premis: ['TEKNIS_KUAT', 'INFORMATIKA_TINGGI'],
    kesimpulan: 'KOMPUTER_KUAT',
    penjelasan: 'Kekuatan teknis ditambah nilai Informatika tinggi -> kekuatan di bidang komputer.',
  ),
  Aturan(
    id: 'R11',
    premis: ['MINAT_PRAKTIK_TINGGI', 'SENI_TINGGI'],
    kesimpulan: 'GRAFIS_KUAT',
    penjelasan: 'Minat praktik tinggi dan nilai Seni tinggi -> kekuatan di bidang grafis/desain.',
  ),
  Aturan(
    id: 'R12',
    premis: ['MINAT_PRAKTIK_TINGGI', 'HOBI_GAMBAR'],
    kesimpulan: 'GRAFIS_KUAT',
    penjelasan: 'Minat praktik tinggi dan hobi menggambar/desain -> kekuatan di bidang grafis/desain.',
  ),
  Aturan(
    id: 'R13',
    premis: ['MTK_TINGGI', 'MINAT_EKONOMI'],
    kesimpulan: 'EKONOMI_KUAT',
    penjelasan: 'Nilai Matematika tinggi dan minat ekonomi/bisnis -> kekuatan di bidang ekonomi.',
  ),
  Aturan(
    id: 'R14',
    premis: ['IPS_TINGGI', 'MINAT_EKONOMI'],
    kesimpulan: 'EKONOMI_KUAT',
    penjelasan: 'Nilai IPS tinggi dan minat ekonomi/bisnis -> kekuatan di bidang ekonomi.',
  ),
  Aturan(
    id: 'R15',
    premis: ['TEKNIS_KUAT', 'ORIENTASI_KERJA'],
    kesimpulan: 'SIAP_KERJA_TEKNIS',
    penjelasan: 'Kekuatan teknis dan orientasi langsung kerja -> siap ke jalur kejuruan teknis.',
  ),

  // --- Tahap 2: kombinasi kekuatan + minat/orientasi -> jurusan (prioritas) ---
  Aturan(
    id: 'R16',
    premis: ['EKONOMI_KUAT', 'MINAT_PRAKTIK_TINGGI'],
    kesimpulan: 'SMK_AKUNTANSI',
    penjelasan: 'Kekuatan ekonomi dengan minat praktik -> rekomendasi SMK Akuntansi dan Bisnis.',
  ),
  Aturan(
    id: 'R17',
    premis: ['EKONOMI_KUAT', 'MINAT_TEORI_TINGGI'],
    kesimpulan: 'SMA_IPS',
    penjelasan: 'Kekuatan ekonomi dengan minat teori -> rekomendasi SMA Peminatan IPS.',
  ),
  Aturan(
    id: 'R18',
    premis: ['EKONOMI_KUAT', 'ORIENTASI_KULIAH'],
    kesimpulan: 'SMA_IPS',
    penjelasan: 'Kekuatan ekonomi dengan orientasi kuliah -> rekomendasi SMA Peminatan IPS.',
  ),
  Aturan(
    id: 'R19',
    premis: ['SAINS_KUAT', 'MINAT_TEORI_TINGGI'],
    kesimpulan: 'SMA_IPA',
    penjelasan: 'Kekuatan sains dengan minat teori -> rekomendasi SMA Peminatan MIPA (IPA).',
  ),
  Aturan(
    id: 'R20',
    premis: ['KOMPUTER_KUAT', 'ORIENTASI_KERJA'],
    kesimpulan: 'SMK_TKJ',
    penjelasan: 'Kekuatan komputer dengan orientasi kerja -> rekomendasi SMK Teknik Komputer dan Jaringan.',
  ),
  Aturan(
    id: 'R21',
    premis: ['GRAFIS_KUAT', 'ORIENTASI_KERJA'],
    kesimpulan: 'SMK_DKV',
    penjelasan: 'Kekuatan grafis dengan orientasi kerja -> rekomendasi SMK Desain Komunikasi Visual.',
  ),
  Aturan(
    id: 'R22',
    premis: ['SOSIAL_KUAT', 'MINAT_TEORI_TINGGI'],
    kesimpulan: 'SMA_IPS',
    penjelasan: 'Kekuatan sosial dengan minat teori -> rekomendasi SMA Peminatan IPS.',
  ),

  // --- Tahap 3: kekuatan dominan -> jurusan (jalur cadangan) ---
  Aturan(
    id: 'R23',
    premis: ['SAINS_KUAT'],
    kesimpulan: 'SMA_IPA',
    penjelasan: 'Kekuatan sains dominan -> rekomendasi SMA Peminatan MIPA (IPA).',
  ),
  Aturan(
    id: 'R24',
    premis: ['SOSIAL_KUAT'],
    kesimpulan: 'SMA_IPS',
    penjelasan: 'Kekuatan sosial dominan -> rekomendasi SMA Peminatan IPS.',
  ),
  Aturan(
    id: 'R25',
    premis: ['BAHASA_KUAT'],
    kesimpulan: 'SMA_BAHASA',
    penjelasan: 'Kekuatan bahasa dominan -> rekomendasi SMA Peminatan Bahasa.',
  ),
  Aturan(
    id: 'R26',
    premis: ['KOMPUTER_KUAT'],
    kesimpulan: 'SMK_TKJ',
    penjelasan: 'Kekuatan komputer dominan -> rekomendasi SMK Teknik Komputer dan Jaringan.',
  ),
  Aturan(
    id: 'R27',
    premis: ['GRAFIS_KUAT'],
    kesimpulan: 'SMK_DKV',
    penjelasan: 'Kekuatan grafis dominan -> rekomendasi SMK Desain Komunikasi Visual.',
  ),
  Aturan(
    id: 'R28',
    premis: ['EKONOMI_KUAT'],
    kesimpulan: 'SMK_AKUNTANSI',
    penjelasan: 'Kekuatan ekonomi dominan -> rekomendasi SMK Akuntansi dan Bisnis.',
  ),
  Aturan(
    id: 'R29',
    premis: ['SIAP_KERJA_TEKNIS'],
    kesimpulan: 'SMK_TEKNOLOGI',
    penjelasan: 'Siap kerja teknis -> rekomendasi SMK Teknik Mesin / Otomotif.',
  ),
  Aturan(
    id: 'R30',
    premis: ['TEKNIS_KUAT'],
    kesimpulan: 'SMK_TEKNOLOGI',
    penjelasan: 'Kekuatan teknis dominan (belum mengarah ke komputer/grafis) -> rekomendasi SMK Teknik Mesin / Otomotif.',
  ),
];
