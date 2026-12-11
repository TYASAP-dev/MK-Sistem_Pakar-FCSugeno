import 'dart:convert';

import 'package:http/http.dart' as http;

import '../logic/topsis.dart';
import '../models/models.dart';

// ============================================================================
// KOMUNIKASI KE SUPABASE (database online, PostgreSQL + REST API)
// Aplikasi tetap bisa jalan tanpa internet (mode offline, pakai
// knowledge_base.dart lokal). API dipakai untuk mengambil daftar jurusan
// dari database dan menyimpan hasil konsultasi.
//
// Publishable key di bawah AMAN tertanam di aplikasi selama Row Level
// Security aktif: tabel referensi hanya bisa dibaca, riwayat_konsultasi hanya bisa diisi lewat RPC
// simpan_riwayat_konsultasi, dan tabel akun_pengguna hanya bisa
// diakses lewat RPC registrasi/login (lihat
// 04_nama_database_bahasa_indonesia.sql).
// Yang TIDAK BOLEH tertanam/dibagikan adalah secret key (sb_secret_...).
// ============================================================================

class ApiService {
  static const String supabaseUrl = 'https://uqsuxoneqttzfqgpulkn.supabase.co';
  static const String supabaseAnonKey =
      'sb_publishable_lgmLODnb4TpgzrDQrVUsjg_3RAlvMLK';

  static Map<String, String> get _headers => {
        'apikey': supabaseAnonKey,
        'Authorization': 'Bearer $supabaseAnonKey',
        'Content-Type': 'application/json',
      };

  static Future<List<Jurusan>> ambilJurusan() async {
    final res = await http
        .get(
          Uri.parse(
              '$supabaseUrl/rest/v1/jurusan_sma_smk?select=*&status_aktif=eq.true&order=urutan_tampil.asc'),
          headers: _headers,
        )
        .timeout(const Duration(seconds: 8));
    if (res.statusCode != 200) throw Exception('HTTP ${res.statusCode}');
    final List data = jsonDecode(res.body);
    return data.map((e) => Jurusan.fromJson(e)).toList();
  }

  /// Simpan hasil konsultasi ke Supabase.
  /// [penggunaId] = id akun yang login (null untuk akun demo/tamu),
  /// supaya riwayat terhubung ke tabel akun_pengguna lewat foreign key.
  static Future<void> simpanHasil(HasilKonsultasi h,
      {int? penggunaId, InputSiswa? input}) async {
    // RPC ini mengisi riwayat_konsultasi sekaligus tabel relasinya
    // (fakta_konsultasi, aturan_terpicu_konsultasi, dan
    // rekomendasi_alternatif_konsultasi) dalam satu transaksi.
    final res = await http
        .post(
          Uri.parse(
              '$supabaseUrl/rest/v1/rpc/simpan_riwayat_konsultasi_lengkap'),
          headers: _headers,
          body: jsonEncode({
            'p_id_akun': penggunaId,
            'p_nama_siswa': h.namaSiswa,
            // null (bukan string kosong) supaya foreign key-nya valid
            'p_kode_jurusan_utama': h.rekomendasiUtama?.kode,
            'p_kode_jurusan_alternatif':
                h.alternatif.isEmpty ? null : h.alternatif.first.kode,
            'p_daftar_kode_jurusan_alternatif':
                h.alternatif.map((j) => j.kode).toList(),
            'p_daftar_kode_fakta_akhir': h.faktaAkhir.toList(),
            'p_daftar_kode_aturan_terpicu':
                h.aturanTerpicu.map((a) => a.id).toList(),
            'p_skor_sugeno': h.skorSugeno,
            'p_kategori_sugeno': h.kategoriSugeno,
            'p_peringkat_topsis': h.peringkatTopsis
                .map((t) => {
                      'kode_jurusan': t.kode,
                      'nilai_vi': t.nilaiVi,
                      'peringkat': t.peringkat,
                    })
                .toList(),
            'p_bobot_kriteria': input == null
                ? []
                : [
                    for (var i = 0; i < 6; i++)
                      {
                        'kode_kriteria': 'K${i + 1}',
                        'bobot': bobotAdaptif(input)[i],
                      }
                  ],
          }),
        )
        .timeout(const Duration(seconds: 8));
    if (res.statusCode >= 300) {
      throw Exception('HTTP ${res.statusCode}: ${res.body}');
    }
  }
}
