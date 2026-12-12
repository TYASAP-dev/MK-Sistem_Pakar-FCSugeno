import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../backend/layanan/auth.dart';
import '../../../backend/layanan/foto_profil.dart';
import '../../komponen/notifikasi.dart';
import '../../tema/tema.dart';
import '../../../backend/data/validator.dart';
import '../../komponen/komponen_ui.dart';

// ============================================================================
// EDIT PROFIL
// - Foto: dipilih dari galeri, diupload ke Supabase Storage bucket
//   foto-profil, URL-nya di akun_pengguna.foto_profil. Tombol hapus
//   foto hanya tampil kalau memang ada foto terpasang.
// - Nama, email (@gmail.com), dan nomor HP bisa diganti beneran lewat
//   RPC ubah_profil (SQL 08), dengan popup sukses/gagal.
// - Akun demo: semua read-only, tidak bisa ganti profil maupun foto.
// Tujuan file: lib/screens/edit_profil_screen.dart
// ============================================================================

class EditProfilScreen extends StatefulWidget {
  const EditProfilScreen({super.key});

  @override
  State<EditProfilScreen> createState() => _EditProfilScreenState();
}

class _EditProfilScreenState extends State<EditProfilScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _hpCtrl = TextEditingController();
  int _penandaFoto = 0;
  bool _sedangProses = false;

  bool get _demo => AuthService.apakahDemo;

  @override
  void initState() {
    super.initState();
    final pengguna = AuthService.penggunaAktif;
    _namaCtrl.text = pengguna?.nama ?? '';
    _emailCtrl.text = pengguna?.email ?? '';
    _hpCtrl.text = pengguna?.noHp ?? '';
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _emailCtrl.dispose();
    _hpCtrl.dispose();
    super.dispose();
  }

  Future<void> _pilihFoto() async {
    if (_sedangProses || _demo) return;
    setState(() => _sedangProses = true);
    HasilFotoProfil? hasil;
    Object? galat;
    try {
      hasil = await FotoProfilService.pilihDanSimpan();
    } catch (e) {
      galat = e;
    }
    if (!mounted) return;
    setState(() => _sedangProses = false);
    if (galat != null) {
      await popupGagal(
        context,
        judul: 'Foto Gagal Dipasang',
        pesan: galat is FotoProfilTidakValid
            ? galat.pesan
            : 'Foto tidak bisa diupload ke Supabase. Cek koneksi '
                'internet dan pastikan SQL 05_foto_profil_supabase.sql '
                'sudah di-Run di SQL Editor, lalu coba lagi.',
      );
      return;
    }
    if (hasil == null) return; // Pengguna membatalkan pilihan foto.
    setState(() => _penandaFoto++);
    await popupSukses(
      context,
      judul: 'Foto Profil Terpasang',
      pesan: 'Foto profilmu sudah tersimpan di Supabase Storage dan '
          'URL-nya tercatat di akunmu, jadi ikut tampil saat '
          'login di HP lain.',
    );
  }

  Future<void> _hapusFoto() async {
    if (_sedangProses || _demo) return;
    setState(() => _sedangProses = true);
    Object? galat;
    try {
      await FotoProfilService.hapus();
    } catch (e) {
      galat = e;
    }
    if (!mounted) return;
    setState(() {
      _sedangProses = false;
      _penandaFoto++;
    });
    if (galat != null) {
      await popupGagal(
        context,
        judul: 'Foto Gagal Dihapus',
        pesan: galat is FotoProfilTidakValid
            ? galat.pesan
            : 'Foto di Supabase belum bisa dihapus. Cek koneksi '
                'internet lalu coba lagi.',
      );
      return;
    }
    await popupSukses(
      context,
      judul: 'Foto Profil Dihapus',
      pesan: 'Foto sudah dihapus dan avatar kembali memakai '
          'inisial namamu.',
    );
  }

  Future<void> _simpanProfil() async {
    if (_sedangProses || _demo) return;
    if (!_formKey.currentState!.validate()) {
      await popupGagal(
        context,
        judul: 'Profil Gagal Diperbarui',
        pesan: 'Masih ada isian yang belum benar, periksa yang '
            'ditandai merah ya.',
      );
      return;
    }
    setState(() => _sedangProses = true);
    final error = await AuthService.perbaruiProfil(
      nama: _namaCtrl.text,
      email: _emailCtrl.text,
      noHp: _hpCtrl.text,
    );
    if (!mounted) return;
    setState(() => _sedangProses = false);
    if (error != null) {
      await popupGagal(
        context,
        judul: 'Profil Gagal Diperbarui',
        pesan: error == 'TIDAK_ADA_INTERNET'
            ? 'Pastikan terhubung ke internet.'
            : error,
      );
      return;
    }
    await popupSukses(
      context,
      judul: 'Profil Berhasil Diperbarui',
      pesan: 'Nama, email, dan nomor HP kamu sudah tersimpan '
          'di database.',
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required IconData ikon,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      readOnly: _demo,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(ikon),
        suffixIcon:
            _demo ? const Icon(Icons.lock_outline, size: 18) : null,
      ),
      validator: _demo ? null : validator,
    );
  }

  @override
  Widget build(BuildContext context) {
    final pengguna = AuthService.penggunaAktif;
    final adaFotoOnline = (pengguna?.urlFotoProfil ?? '').isNotEmpty;
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profil')),
      body: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 30),
          children: [
            Center(
              child: AvatarProfil(
                ukuran: 112,
                penandaMuatUlang: _penandaFoto,
              ),
            ),
            SizedBox(height: 15),
            if (_demo)
              Center(
                child: Text(
                  'Akun demo tidak bisa mengubah profil '
                  'atau foto profil.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
                ),
              )
            else ...[
              Center(
                child: FilledButton.icon(
                  onPressed: _sedangProses ? null : _pilihFoto,
                  icon: const Icon(Icons.photo_library_outlined),
                  label: Text(
                    _sedangProses
                        ? 'Memproses...'
                        : 'Pilih Foto dari Galeri',
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: WarnaAplikasi.ungu,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              ),
              // Tombol hapus hanya kalau memang ada foto terpasang
              // (online di database atau salinan lokal di HP).
              FutureBuilder<String?>(
                key: ValueKey('hapus-$_penandaFoto'),
                future: FotoProfilService.muatPath(),
                builder: (context, snapshot) {
                  final adaFoto = adaFotoOnline || snapshot.data != null;
                  if (!adaFoto) return const SizedBox.shrink();
                  return Center(
                    child: TextButton(
                      onPressed: _sedangProses ? null : _hapusFoto,
                      child: const Text('Hapus foto profil'),
                    ),
                  );
                },
              ),
            ],
            const SizedBox(height: 8),
            KartuPutih(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Data akun',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _demo
                        ? 'Kamu sedang memakai akun demo. Data ini '
                            'hanya untuk mencoba aplikasi dan tidak '
                            'terhubung ke database.'
                        : 'Nama, email, dan nomor HP bisa kamu ganti '
                            'di sini. Email harus menggunakan '
                            '@gmail.com.',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      height: 1.55,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _field(
                    controller: _namaCtrl,
                    label: 'Nama lengkap',
                    ikon: Icons.person_outline,
                    validator: Validators.nama,
                  ),
                  const SizedBox(height: 13),
                  _field(
                    controller: _emailCtrl,
                    label: 'Alamat email',
                    ikon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                    validator: Validators.emailGmail,
                  ),
                  const SizedBox(height: 13),
                  _field(
                    controller: _hpCtrl,
                    label: 'Nomor HP (WhatsApp)',
                    ikon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly
                    ],
                    validator: Validators.noHp,
                  ),
                  if (!_demo) ...[
                    const SizedBox(height: 18),
                    TombolGradasi(
                      teks: _sedangProses
                          ? 'Memproses...'
                          : 'Simpan Perubahan',
                      ikon: Icons.save_outlined,
                      onPressed: _sedangProses ? null : _simpanProfil,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),
            KartuPutih(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const IkonKotak(
                    ikon: Icons.info_outline,
                    warnaLatar: Color(0xFFDBEAFE),
                    warnaIkon: WarnaAplikasi.biru,
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Text(
                      _demo
                          ? 'Akun demo murni untuk mencoba aplikasi: '
                              'tidak terhubung ke database, tidak '
                              'menyimpan riwayat konsultasi, dan tidak '
                              'bisa memasang foto profil.'
                          : 'Foto profil tersimpan di Supabase Storage '
                              'dan URL-nya tercatat di tabel '
                              'akun_pengguna, jadi foto ikut akunmu '
                              'saat login di HP lain. Foto harus foto '
                              'diam JPG, JPEG, PNG, atau WEBP; aplikasi '
                              'memotongnya jadi persegi 1:1 dan '
                              'mengompresnya maks 1 MB.',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        height: 1.55,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
