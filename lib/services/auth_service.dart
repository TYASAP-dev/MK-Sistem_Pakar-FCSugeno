import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

// ============================================================================
// LAYANAN AUTENTIKASI LOKAL (register, login, logout, sesi)
// - Akun yang didaftarkan tersimpan PERSISTEN di HP (SharedPreferences),
//   jadi tetap bisa dipakai login setelah aplikasi ditutup/dibuka lagi.
// - Login bersifat WAJIB: gerbangnya ada di main.dart (AuthGate) - selama
//   belum ada sesi aktif, pengguna hanya bisa membuka Login/Register.
// - Tersedia 1 akun demo untuk keperluan presentasi:
//     email: demo@sispakar.id   password: demo1234
// CATATAN KEAMANAN: password tersimpan apa adanya (plain text) karena ini
// aplikasi tugas kuliah yang berjalan offline. Untuk produksi, password
// wajib di-hash dan autentikasi dilakukan di server (API + database).
// ============================================================================

class AkunPengguna {
  final String nama;
  final String email;
  final String noHp;
  final String password;

  const AkunPengguna({
    required this.nama,
    required this.email,
    required this.noHp,
    required this.password,
  });

  Map<String, dynamic> toJson() => {
        'nama': nama,
        'email': email,
        'noHp': noHp,
        'password': password,
      };

  factory AkunPengguna.fromJson(Map<String, dynamic> j) => AkunPengguna(
        nama: j['nama'] ?? '',
        email: j['email'] ?? '',
        noHp: j['noHp'] ?? '',
        password: j['password'] ?? '',
      );
}

class AuthService {
  static const _keyAkun = 'daftar_akun';
  static const _keySesi = 'sesi_email';

  static const akunDemo = AkunPengguna(
    nama: 'Siswa Demo',
    email: 'demo@sispakar.id',
    noHp: '081234567890',
    password: 'demo1234',
  );

  /// Pengguna yang sedang login (diisi saat login / sesi dipulihkan).
  static AkunPengguna? penggunaAktif;

  static Future<List<AkunPengguna>> _semuaAkun() async {
    final prefs = await SharedPreferences.getInstance();
    final mentah = prefs.getString(_keyAkun);
    final daftar = <AkunPengguna>[akunDemo];
    if (mentah != null) {
      for (final e in jsonDecode(mentah) as List) {
        daftar.add(AkunPengguna.fromJson(e as Map<String, dynamic>));
      }
    }
    return daftar;
  }

  /// Daftar akun. Mengembalikan pesan error, atau null kalau berhasil.
  static Future<String?> register(AkunPengguna akun) async {
    final semua = await _semuaAkun();
    final emailBaru = akun.email.trim().toLowerCase();
    final sudahAda =
        semua.any((a) => a.email.trim().toLowerCase() == emailBaru);
    if (sudahAda) return 'Email sudah terdaftar, silakan login';

    final prefs = await SharedPreferences.getInstance();
    final mentah = prefs.getString(_keyAkun);
    final daftar = mentah == null
        ? <Map<String, dynamic>>[]
        : (jsonDecode(mentah) as List).cast<Map<String, dynamic>>();
    daftar.add(akun.toJson());
    await prefs.setString(_keyAkun, jsonEncode(daftar));
    return null;
  }

  /// Login. Mengembalikan pesan error, atau null kalau berhasil
  /// (sekaligus mengisi [penggunaAktif] dan menyimpan sesi).
  static Future<String?> login(String email, String password) async {
    final semua = await _semuaAkun();
    for (final a in semua) {
      if (a.email.trim().toLowerCase() == email.trim().toLowerCase()) {
        if (a.password != password) return 'Password salah';
        penggunaAktif = a;
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_keySesi, a.email);
        return null;
      }
    }
    return 'Email tidak terdaftar, silakan register dulu';
  }

  /// Pulihkan sesi saat aplikasi dibuka: true kalau masih ada yang login.
  static Future<bool> pulihkanSesi() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString(_keySesi);
    if (email == null) return false;
    final semua = await _semuaAkun();
    for (final a in semua) {
      if (a.email.toLowerCase() == email.toLowerCase()) {
        penggunaAktif = a;
        return true;
      }
    }
    return false;
  }

  static Future<void> logout() async {
    penggunaAktif = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keySesi);
  }
}
