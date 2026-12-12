import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../logika/fc/basis_pengetahuan.dart';
import '../data/model.dart';
import 'auth.dart';

// ============================================================================
// RIWAYAT KONSULTASI PERSISTEN (per akun, di HP)
// Masalah lama: riwayat cuma disimpan di variabel List di memori
// (riwayatLokal di app_data.dart), jadi hilang setiap proses aplikasi
// mati / debug di-stop & run ulang / HP restart.
// Sekarang setiap hasil konsultasi ditulis ke SharedPreferences:
// - Kuncinya per akun: riwayat_<email login>, jadi akun A tidak melihat
//   riwayat akun B, dan logout TIDAK menghapusnya - login lagi dengan
//   email yang sama, riwayatnya balik lagi.
// - Yang disimpan kode jurusan + id aturan saja; objek Jurusan/Aturan
//   dibangun ulang dari basis_pengetahuan.dart saat dimuat.
// Riwayat hanya hilang kalau data aplikasi dihapus / app di-uninstall.
// ============================================================================

class RiwayatService {
  static String get _kunci {
    final email =
        AuthService.penggunaAktif?.email.trim().toLowerCase() ?? 'tamu';
    return 'riwayat_$email';
  }

  static Map<String, dynamic> _keJson(HasilKonsultasi h) => {
        'namaSiswa': h.namaSiswa,
        'kodeUtama': h.rekomendasiUtama?.kode,
        'kodeAlternatif': h.alternatif.map((j) => j.kode).toList(),
        'faktaAkhir': h.faktaAkhir.toList(),
        'aturanTerpicu': h.aturanTerpicu.map((a) => a.id).toList(),
        'waktu': h.waktu.toIso8601String(),
      };

  static HasilKonsultasi _dariJson(Map<String, dynamic> j) {
    Jurusan? cariJurusan(dynamic kode) =>
        kode == null ? null : jurusanByKode(kode as String);
    return HasilKonsultasi(
      namaSiswa: j['namaSiswa'] ?? '',
      rekomendasiUtama: cariJurusan(j['kodeUtama']),
      alternatif: [
        for (final k in (j['kodeAlternatif'] as List? ?? []))
          if (cariJurusan(k) != null) cariJurusan(k)!,
      ],
      faktaAkhir: {
        for (final f in (j['faktaAkhir'] as List? ?? [])) f as String,
      },
      aturanTerpicu: [
        for (final id in (j['aturanTerpicu'] as List? ?? []))
          for (final a in daftarAturan)
            if (a.id == id) a,
      ],
      waktu: DateTime.tryParse(j['waktu'] ?? '') ?? DateTime.now(),
    );
  }

  /// Simpan 1 hasil konsultasi baru (paling atas = paling baru).
  static Future<void> simpan(HasilKonsultasi h) async {
    // Akun demo tidak menyimpan riwayat sama sekali.
    if (AuthService.apakahDemo) return;
    final daftar = await muat();
    daftar.insert(0, h);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _kunci,
      jsonEncode(daftar.map(_keJson).toList()),
    );
  }

  /// Muat semua riwayat milik akun yang sedang login.
  static Future<List<HasilKonsultasi>> muat() async {
    // Akun demo selalu kosong, termasuk sisa data demo lama.
    if (AuthService.apakahDemo) return [];
    final prefs = await SharedPreferences.getInstance();
    final mentah = prefs.getString(_kunci);
    if (mentah == null) return [];
    try {
      return [
        for (final e in jsonDecode(mentah) as List)
          _dariJson(e as Map<String, dynamic>),
      ];
    } catch (_) {
      return [];
    }
  }
}
