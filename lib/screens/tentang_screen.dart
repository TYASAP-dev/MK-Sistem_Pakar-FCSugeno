import 'package:flutter/material.dart';

import '../data/app_data.dart';
import '../utils/tema_aplikasi.dart';
import '../widgets/komponen_ui.dart';

// ============================================================================
// TENTANG KELOMPOK (tampilan mockup, isi diperbarui)
// Teknologi yang disebut sudah sesuai kondisi sekarang: Flutter,
// Supabase (PostgreSQL + REST API/RPC), metode Forward Chaining.
// Tujuan file: lib/screens/tentang_screen.dart (menimpa yang lama)
// ============================================================================

class TentangScreen extends StatelessWidget {
  const TentangScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tentang Kelompok')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 30),
        children: [
          const ClipRRect(
            borderRadius: BorderRadius.all(Radius.circular(24)),
            child: HeroGradasi(
              padding: EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ChipInfo('UAS APLIKASI MOBILE', gelap: true),
                  SizedBox(height: 14),
                  Text(
                    'ArahMasaDepan',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.5,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    judulSkripsi,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      height: 1.3,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          KartuPutih(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(top: 18),
                  child: Text(
                    'Anggota kelompok',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ),
                for (var i = 0; i < anggotaKelompok.length; i++) ...[
                  BarisMenu(
                    ikon: Icons.person_outline,
                    warnaLatar: const Color(0xFFEEF2FF),
                    warnaIkon: WarnaAplikasi.ungu,
                    judul: anggotaKelompok[i],
                    keterangan: 'Anggota ${i + 1}',
                  ),
                  if (i < anggotaKelompok.length - 1)
                    Divider(
                        height: 1,
                        color: Theme.of(context).colorScheme.outlineVariant),
                ],
                const SizedBox(height: 6),
              ],
            ),
          ),
          const SizedBox(height: 14),
          KartuPutih(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Metode dan teknologi',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Metode inferensi yang dipakai adalah Forward Chaining '
                  'dengan 30 aturan basis pengetahuan. Aplikasi dibangun '
                  'dengan Flutter (Dart), akun dan riwayat konsultasi '
                  'tersimpan online di Supabase (PostgreSQL) lewat REST '
                  'API dan fungsi RPC, sedangkan riwayat lokal per akun '
                  'tersimpan persisten di HP.',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    height: 1.6,
                  ),
                ),
                SizedBox(height: 14),
                Wrap(
                  spacing: 7,
                  runSpacing: 7,
                  children: [
                    ChipInfo('Flutter'),
                    ChipInfo('Forward Chaining'),
                    ChipInfo('Supabase'),
                    ChipInfo('30 Aturan'),
                    ChipInfo('7 Jurusan'),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
