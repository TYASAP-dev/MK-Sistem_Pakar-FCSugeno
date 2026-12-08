import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/models.dart';

// ============================================================================
// KOMUNIKASI KE SUPABASE (database online, PostgreSQL + REST API)
// Menggantikan mode Laragon/PHP: aplikasi sekarang langsung memanggil
// REST API Supabase, jadi database online 24 jam tanpa laptop menyala.
// Aplikasi TETAP BISA jalan tanpa internet (mode offline, pakai
// knowledge_base.dart lokal). API dipakai untuk mengambil daftar jurusan
// dari database dan menyimpan hasil konsultasi.
//
// CARA ISI KONFIGURASI (lihat PANDUAN_SUPABASE.md):
// 1. Buat project di supabase.com, jalankan database/supabase_schema.sql
//    di SQL Editor project tersebut.
// 2. Settings -> API: salin "Project URL" dan "anon public" key ke bawah.
// Anon key AMAN tertanam di aplikasi selama Row Level Security aktif
// (sudah diatur di supabase_schema.sql) - yang TIDAK BOLEH dibagikan
// adalah service_role key.
// Setelah mengganti konstanta di bawah, lakukan HOT RESTART.
// ============================================================================

class ApiService {
  // Project URL sudah terisi dari dashboard Supabase user (2026-12-08).
  // TODO: anon key isi dari Supabase Dashboard -> Settings -> API.
  static const String supabaseUrl = 'https://uqsuxoneqttzfqgpulkn.supabase.co';
  static const String supabaseAnonKey = 'sb_publishable_lgmLODnb4TpgzrDQrVUsjg_3RAlvMLK';

  static Map<String, String> get _headers => {
        'apikey': supabaseAnonKey,
        'Authorization': 'Bearer $supabaseAnonKey',
        'Content-Type': 'application/json',
      };

  static Future<List<Jurusan>> ambilJurusan() async {
    final res = await http
        .get(
          Uri.parse('$supabaseUrl/rest/v1/jurusan?select=*&order=kode.asc'),
          headers: _headers,
        )
        .timeout(const Duration(seconds: 8));
    if (res.statusCode != 200) throw Exception('HTTP ${res.statusCode}');
    final List data = jsonDecode(res.body);
    return data.map((e) => Jurusan.fromJson(e)).toList();
  }

  static Future<void> simpanHasil(HasilKonsultasi h) async {
    final res = await http
        .post(
          Uri.parse('$supabaseUrl/rest/v1/hasil_konsultasi'),
          headers: {..._headers, 'Prefer': 'return=minimal'},
          body: jsonEncode({
            'nama_siswa': h.namaSiswa,
            // null (bukan string kosong) supaya foreign key-nya valid
            'kode_jurusan': h.rekomendasiUtama?.kode,
            'fakta': h.faktaAkhir.toList(),
            'aturan_terpicu': h.aturanTerpicu.map((a) => a.id).toList(),
          }),
        )
        .timeout(const Duration(seconds: 8));
    if (res.statusCode >= 300) {
      throw Exception('HTTP ${res.statusCode}: ${res.body}');
    }
  }
}
