import 'dart:convert';

import 'package:http/http.dart' as http;

import '../logika/topsis/mesin_topsis.dart';
import '../data/model.dart';

// ============================================================================
// KOMUNIKASI KE SUPABASE (database online, PostgreSQL + REST API)
// Aplikasi tetap bisa jalan tanpa internet (mode offline, pakai
// basis_pengetahuan.dart lokal). API dipakai untuk mengambil daftar jurusan
// dari database dan menyimpan hasil konsultasi.
//
// Publishable key di bawah AMAN tertanam di aplikasi selama Row Level
// Security aktif: tabel referensi hanya bisa dibaca, konsultasi hanya bisa diisi lewat RPC
// simpan_konsultasi, dan tabel akun_pengguna hanya bisa
// diakses lewat RPC daftar/masuk (lihat
// 12_migrasi_nama_database.sql).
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
              '$supabaseUrl/rest/v1/fc_jurusan?select=*&aktif=eq.true&order=urutan.asc'),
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
    // RPC ini mengisi konsultasi sekaligus tabel relasinya
    // (konsultasi_fakta, konsultasi_aturan_terpicu, dan
    // konsultasi_rekomendasi_alternatif) dalam satu transaksi.
    final res = await http
        .post(
          Uri.parse(
              '$supabaseUrl/rest/v1/rpc/simpan_konsultasi'),
          headers: _headers,
          body: jsonEncode({
            'p_id_pengguna': penggunaId,
            'p_nama_siswa': h.namaSiswa,
            // null (bukan string kosong) supaya foreign key-nya valid
            'p_jurusan_utama': h.rekomendasiUtama?.kode,
            'p_jurusan_alternatif':
                h.alternatif.isEmpty ? null : h.alternatif.first.kode,
            'p_daftar_jurusan_alternatif':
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
