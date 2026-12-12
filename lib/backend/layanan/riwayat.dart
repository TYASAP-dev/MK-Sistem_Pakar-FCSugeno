import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../data/model.dart';
import '../logika/fc/basis_pengetahuan.dart';
import 'api.dart';
import 'auth.dart';

// ============================================================================
// RIWAYAT KONSULTASI 100% DARI DATABASE (Supabase)
// Riwayat TIDAK lagi disimpan di HP. Halaman Riwayat, Beranda, dan
// statistik Profil semuanya membaca lewat RPC ambil_riwayat_konsultasi
// (lihat 13_riwayat_dari_database.sql), jadi:
// - baris yang dihapus di database ikut hilang di aplikasi,
// - logout/login dan ganti HP riwayatnya tetap ada,
// - tidak ada salinan lokal yang bisa basi / tidak sinkron.
//
// Salinan lama di SharedPreferences (kunci riwayat_<email> dari versi
// sebelumnya) dihapus sekali saat muat() pertama kali dipanggil, supaya
// riwayat lama yang sudah dihapus di database tidak tampil lagi.
// Session login, tema, dan cache foto profil tetap lokal (bukan riwayat).
// ============================================================================

class RiwayatService {
  static bool _salinanLokalSudahDibersihkan = false;

  /// Hapus semua kunci riwayat lokal versi lama (riwayat_<email>).
  /// Hanya jalan sekali per proses aplikasi; setelah itu tidak ada lagi
  /// yang menulis kunci tersebut.
  static Future<void> _bersihkanSalinanLokalLama() async {
    if (_salinanLokalSudahDibersihkan) return;
    _salinanLokalSudahDibersihkan = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      for (final kunci in prefs.getKeys().toList()) {
        if (kunci.startsWith('riwayat_')) {
          await prefs.remove(kunci);
        }
      }
    } catch (_) {
      // Gagal membersihkan tidak boleh menggagalkan pemuatan riwayat DB.
    }
  }

  static Jurusan? _jurusanDariJson(dynamic mentah) {
    if (mentah == null) return null;
    final j = Map<String, dynamic>.from(mentah as Map);
    // Utamakan data dari database; basis pengetahuan lokal hanya cadangan
    // kalau ada field kosong.
    final cadangan = jurusanByKode(j['kode'] ?? '');
    return Jurusan(
      kode: j['kode'] ?? cadangan?.kode ?? '',
      jalur: j['jalur'] ?? cadangan?.jalur ?? '',
      nama: j['nama'] ?? cadangan?.nama ?? '',
      rumpun: j['rumpun'] ?? cadangan?.rumpun ?? '',
      deskripsi: j['deskripsi'] ?? cadangan?.deskripsi ?? '',
      prospek: j['prospek_karier'] ?? cadangan?.prospek ?? '',
    );
  }

  static HasilKonsultasi _dariJson(Map<String, dynamic> j) {
    final alternatif = <Jurusan>[
      for (final e in (j['rekomendasi_alternatif'] as List? ?? []))
        if (_jurusanDariJson(e) != null) _jurusanDariJson(e)!,
    ];
    // Kalau tabel alternatif kosong tapi kolom jurusan_alternatif terisi,
    // pakai itu supaya tampilan tetap lengkap.
    if (alternatif.isEmpty && j['jurusan_alternatif'] != null) {
      final alt = _jurusanDariJson(j['jurusan_alternatif']);
      if (alt != null) alternatif.add(alt);
    }
    return HasilKonsultasi(
      namaSiswa: j['nama_siswa'] ?? '',
      rekomendasiUtama: _jurusanDariJson(j['jurusan_utama']),
      alternatif: alternatif,
      faktaAkhir: {
        for (final e in (j['fakta'] as List? ?? []))
          (e as Map)['kode'] as String,
      },
      aturanTerpicu: [
        for (final e in (j['aturan_terpicu'] as List? ?? []))
          for (final a in daftarAturan)
            if (a.id == (e as Map)['kode']) a,
      ],
      waktu: DateTime.tryParse(j['dibuat_pada'] ?? '')?.toLocal() ??
          DateTime.now(),
      skorSugeno: (j['skor_sugeno'] as num?)?.toDouble(),
      kategoriSugeno: j['kategori_sugeno'] as String?,
      peringkatTopsis: [
        for (final e in (j['peringkat_topsis'] as List? ?? []))
          PeringkatTopsis(
            kode: (e as Map)['kode_jurusan'] ?? '',
            nama: e['nama_jurusan'] ?? '',
            nilaiVi: (e['nilai_vi'] as num?)?.toDouble() ?? 0,
            peringkat: (e['peringkat'] as num?)?.toInt() ?? 0,
          ),
      ],
    );
  }

  /// Muat semua riwayat milik akun yang sedang login, langsung dari
  /// database (terbaru dulu). Akun demo selalu kosong karena memang
  /// tidak pernah menyimpan apa pun.
  ///
  /// Melempar Exception kalau tidak ada internet / server gagal, supaya
  /// layar bisa menampilkan pesan jujur + tombol coba lagi, bukan
  /// berpura-pura riwayatnya kosong.
  static Future<List<HasilKonsultasi>> muat() async {
    await _bersihkanSalinanLokalLama();
    if (AuthService.apakahDemo) return [];
    final idPengguna = AuthService.penggunaAktif?.id;
    if (idPengguna == null) return [];

    final res = await http
        .post(
          Uri.parse(
              '${ApiService.supabaseUrl}/rest/v1/rpc/ambil_riwayat_konsultasi'),
          headers: {
            'apikey': ApiService.supabaseAnonKey,
            'Authorization': 'Bearer ${ApiService.supabaseAnonKey}',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({'p_id_pengguna': idPengguna}),
        )
        .timeout(const Duration(seconds: 8));
    if (res.statusCode >= 300) {
      throw Exception('HTTP ${res.statusCode}');
    }
    final List data = jsonDecode(res.body);
    return [
      for (final e in data) _dariJson(e as Map<String, dynamic>),
    ];
  }
}
