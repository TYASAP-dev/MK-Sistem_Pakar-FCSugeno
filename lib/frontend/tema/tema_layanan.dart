import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ============================================================================
// MODE TEMA APLIKASI: Terang / Gelap / Ikuti Sistem
// - Pilihan disimpan persisten di SharedPreferences kunci `mode_tema`
//   (nilai: terang / gelap / sistem), default Ikuti Sistem.
// - `mode` adalah ValueNotifier: MaterialApp mendengarkannya, jadi
//   tema langsung berubah tanpa restart, termasuk splash/login.
// - Pintasan di Beranda hanya toggle Terang <-> Gelap (mode
//   eksplisit); pilihan 3 mode ada di Profil > Tema Aplikasi.
// Tujuan file: lib/services/tema_service.dart (file baru)
// ============================================================================

class TemaService {
  static const _kunci = 'mode_tema';

  static final ValueNotifier<ThemeMode> mode =
      ValueNotifier<ThemeMode>(ThemeMode.system);

  /// Muat pilihan tersimpan. Dipanggil sekali di main() sebelum runApp.
  static Future<void> muat() async {
    final prefs = await SharedPreferences.getInstance();
    mode.value = switch (prefs.getString(_kunci)) {
      'terang' => ThemeMode.light,
      'gelap' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  /// Tetapkan mode dan simpan persisten.
  static Future<void> atur(ThemeMode modeBaru) async {
    mode.value = modeBaru;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _kunci,
      switch (modeBaru) {
        ThemeMode.light => 'terang',
        ThemeMode.dark => 'gelap',
        ThemeMode.system => 'sistem',
      },
    );
  }

  /// Pintasan Beranda: balik Terang <-> Gelap berdasarkan kecerahan
  /// efektif yang sedang tampil (penting saat mode Ikuti Sistem).
  static Future<void> toggleTerangGelap(Brightness kecerahanEfektif) {
    return atur(
      kecerahanEfektif == Brightness.dark
          ? ThemeMode.light
          : ThemeMode.dark,
    );
  }

  /// Label Bahasa Indonesia untuk keterangan menu Profil.
  static String get labelModeAktif => switch (mode.value) {
        ThemeMode.light => 'Terang',
        ThemeMode.dark => 'Gelap',
        ThemeMode.system => 'Ikuti Sistem',
      };
}
