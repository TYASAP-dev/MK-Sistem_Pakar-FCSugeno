import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'api_service.dart';

// ============================================================================
// AUTENTIKASI VIA SUPABASE RPC (nama DB bahasa Indonesia)
// - Register: POST /rest/v1/rpc/registrasi_akun_pengguna
// - Login:    POST /rest/v1/rpc/login_akun_pengguna
// Tabel public.akun_pengguna TIDAK bisa lagi dibaca/ditulis langsung pakai
// publishable key, dan password di database hanya berupa hash bcrypt.
// Aplikasi tidak pernah menerima password/hash dari server, dan password
// juga tidak disimpan di HP: cache sesi hanya berisi profil (id, nama,
// email, no_hp, url foto profil).
// - Foto profil: berkasnya di Supabase Storage bucket foto-profil,
//   URL publiknya di akun_pengguna.url_foto_profil dan ikut terbawa
//   saat login (lihat 05_foto_profil_supabase.sql).
// - Akun demo tetap lokal/hardcode untuk presentasi, tidak masuk database.
// SYARAT: jalankan migrasi database sampai
// 05_foto_profil_supabase.sql di SQL Editor Supabase
// sebelum memakai file ini.
// ============================================================================

class AkunPengguna {
  final int? id; // id_akun di tabel akun_pengguna; null untuk akun demo
  final String nama;
  final String email;
  final String noHp;

  // URL publik foto profil di Supabase Storage
  // (akun_pengguna.url_foto_profil). Null = belum pasang foto,
  // atau akun demo yang fotonya hanya lokal di HP.
  final String? urlFotoProfil;

  // Hanya terisi sesaat saat register (dikirim ke RPC), tidak pernah
  // disimpan ke cache sesi dan tidak pernah datang dari server.
  final String password;

  const AkunPengguna({
    this.id,
    required this.nama,
    required this.email,
    required this.noHp,
    this.urlFotoProfil,
    this.password = '',
  });

  AkunPengguna salinDenganUrlFotoProfil(String? url) => AkunPengguna(
        id: id,
        nama: nama,
        email: email,
        noHp: noHp,
        urlFotoProfil: url,
        password: password,
      );

  // Cache sesi di HP: profil saja, TANPA password.
  Map<String, dynamic> toJson() => {
        'id': id,
        'nama': nama,
        'email': email,
        'noHp': noHp,
        'url_foto_profil': urlFotoProfil,
      };

  factory AkunPengguna.fromJson(Map<String, dynamic> j) => AkunPengguna(
        id: ((j['id_akun'] ?? j['id']) as num?)?.toInt(),
        nama: j['nama_lengkap'] ?? j['full_name'] ?? j['nama'] ?? '',
        email: j['alamat_email'] ?? j['email'] ?? '',
        // 'noHp' dari cache lokal, 'nomor_telepon' dari Supabase
        noHp: j['noHp'] ?? j['nomor_telepon'] ?? j['phone_number'] ?? '',
        urlFotoProfil: j['url_foto_profil'] as String?,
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

  /// true kalau yang login akun demo. Akun demo murni untuk mencoba:
  /// tidak terhubung database, tidak menyimpan riwayat, dan tidak
  /// bisa mengubah profil/foto.
  static bool get apakahDemo =>
      penggunaAktif?.email.trim().toLowerCase() == akunDemo.email;

  static Map<String, String> get _headers => {
        'apikey': ApiService.supabaseAnonKey,
        'Authorization': 'Bearer ${ApiService.supabaseAnonKey}',
        'Content-Type': 'application/json',
      };

  static Future<void> _simpanSesi(AkunPengguna akun) async {
    penggunaAktif = akun;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keySesi, akun.email);
    await prefs.setString(_keyCacheAkun, jsonEncode(akun.toJson()));
  }

  /// Register lewat RPC. Mengembalikan pesan error, atau null kalau berhasil.
  static Future<String?> register(AkunPengguna akun) async {
    final email = akun.email.trim().toLowerCase();
    if (email == akunDemo.email) {
      return 'Email sudah terdaftar, silakan login';
    }
    try {
      final res = await http
          .post(
            Uri.parse(
                '${ApiService.supabaseUrl}/rest/v1/rpc/registrasi_akun_pengguna'),
            headers: _headers,
            body: jsonEncode({
              'p_nama_lengkap': akun.nama.trim(),
              'p_alamat_email': email,
              'p_nomor_telepon': akun.noHp.trim(),
              'p_kata_sandi': akun.password,
            }),
          )
          .timeout(const Duration(seconds: 8));
      if (res.statusCode >= 300) {
        if (res.body.contains('ALAMAT_EMAIL_SUDAH_TERDAFTAR')) {
          return 'Email sudah terdaftar, silakan login';
        }
        if (res.body.contains('KATA_SANDI_TERLALU_PENDEK')) {
          return 'Password minimal 6 karakter';
        }
        if (res.body.contains('NOMOR_TELEPON_TIDAK_VALID')) {
          return 'Nomor HP tidak valid, pakai format 08xxxxxxxxxx';
        }
        if (res.body.contains('EMAIL_HARUS_GMAIL')) {
          return 'Email harus menggunakan @gmail.com';
        }
        if (res.body.contains('ALAMAT_EMAIL_TIDAK_VALID')) {
          return 'Format email tidak valid';
        }
        throw Exception('HTTP ${res.statusCode}');
      }
      return null;
    } catch (_) {
      // Penanda khusus: layar login/register menerjemahkannya jadi
      // pesan "Pastikan terhubung ke internet."
      return 'TIDAK_ADA_INTERNET';
    }
  }

  /// Login lewat RPC. Mengembalikan pesan error, atau null kalau berhasil.
  static Future<String?> login(String email, String password) async {
    // Akun demo: cek lokal, tidak perlu database
    if (email.trim().toLowerCase() == akunDemo.email) {
      if (password != akunDemo.password) return 'Password salah';
      await _simpanSesi(akunDemo);
      return null;
    }
    try {
      final res = await http
          .post(
            Uri.parse(
                '${ApiService.supabaseUrl}/rest/v1/rpc/login_akun_pengguna'),
            headers: _headers,
            body: jsonEncode({
              'p_alamat_email': email.trim().toLowerCase(),
              'p_kata_sandi': password,
            }),
          )
          .timeout(const Duration(seconds: 8));
      if (res.statusCode >= 300) {
        throw Exception('HTTP ${res.statusCode}');
      }
      final List data = jsonDecode(res.body);
      if (data.isEmpty) {
        // Server sengaja tidak membedakan email tidak terdaftar dan
        // password salah, supaya tidak membocorkan email yang terdaftar.
        return 'Email atau password salah';
      }
      await _simpanSesi(
          AkunPengguna.fromJson(data.first as Map<String, dynamic>));
      return null;
    } catch (_) {
      // Penanda khusus: layar login/register menerjemahkannya jadi
      // pesan "Pastikan terhubung ke internet."
      return 'TIDAK_ADA_INTERNET';
    }
  }

  /// Pulihkan sesi saat aplikasi dibuka dari cache profil di HP.
  /// Tidak perlu koneksi: profil yang tersimpan tidak berisi password.
  static Future<bool> pulihkanSesi() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString(_keySesi);
    if (email == null) return false;
    if (email.toLowerCase() == akunDemo.email) {
      penggunaAktif = akunDemo;
      return true;
    }
    final mentah = prefs.getString(_keyCacheAkun);
    if (mentah == null) return false;
    penggunaAktif =
        AkunPengguna.fromJson(jsonDecode(mentah) as Map<String, dynamic>);
    return true;
  }

  /// Perbarui URL foto profil akun aktif di database lewat RPC
  /// perbarui_foto_profil, lalu sinkronkan penggunaAktif + cache sesi.
  /// Akun demo (id null) tidak memanggil RPC, cukup cache lokalnya.
  /// Melempar Exception kalau server menolak/gagal, supaya pemanggil
  /// tidak mengira foto sudah tersimpan online padahal belum.
  static Future<void> perbaruiUrlFotoProfil(String? url) async {
    final akun = penggunaAktif;
    if (akun == null) return;
    if (akun.id != null) {
      final res = await http
          .post(
            Uri.parse(
                '${ApiService.supabaseUrl}/rest/v1/rpc/perbarui_foto_profil'),
            headers: _headers,
            body: jsonEncode({
              'p_id_akun': akun.id,
              'p_url_foto_profil': url,
            }),
          )
          .timeout(const Duration(seconds: 10));
      if (res.statusCode >= 300) {
        throw Exception('HTTP ${res.statusCode}: ${res.body}');
      }
    }
    await _simpanSesi(akun.salinDenganUrlFotoProfil(url));
  }

  /// Ganti nama/email/nomor HP akun terdaftar lewat RPC
  /// perbarui_profil_akun (SQL 08). Mengembalikan null kalau berhasil,
  /// pesan error ramah, atau 'TIDAK_ADA_INTERNET'.
  /// Kalau email berubah, kunci lokal riwayat & foto profil ikut
  /// dipindah ke email baru supaya data lokal tidak yatim.
  static Future<String?> perbaruiProfil({
    required String nama,
    required String email,
    required String noHp,
  }) async {
    final akun = penggunaAktif;
    if (akun == null || akun.id == null) {
      return 'Akun demo tidak bisa mengubah profil';
    }
    final emailBaru = email.trim().toLowerCase();
    try {
      final res = await http
          .post(
            Uri.parse(
                '${ApiService.supabaseUrl}/rest/v1/rpc/perbarui_profil_akun'),
            headers: _headers,
            body: jsonEncode({
              'p_id_akun': akun.id,
              'p_nama_lengkap': nama.trim(),
              'p_alamat_email': emailBaru,
              'p_nomor_telepon': noHp.trim(),
            }),
          )
          .timeout(const Duration(seconds: 10));
      if (res.statusCode >= 300) {
        if (res.body.contains('ALAMAT_EMAIL_SUDAH_TERDAFTAR')) {
          return 'Email sudah dipakai akun lain';
        }
        if (res.body.contains('EMAIL_HARUS_GMAIL')) {
          return 'Email harus menggunakan @gmail.com';
        }
        if (res.body.contains('DATA_TIDAK_VALID')) {
          return 'Data belum valid, periksa lagi isianmu';
        }
        throw Exception('HTTP ${res.statusCode}');
      }
      final List data = jsonDecode(res.body);
      if (data.isEmpty) return 'Data belum valid, periksa lagi isianmu';
      final emailLama = akun.email.trim().toLowerCase();
      await _simpanSesi(
          AkunPengguna.fromJson(data.first as Map<String, dynamic>));
      if (emailLama != emailBaru) {
        await _pindahKunciLokal(emailLama, emailBaru);
      }
      return null;
    } catch (_) {
      return 'TIDAK_ADA_INTERNET';
    }
  }

  /// Pindahkan catatan lokal per email (riwayat konsultasi dan path
  /// foto profil) dari email lama ke email baru setelah ganti email.
  static Future<void> _pindahKunciLokal(
      String emailLama, String emailBaru) async {
    final prefs = await SharedPreferences.getInstance();
    for (final awalan in ['riwayat_', 'foto_profil_']) {
      final nilai = prefs.getString('$awalan$emailLama');
      if (nilai != null) {
        await prefs.setString('$awalan$emailBaru', nilai);
        await prefs.remove('$awalan$emailLama');
      }
    }
  }

  static Future<void> logout() async {
    penggunaAktif = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keySesi);
    await prefs.remove(_keyCacheAkun);
  }
}
