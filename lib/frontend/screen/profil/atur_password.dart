import 'package:flutter/material.dart';

import '../../../backend/data/validator.dart';
import '../../../backend/layanan/auth.dart';
import '../../komponen/komponen_ui.dart';
import '../../komponen/notifikasi.dart';

// ============================================================================
// BUAT / GANTI PASSWORD
// - Akun Google yang belum punya password: mode "Buat Password",
//   tanpa password lama. Muncul setelah login Google (boleh
//   "Nanti Saja") dan dari Keamanan Akun.
// - Akun yang sudah punya password: mode "Ganti Password",
//   password lama diverifikasi server (RPC ganti_password, SQL 14).
// Tujuan file: lib/frontend/screen/profil/atur_password.dart
// ============================================================================

class AturPasswordScreen extends StatefulWidget {
  /// true bila dibuka tepat setelah login Google: tampilkan
  /// pilihan "Nanti Saja" supaya pengguna tidak terkunci.
  final bool bolehNanti;

  const AturPasswordScreen({super.key, this.bolehNanti = false});

  @override
  State<AturPasswordScreen> createState() => _AturPasswordScreenState();
}

class _AturPasswordScreenState extends State<AturPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _lamaCtrl = TextEditingController();
  final _baruCtrl = TextEditingController();
  final _konfirmasiCtrl = TextEditingController();
  bool _sembunyikanLama = true;
  bool _sembunyikanBaru = true;
  bool _sembunyikanKonfirmasi = true;
  bool _sedangProses = false;

  bool get _buatBaru =>
      !(AuthService.penggunaAktif?.punyaPassword ?? true);

  @override
  void dispose() {
    _lamaCtrl.dispose();
    _baruCtrl.dispose();
    _konfirmasiCtrl.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (_sedangProses) return;
    if (!_formKey.currentState!.validate()) return;
    setState(() => _sedangProses = true);
    final error = _buatBaru
        ? await AuthService.buatPassword(_baruCtrl.text)
        : await AuthService.gantiPassword(
            passwordLama: _lamaCtrl.text,
            passwordBaru: _baruCtrl.text,
          );
    if (!mounted) return;
    setState(() => _sedangProses = false);
    if (error != null) {
      await popupGagal(
        context,
        judul: _buatBaru ? 'Password Gagal Dibuat' : 'Password Gagal Diganti',
        pesan: error == 'TIDAK_ADA_INTERNET'
            ? 'Pastikan terhubung ke internet.'
            : error,
      );
      return;
    }
    await popupSukses(
      context,
      judul: _buatBaru ? 'Password Berhasil Dibuat' : 'Password Berhasil Diganti',
      pesan: _buatBaru
          ? 'Sekarang kamu juga bisa login memakai email dan '
              'password ini, selain lewat Google.'
          : '',
    );
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  Widget _fieldPassword({
    required TextEditingController controller,
    required String label,
    required bool sembunyi,
    required VoidCallback onToggle,
    String? Function(String?)? validator,
    ValueChanged<String>? onChanged,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: sembunyi,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: const Icon(Icons.lock_outline),
        suffixIcon: IconButton(
          onPressed: onToggle,
          icon: Icon(
            sembunyi ? Icons.visibility_outlined : Icons.visibility_off_outlined,
          ),
        ),
      ),
      validator: validator,
    );
  }

  Widget _syarat(String teks, bool terpenuhi) {
    final warna = terpenuhi
        ? const Color(0xFF22C55E)
        : Theme.of(context).colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.only(top: 5),
      child: Row(
        children: [
          Icon(
            terpenuhi ? Icons.check_circle : Icons.circle_outlined,
            size: 16,
            color: warna,
          ),
          const SizedBox(width: 7),
          Text(teks, style: TextStyle(color: warna, fontSize: 12.5)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final baru = _baruCtrl.text;
    return Scaffold(
      appBar: AppBar(
        title: Text(_buatBaru ? 'Buat Password' : 'Ganti Password'),
      ),
      body: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 30),
          children: [
            if (_buatBaru) ...[
              Text(
                'Akun Google kamu belum punya password. Buat password '
                'supaya kamu juga bisa login memakai email dan password.',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  height: 1.55,
                ),
              ),
              const SizedBox(height: 16),
            ],
            KartuPutih(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!_buatBaru) ...[
                    _fieldPassword(
                      controller: _lamaCtrl,
                      label: 'Password lama',
                      sembunyi: _sembunyikanLama,
                      onToggle: () =>
                          setState(() => _sembunyikanLama = !_sembunyikanLama),
                      validator: (v) => (v ?? '').isEmpty
                          ? 'Password lama wajib diisi'
                          : null,
                    ),
                    const SizedBox(height: 13),
                  ],
                  _fieldPassword(
                    controller: _baruCtrl,
                    label: _buatBaru ? 'Password' : 'Password baru',
                    sembunyi: _sembunyikanBaru,
                    onToggle: () =>
                        setState(() => _sembunyikanBaru = !_sembunyikanBaru),
                    validator: Validators.password,
                    onChanged: (_) => setState(() {}),
                  ),
                  _syarat('Minimal 8 karakter', baru.length >= 8),
                  _syarat(
                    'Memiliki 1 huruf besar',
                    RegExp(r'[A-Z]').hasMatch(baru),
                  ),
                  _syarat(
                    'Memiliki 1 simbol (contoh: ! @ # \$ %)',
                    RegExp(r'[^A-Za-z0-9]').hasMatch(baru),
                  ),
                  const SizedBox(height: 13),
                  _fieldPassword(
                    controller: _konfirmasiCtrl,
                    label: 'Ulangi password',
                    sembunyi: _sembunyikanKonfirmasi,
                    onToggle: () => setState(
                        () => _sembunyikanKonfirmasi = !_sembunyikanKonfirmasi),
                    validator: Validators.konfirmasiPassword(_baruCtrl.text),
                  ),
                  const SizedBox(height: 18),
                  TombolGradasi(
                    teks: _sedangProses
                        ? 'Memproses...'
                        : (_buatBaru ? 'Buat Password' : 'Ganti Password'),
                    ikon: Icons.key_outlined,
                    onPressed: _sedangProses ? null : _simpan,
                  ),
                  if (widget.bolehNanti) ...[
                    const SizedBox(height: 6),
                    Center(
                      child: TextButton(
                        onPressed: _sedangProses
                            ? null
                            : () => Navigator.pop(context, false),
                        child: const Text('Nanti Saja'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
