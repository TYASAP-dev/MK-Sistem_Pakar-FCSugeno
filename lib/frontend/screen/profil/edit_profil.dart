import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../backend/layanan/auth.dart';
import '../../../backend/layanan/foto_profil.dart';
import '../../komponen/notifikasi.dart';
import '../../tema/tema.dart';
import '../../../backend/data/validator.dart';
import '../../komponen/komponen_ui.dart';
import 'keamanan.dart';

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
      pesan: '',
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
      pesan: '',
    );
  }

  /// Pilihan foto dari badge pensil: tambah bila belum ada foto,
  /// ganti + hapus bila sudah ada.
  Future<void> _bukaPilihanFoto() async {
    if (_sedangProses || _demo) return;
    final adaFotoOnline =
        (AuthService.penggunaAktif?.urlFotoProfil ?? '').isNotEmpty;
    final pathLokal = await FotoProfilService.muatPath();
    if (!mounted) return;
    final adaFoto = adaFotoOnline || pathLokal != null;
    final pilihan = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: Text(
                  adaFoto ? 'Ganti Foto Profil' : 'Tambah Foto Profil',
                ),
                onTap: () => Navigator.pop(context, 'pilih'),
              ),
              if (adaFoto)
                ListTile(
                  leading: Icon(
                    Icons.delete_outline,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  title: Text(
                    'Hapus Foto Profil',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                  onTap: () => Navigator.pop(context, 'hapus'),
                ),
            ],
          ),
        ),
      ),
    );
    if (!mounted) return;
    if (pilihan == 'pilih') {
      await _pilihFoto();
    } else if (pilihan == 'hapus') {
      await _hapusFoto();
    }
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
      pesan: '',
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
    return Scaffold(
      appBar: AppBar(title: const Text('Profil Saya')),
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
                tampilkanStatusOnline: false,
                tampilkanBadgeEdit: !_demo,
                onBadgeEdit: _bukaPilihanFoto,
              ),
            ),
            if (_demo) ...[
              const SizedBox(height: 15),
              Center(
                child: Text(
                  'Akun demo tidak bisa mengubah profil '
                  'atau foto profil.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
                ),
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
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: BarisMenu(
                ikon: Icons.shield_outlined,
                warnaLatar: const Color(0xFFEFE6D0),
                warnaIkon: WarnaAplikasi.emas,
                judul: 'Keamanan Akun',
                keterangan: _demo
                    ? 'Status akun demo'
                    : (AuthService.penggunaAktif?.punyaPassword ?? true)
                        ? 'Ganti password'
                        : 'Buat password untuk akun Google kamu',
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const KeamananAkunScreen(),
                    ),
                  );
                  if (mounted) setState(() {});
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
