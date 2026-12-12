import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api.dart';
import 'auth.dart';

// ============================================================================
// FOTO PROFIL TERSIMPAN DI SUPABASE (Storage + database)
// - Akun terdaftar (punya id_akun): berkas foto diupload ke Supabase
//   Storage bucket publik `foto-profil`, path
//   akun-<id>/foto-profil.<ext>, lalu URL publiknya disimpan di
//   akun_pengguna.foto_profil lewat RPC ubah_foto_profil.
//   Hasilnya foto ikut akun saat login di HP lain.
// - Salinan lokal di HP tetap disimpan sebagai cache/fallback offline,
//   path-nya dicatat di SharedPreferences kunci foto_profil_<email>.
// - Akun demo (id null, tidak ada di database): foto lokal saja.
// - VALIDASI FORMAT: berkas harus benar-benar FOTO DIAM JPG/JPEG,
//   PNG, atau WEBP (GIF dan format bergerak lain ditolak). Yang
//   dicek bukan cuma ekstensi nama berkas, tapi juga "magic bytes"
//   (tanda tangan biner di awal berkas), jadi berkas bukan foto
//   yang diganti namanya jadi .jpg tetap ditolak.
// - UKURAN: foto dipotong tengah (center crop) jadi persegi 1:1,
//   diperkecil maks 800x800, lalu dikompresi JPEG sampai <= 1 MB.
//   Yang diupload dan disimpan selalu hasil olahan 1:1 itu.
// - Kalau upload/RPC gagal, fungsi melempar Exception. Aplikasi tidak
//   berpura-pura foto sudah tersimpan online.
// SYARAT: 05_foto_profil_supabase.sql sudah di-Run di SQL Editor.
// Tujuan file: lib/services/foto_profil_service.dart
// ============================================================================

/// Hasil memasang foto profil, supaya pesan ke pengguna jujur:
/// [online] = tersimpan di Supabase, [lokalDemo] = hanya di HP ini.
enum HasilFotoProfil { online, lokalDemo }

/// Berkas yang dipilih bukan foto dengan format yang didukung.
/// Pesannya aman ditampilkan langsung ke pengguna.
class FotoProfilTidakValid implements Exception {
  final String pesan;
  const FotoProfilTidakValid(this.pesan);
  @override
  String toString() => pesan;
}

class FotoProfilService {
  static const _namaBucket = 'foto-profil';

  static String get _kunci {
    final email =
        AuthService.penggunaAktif?.email.trim().toLowerCase() ?? 'tamu';
    return 'foto_profil_$email';
  }

  static String get _namaBerkasLokal {
    final email =
        AuthService.penggunaAktif?.email.trim().toLowerCase() ?? 'tamu';
    final aman = email.replaceAll(RegExp(r'[^a-z0-9]+'), '_');
    return 'foto_profil_$aman.jpg';
  }

  static const _ekstensiDidukung = {'jpg', 'jpeg', 'png', 'webp'};
  static const _ukuranMaksByte = 1 * 1024 * 1024; // 1 MB, sama dgn bucket

  /// Ekstensi dari nama berkas, atau null kalau tidak ada.
  static String? _ekstensiNama(String path) {
    final titik = path.lastIndexOf('.');
    if (titik < 0 || titik == path.length - 1) return null;
    return path.substring(titik + 1).toLowerCase();
  }

  /// Deteksi format foto dari magic bytes (isi biner awal berkas).
  /// Mengembalikan 'jpg'/'png'/'webp', atau null kalau isi
  /// berkas bukan foto dengan format yang didukung. Ini yang membuat
  /// validasi tidak bisa ditipu hanya dengan mengganti nama berkas.
  static String? _deteksiFormat(Uint8List b) {
    bool cocok(List<int> tanda, [int offset = 0]) {
      if (b.length < offset + tanda.length) return false;
      for (var i = 0; i < tanda.length; i++) {
        if (b[offset + i] != tanda[i]) return false;
      }
      return true;
    }

    if (cocok([0xFF, 0xD8, 0xFF])) return 'jpg'; // JPEG
    if (cocok([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A])) {
      return 'png'; // PNG
    }
    if (cocok('RIFF'.codeUnits) && cocok('WEBP'.codeUnits, 8)) {
      return 'webp'; // WEBP
    }
    return null;
  }

  /// Validasi berkas terpilih; mengembalikan ekstensi format aslinya.
  /// Melempar [FotoProfilTidakValid] kalau bukan foto yang didukung.
  static String _validasiFoto(String path, Uint8List bytes) {
    if (bytes.isEmpty) {
      throw const FotoProfilTidakValid(
          'Berkas yang dipilih kosong. Pilih foto lain ya.');
    }
    if (bytes.length > 20 * 1024 * 1024) {
      throw const FotoProfilTidakValid(
          'Ukuran berkas foto terlalu besar. Pilih foto lain ya.');
    }
    final formatIsi = _deteksiFormat(bytes);
    if (formatIsi == null) {
      throw const FotoProfilTidakValid(
          'Berkas yang dipilih bukan foto diam JPG, JPEG, PNG, '
          'atau WEBP. GIF dan berkas lain tidak diterima ya.');
    }
    // Kalau nama berkas punya ekstensi, ekstensinya juga harus format
    // foto yang didukung dan cocok dengan isi binernya (jpg = jpeg).
    final extNama = _ekstensiNama(path);
    if (extNama != null) {
      final keluargaNama = extNama == 'jpeg' ? 'jpg' : extNama;
      if (!_ekstensiDidukung.contains(extNama) ||
          keluargaNama != formatIsi) {
        throw const FotoProfilTidakValid(
            'Format foto tidak cocok. Gunakan berkas foto diam JPG, '
            'JPEG, PNG, atau WEBP yang asli ya.');
      }
    }
    return formatIsi;
  }

  static String _mime(String ext) => switch (ext) {
        'png' => 'image/png',
        'webp' => 'image/webp',
        _ => 'image/jpeg',
      };

  /// Olah foto jadi persegi 1:1 dan <= 1 MB:
  /// potong tengah (center crop) -> perkecil maks 800x800 ->
  /// kompres JPEG, kualitas diturunkan bertahap sampai <= 1 MB.
  /// Mengembalikan bytes JPEG hasil olahan.
  static Uint8List _olahSatuBandingSatu(Uint8List bytes) {
    final asli = img.decodeImage(bytes);
    if (asli == null) {
      throw const FotoProfilTidakValid(
          'Foto tidak bisa dibaca. Pilih foto JPG, JPEG, PNG, '
          'atau WEBP lain ya.');
    }
    // Ratakan transparansi PNG/WEBP ke latar putih sebelum jadi JPEG.
    var foto = img.compositeImage(
      img.Image(width: asli.width, height: asli.height)
        ..clear(img.ColorRgb8(255, 255, 255)),
      asli,
    );
    final sisi = foto.width < foto.height ? foto.width : foto.height;
    foto = img.copyCrop(
      foto,
      x: (foto.width - sisi) ~/ 2,
      y: (foto.height - sisi) ~/ 2,
      width: sisi,
      height: sisi,
    );
    if (foto.width > 800) {
      foto = img.copyResize(foto, width: 800, height: 800);
    }
    for (final kualitas in [85, 75, 65, 55, 45]) {
      final hasil = img.encodeJpg(foto, quality: kualitas);
      if (hasil.length <= _ukuranMaksByte) return hasil;
    }
    throw const FotoProfilTidakValid(
        'Foto tetap melebihi 1 MB setelah dikompresi. '
        'Pilih foto lain ya.');
  }

  static String _pathStorage(int idAkun, String ext) =>
      'akun-$idAkun/foto-profil.$ext';

  /// Path salinan lokal foto profil akun aktif (cache offline),
  /// atau null kalau belum ada / berkasnya hilang.
  static Future<String?> muatPath() async {
    final prefs = await SharedPreferences.getInstance();
    final path = prefs.getString(_kunci);
    if (path == null) return null;
    if (!await File(path).exists()) return null;
    return path;
  }

  static Future<String> _simpanSalinanLokal(Uint8List bytes) async {
    final direktori = await getApplicationDocumentsDirectory();
    final folder = Directory('${direktori.path}/foto_profil');
    if (!await folder.exists()) {
      await folder.create(recursive: true);
    }
    final tujuan = File('${folder.path}/$_namaBerkasLokal');
    await tujuan.writeAsBytes(bytes, flush: true);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kunci, tujuan.path);
    return tujuan.path;
  }

  /// Pilih foto dari galeri lalu simpan.
  /// Mengembalikan null kalau pengguna membatalkan pilihan foto.
  /// Melempar Exception kalau upload ke Supabase / RPC gagal.
  static Future<HasilFotoProfil?> pilihDanSimpan() async {
    final terpilih = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 85,
    );
    if (terpilih == null) return null;

    // Validasi dulu sebelum disimpan ke mana pun (online maupun lokal):
    // harus foto diam JPG/JPEG/PNG/WEBP, lalu diolah jadi 1:1 <= 1 MB.
    final bytesAsli = await File(terpilih.path).readAsBytes();
    _validasiFoto(terpilih.path, bytesAsli);
    final bytes = _olahSatuBandingSatu(bytesAsli);
    const ext = 'jpg'; // hasil olahan selalu JPEG 1:1

    final akun = AuthService.penggunaAktif;
    final idAkun = akun?.id;

    // Akun demo tidak bisa memasang foto profil sama sekali.
    if (idAkun == null || AuthService.apakahDemo) {
      throw const FotoProfilTidakValid(
          'Akun demo tidak bisa memasang foto profil. '
          'Login dengan akunmu untuk mengganti foto.');
    }

    // 1) Upload berkas ke Supabase Storage (upsert: timpa foto lama).
    //    Ekstensi mengikuti format asli hasil validasi magic bytes.
    final pathStorage = _pathStorage(idAkun, ext);
    final res = await http
        .post(
          Uri.parse(
              '${ApiService.supabaseUrl}/storage/v1/object/$_namaBucket/$pathStorage'),
          headers: {
            'apikey': ApiService.supabaseAnonKey,
            'Authorization': 'Bearer ${ApiService.supabaseAnonKey}',
            'Content-Type': _mime(ext),
            'x-upsert': 'true',
          },
          body: bytes,
        )
        .timeout(const Duration(seconds: 30));
    if (res.statusCode >= 300) {
      throw Exception('Upload foto gagal (HTTP ${res.statusCode}): '
          '${res.body}');
    }

    // 2) Simpan URL publiknya ke akun_pengguna lewat RPC.
    //    Cache-buster supaya foto baru tidak ketutup cache foto lama
    //    di path yang sama.
    final urlPublik = '${ApiService.supabaseUrl}/storage/v1/object/public/'
        '$_namaBucket/$pathStorage'
        '?v=${DateTime.now().millisecondsSinceEpoch}';
    await AuthService.perbaruiUrlFotoProfil(urlPublik);

    // 3) Salinan lokal sebagai cache/fallback offline.
    await _simpanSalinanLokal(bytes);
    return HasilFotoProfil.online;
  }

  /// Hapus foto profil akun aktif.
  /// Akun terdaftar: hapus berkas di Storage + kosongkan URL di
  /// database + hapus salinan lokal. Akun demo: lokal saja.
  /// Melempar Exception kalau penghapusan online gagal (selain 404).
  static Future<void> hapus() async {
    if (AuthService.apakahDemo) {
      throw const FotoProfilTidakValid(
          'Akun demo tidak memiliki foto profil.');
    }
    final akun = AuthService.penggunaAktif;
    final idAkun = akun?.id;

    if (idAkun != null) {
      // Ekstensi mengikuti URL yang sedang tersimpan, supaya berkas
      // yang dihapus tepat. Tanpa URL, coba ekstensi bawaan jpg.
      final url = akun?.urlFotoProfil ?? '';
      final ext = _ekstensiNama(Uri.parse(url).path) ?? 'jpg';
      final pathStorage = _pathStorage(idAkun, ext);
      final res = await http
          .delete(
            Uri.parse(
                '${ApiService.supabaseUrl}/storage/v1/object/$_namaBucket/$pathStorage'),
            headers: {
              'apikey': ApiService.supabaseAnonKey,
              'Authorization': 'Bearer ${ApiService.supabaseAnonKey}',
            },
          )
          .timeout(const Duration(seconds: 15));
      // 404 = berkas memang sudah tidak ada, anggap berhasil.
      if (res.statusCode >= 300 && res.statusCode != 404) {
        throw Exception('Hapus foto di Storage gagal '
            '(HTTP ${res.statusCode}): ${res.body}');
      }
      await AuthService.perbaruiUrlFotoProfil(null);
    }

    final prefs = await SharedPreferences.getInstance();
    final path = prefs.getString(_kunci);
    if (path != null) {
      final berkas = File(path);
      if (await berkas.exists()) await berkas.delete();
    }
    await prefs.remove(_kunci);
  }
}
