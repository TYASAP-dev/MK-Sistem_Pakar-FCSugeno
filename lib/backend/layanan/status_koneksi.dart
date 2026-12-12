import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';

// ============================================================================
// STATUS KONEKSI INTERNET (ringan)
// - Cek koneksi tiap 5 detik dengan DNS lookup ke host Supabase.
//   DNS lookup itu paket data sangat kecil (bukan download), jadi
//   tidak berat dan tidak boros kuota.
// - Satu timer dipakai bersama semua avatar (hitung referensi),
//   bukan satu timer per avatar.
// - Hasilnya: online (true) / tidak ada internet (false), dipakai
//   dot status di foto profil: hijau = online, merah = offline.
// Tujuan file: lib/services/status_koneksi_service.dart (file baru)
// ============================================================================

class StatusKoneksiService {
  static const _host = 'uqsuxoneqttzfqgpulkn.supabase.co';
  static const _jeda = Duration(seconds: 5);

  /// true = terhubung internet, false = tidak ada internet.
  static final ValueNotifier<bool> online = ValueNotifier<bool>(true);

  static Timer? _timer;
  static int _pemakai = 0;
  static bool _sedangCek = false;

  /// Mulai memantau (panggil dari initState). Aman dipanggil
  /// berkali-kali; timer hanya dibuat sekali.
  static void mulai() {
    _pemakai++;
    if (_timer != null) return;
    _cek();
    _timer = Timer.periodic(_jeda, (_) => _cek());
  }

  /// Berhenti memantau kalau sudah tidak ada yang memakai
  /// (panggil dari dispose).
  static void berhenti() {
    if (_pemakai > 0) _pemakai--;
    if (_pemakai == 0) {
      _timer?.cancel();
      _timer = null;
    }
  }

  /// Cek koneksi saat itu juga (tombol "Coba Lagi" pada popup
  /// internet terputus). Mengembalikan true kalau sudah online.
  static Future<bool> cekSekarang() async {
    await _cek();
    return online.value;
  }

  static Future<void> _cek() async {
    if (_sedangCek) return;
    _sedangCek = true;
    try {
      final hasil =
          await InternetAddress.lookup(_host).timeout(
        const Duration(seconds: 3),
      );
      online.value = hasil.isNotEmpty && hasil.first.rawAddress.isNotEmpty;
    } catch (_) {
      // SocketException / timeout = tidak ada internet.
      online.value = false;
    } finally {
      _sedangCek = false;
    }
  }
}
