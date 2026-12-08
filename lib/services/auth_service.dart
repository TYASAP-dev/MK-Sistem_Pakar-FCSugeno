import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'api_service.dart';

// ============================================================================
// AUTENTIKASI ONLINE VIA SUPABASE (tabel public.pengguna)
// - Register: INSERT akun baru ke tabel pengguna di Supabase.
// - Login: SELECT akun dari Supabase berdasarkan email, cek password.
// - Sesi: hanya email + cache profil yang disimpan di HP (SharedPreferences)
//   supaya aplikasi bisa memulihkan login saat dibuka lagi. Akunnya sendiri
//   TIDAK lagi disimpan lokal - sumber kebenarannya ada di database.
// - Akun demo tetap lokal/hardcode untuk presentasi, tidak masuk database.
// SYARAT: jalankan database/pengguna_supabase.sql di SQL Editor Supabase,
// dan isi anon key di api_service.dart. Tanpa itu register/login akan
// mengembalikan pesan error koneksi.
// CATATAN KEAMANAN (tugas): password tersimpan plain text dan policy tabel
// ini terbuka untuk anon key, sama seperti tabel lain di project ini.
// Untuk produksi WAJIB pakai Supabase Auth + hash password, bukan tabel ini.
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

  // Format lokal (cache sesi di HP)
  Map<String, dynamic> toJson() => {
        'nama': nama,
        'email': email,
        'noHp': noHp,
        'password': password,
      };

  // Format database Supabase (kolom no_hp pakai underscore)
  Map<String, dynamic> toDbJson() => {
        'nama': nama,
        'email': email.trim().toLowerCase(),
        'no_hp': noHp,
        'password': password,
      };

  factory AkunPengguna.fromJson(Map<String, dynamic> j) => AkunPengguna(
        nama: j['nama'] ?? '',
        email: j['email'] ?? '',
        // Terima dua-duanya: 'noHp' dari cache lokal, 'no_hp' dari Supabase
        noHp: j['noHp'] ?? j['no_hp'] ?? '',
        password: j['password'] ?? '',
      );
}

class AuthService {
  static const _keySesi = 'sesi_email';
  static const _keyCacheAkun = 'sesi_akun_json';

  static const akunDemo = AkunPengguna(
    nama: 'Siswa Demo',
    email: 'demo@sispakar.id',
    noHp: '081234567890',
    password: 'demo1234',
  );

  static AkunPengguna? penggunaAktif;

  static Map<String, String> get _headers => {
        'apikey': ApiService.supabaseAnonKey,
        'Authorization': 'Bearer ${ApiService.supabaseAnonKey}',
        'Content-Type': 'application/json',
      };

  static Uri _uriPengguna(String email) => Uri.parse(
        '${ApiService.supabaseUrl}/rest/v1/pengguna'
        '?select=*&email=eq.${Uri.encodeComponent(email.trim().toLowerCase())}',
      );

  static Future<AkunPengguna?> _cariDiSupabase(String email) async {
    final res = await http
        .get(_uriPengguna(email), headers: _headers)
        .timeout(const Duration(seconds: 8));
    if (res.statusCode != 200) {
      throw Exception('HTTP ${res.statusCode}');
    }
    final List data = jsonDecode(res.body);
    if (data.isEmpty) return null;
    return AkunPengguna.fromJson(data.first as Map<String, dynamic>);
  }

  static Future<void> _simpanSesi(AkunPengguna akun) async {
    penggunaAktif = akun;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keySesi, akun.email);
    await prefs.setString(_keyCacheAkun, jsonEncode(akun.toJson()));
  }

  /// Register ke Supabase. Mengembalikan pesan error, atau null kalau berhasil.
  static Future<String?> register(AkunPengguna akun) async {
    final email = akun.email.trim().toLowerCase();
    if (email == akunDemo.email) {
      return 'Email sudah terdaftar, silakan login';
    }
    try {
      final sudahAda = await _cariDiSupabase(email);
      if (sudahAda != null) {
        return 'Email sudah terdaftar, silakan login';
      }
      final res = await http
          .post(
            Uri.parse('${ApiService.supabaseUrl}/rest/v1/pengguna'),
            headers: {..._headers, 'Prefer': 'return=minimal'},
            body: jsonEncode(akun.toDbJson()),
          )
          .timeout(const Duration(seconds: 8));
      if (res.statusCode >= 300) {
        // 409 = email unik bentrok (sudah ada yang daftar duluan)
        if (res.statusCode == 409) {
          return 'Email sudah terdaftar, silakan login';
        }
        throw Exception('HTTP ${res.statusCode}');
      }
      return null;
    } catch (_) {
      return 'Tidak bisa konek ke Supabase. Cek internet dan pastikan '
          'anon key di api_service.dart sudah diisi dan file '
          'pengguna_supabase.sql sudah di-Run di SQL Editor.';
    }
  }

  /// Login dari Supabase. Mengembalikan pesan error, atau null kalau berhasil.
  static Future<String?> login(String email, String password) async {
    // Akun demo: cek lokal, tidak perlu database
    if (email.trim().toLowerCase() == akunDemo.email) {
      if (password != akunDemo.password) return 'Password salah';
      await _simpanSesi(akunDemo);
      return null;
    }
    try {
      final akun = await _cariDiSupabase(email);
      if (akun == null) {
        return 'Email tidak terdaftar, silakan register dulu';
      }
      if (akun.password != password) return 'Password salah';
      await _simpanSesi(akun);
      return null;
    } catch (_) {
      return 'Tidak bisa konek ke Supabase. Cek internet dan anon key-nya ya.';
    }
  }

  /// Pulihkan sesi saat aplikasi dibuka.
  static Future<bool> pulihkanSesi() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString(_keySesi);
    if (email == null) return false;
    if (email.toLowerCase() == akunDemo.email) {
      penggunaAktif = akunDemo;
      return true;
    }
    try {
      final akun = await _cariDiSupabase(email);
      if (akun != null) {
        penggunaAktif = akun;
        return true;
      }
      return false;
    } catch (_) {
      // Offline: pakai cache profil terakhir supaya tetap bisa masuk
      final mentah = prefs.getString(_keyCacheAkun);
      if (mentah == null) return false;
      penggunaAktif =
          AkunPengguna.fromJson(jsonDecode(mentah) as Map<String, dynamic>);
      return true;
    }
  }

  static Future<void> logout() async {
    penggunaAktif = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keySesi);
    await prefs.remove(_keyCacheAkun);
  }
}
