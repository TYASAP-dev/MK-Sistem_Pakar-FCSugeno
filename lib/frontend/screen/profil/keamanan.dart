import 'package:flutter/material.dart';

import '../../../backend/layanan/auth.dart';
import '../../tema/tema.dart';
import '../../komponen/komponen_ui.dart';
import 'atur_password.dart';

// ============================================================================
// KEAMANAN AKUN
// Diakses dari Profil dan Edit Profil. Isinya ringkas: status akun,
// buat/ganti password (SQL 14), dan poin keamanan yang berjalan.
// Tujuan file: lib/frontend/screen/profil/keamanan.dart
// ============================================================================

class KeamananAkunScreen extends StatefulWidget {
  const KeamananAkunScreen({super.key});

  @override
  State<KeamananAkunScreen> createState() => _KeamananAkunScreenState();
}

class _KeamananAkunScreenState extends State<KeamananAkunScreen> {
  Future<void> _bukaAturPassword() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AturPasswordScreen()),
    );
    if (!mounted) return;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final pengguna = AuthService.penggunaAktif;
    final demo = AuthService.apakahDemo;
    final belumPunyaPassword = !demo && !(pengguna?.punyaPassword ?? true);
    return Scaffold(
      appBar: AppBar(title: const Text('Keamanan Akun')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 30),
        children: [
          KartuPutih(
            child: Row(
              children: [
                const IkonKotak(
                  ikon: Icons.shield_outlined,
                  warnaLatar: Color(0xFFEFE6D0),
                  warnaIkon: WarnaAplikasi.emas,
                  ukuran: 52,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pengguna?.email ?? '',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        demo
                            ? 'Akun demo, tidak tersimpan di database.'
                            : belumPunyaPassword
                                ? 'Login lewat Google, belum punya password.'
                                : 'Password aktif.',
                        style: TextStyle(
                          color:
                              Theme.of(context).colorScheme.onSurfaceVariant,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                if (!demo && !belumPunyaPassword) const ChipInfo('Aman'),
              ],
            ),
          ),
          if (!demo) ...[
            const SizedBox(height: 14),
            KartuPutih(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: BarisMenu(
                ikon: Icons.key_outlined,
                warnaLatar: const Color(0xFFF5ECD4),
                warnaIkon: const Color(0xFF8A6A24),
                judul: belumPunyaPassword ? 'Buat Password' : 'Ganti Password',
                keterangan: belumPunyaPassword
                    ? 'Supaya bisa login tanpa Google juga'
                    : 'Perbarui password akunmu',
                onTap: _bukaAturPassword,
              ),
            ),
          ],
          const SizedBox(height: 14),
          KartuPutih(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Keamanan yang berjalan',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                const _PoinKeamanan(
                  'Password tersimpan sebagai hash bcrypt, bukan teks biasa.',
                ),
                const _PoinKeamanan(
                  'Data akun dan riwayat hanya bisa diakses lewat fungsi '
                  'server, tidak bisa dibaca publik.',
                ),
                const _PoinKeamanan(
                  'Sesi di HP hanya menyimpan profil, tanpa password.',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PoinKeamanan extends StatelessWidget {
  final String teks;

  const _PoinKeamanan(this.teks);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: WarnaAplikasi.emas,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.check, color: WarnaAplikasi.noir, size: 15),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Text(
              teks,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                height: 1.55,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
