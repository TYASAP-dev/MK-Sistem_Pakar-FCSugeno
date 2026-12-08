import '../models/models.dart';

// ============================================================================
// DATA BERSAMA APLIKASI: riwayat lokal + konstanta judul & kelompok
// ============================================================================

// Riwayat konsultasi selama aplikasi berjalan (versi sederhana).
// Versi lanjutan: ambil dari API get_riwayat.php.
final List<HasilKonsultasi> riwayatLokal = [];

const String judulSkripsi =
    'Implementasi Metode Forward Chaining pada Sistem Pakar Rekomendasi '
    'Pemilihan Jalur dan Jurusan SMA/SMK Berbasis Mobile';

const List<String> anggotaKelompok = [
  'Maulana Khadafi',
  'Muhammad Aditya Saputra',
  'Muhammad Aldiansyah',
];
