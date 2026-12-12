import 'package:flutter/material.dart';

import '../../../backend/layanan/auth.dart';
import '../../tema/tema.dart';
import '../../komponen/komponen_ui.dart';

// ============================================================================
// KEAMANAN AKUN (informasi saja)
// Menjelaskan status keamanan yang memang sudah berjalan: kata sandi
// ter-hash bcrypt, akses tabel akun hanya lewat RPC, riwayat terhubung
// per akun, foto profil di Supabase Storage terhubung ke akun, dan
// data sensitif tidak bisa dibaca publik.
// Tidak ada form ganti kata sandi di sini karena belum ada RPC-nya;
// aplikasi tidak membuat form palsu yang mengaku berhasil.
// Tujuan file: lib/screens/keamanan_akun_screen.dart (file baru)
// ============================================================================

class KeamananAkunScreen extends StatelessWidget {
  const KeamananAkunScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final pengguna = AuthService.penggunaAktif;
    final akunDemo = pengguna?.email == AuthService.akunDemo.email;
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
                  warnaLatar: Color(0xFFEDE9FE),
                  warnaIkon: WarnaAplikasi.ungu,
                  ukuran: 52,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Status akun',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        akunDemo
                            ? 'Akun demo lokal untuk presentasi, tidak '
                                'tersimpan di database.'
                            : 'Terhubung ke Supabase sebagai '
                                '${pengguna?.email ?? ''}.',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const ChipInfo('Aman'),
              ],
            ),
          ),
          const SizedBox(height: 14),
          KartuPutih(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Yang sudah berjalan',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 8),
                const _PoinKeamanan(
                  'Kata sandi tidak disimpan sebagai teks biasa, '
                  'melainkan hash bcrypt di database.',
                ),
                const _PoinKeamanan(
                  'Tabel akun tidak bisa dibaca atau ditulis langsung '
                  'dari aplikasi; register dan login lewat fungsi RPC.',
                ),
                const _PoinKeamanan(
                  'Riwayat konsultasi terhubung ke akun pemiliknya dan '
                  'tidak bisa dibaca publik.',
                ),
                const _PoinKeamanan(
                  'Cache sesi di HP hanya berisi profil, tanpa kata sandi.',
                ),
                _PoinKeamanan(
                  akunDemo
                      ? 'Foto profil akun demo hanya tersimpan lokal '
                          'di HP ini.'
                      : 'Foto profil tersimpan di Supabase Storage '
                          'dan URL-nya terhubung ke akunmu di '
                          'database, jadi ikut saat login di HP lain.',
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          KartuPutih(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IkonKotak(
                  ikon: Icons.key_outlined,
                  warnaLatar: Color(0xFFFEF3C7),
                  warnaIkon: Color(0xFFD97706),
                ),
                SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Ganti kata sandi',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'Fitur ini belum tersedia karena belum ada fungsi '
                        'ganti kata sandi di database. Halaman ini sengaja '
                        'tidak menampilkan form yang seolah-olah berhasil.',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          height: 1.55,
                        ),
                      ),
                    ],
                  ),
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
              color: WarnaAplikasi.ungu,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.check, color: Colors.white, size: 15),
          ),
          SizedBox(width: 11),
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
