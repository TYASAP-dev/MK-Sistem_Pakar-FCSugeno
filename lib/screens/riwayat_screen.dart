import 'package:flutter/material.dart';

import '../models/models.dart';
import '../services/auth_service.dart';
import '../services/riwayat_service.dart';
import '../utils/tema_aplikasi.dart';
import '../widgets/komponen_ui.dart';
import 'hasil_screen.dart';

// ============================================================================
// RIWAYAT KONSULTASI (tampilan mockup: kartu-kartu)
// Data dimuat dari RiwayatService per akun (persisten, tidak hilang
// setelah logout). Ketuk kartu untuk membuka kembali Hasilnya.
// Tujuan file: lib/screens/riwayat_screen.dart (menimpa yang lama)
// ============================================================================

class RiwayatScreen extends StatelessWidget {
  final ValueChanged<HasilKonsultasi>? onTampilkanHasil;
  final VoidCallback? onMulaiKonsultasi;

  /// true kalau dibuka sebagai halaman dari Profil (Navigator.push):
  /// tampil AppBar dengan tombol back supaya tombol back HP kembali
  /// ke Profil, bukan keluar aplikasi. false untuk tab Riwayat.
  final bool sebagaiHalaman;

  const RiwayatScreen({
    super.key,
    this.onTampilkanHasil,
    this.onMulaiKonsultasi,
    this.sebagaiHalaman = false,
  });

  static const _namaBulan = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  String _formatWaktu(DateTime w) =>
      '${w.day} ${_namaBulan[w.month - 1]} ${w.year} • '
      '${w.hour.toString().padLeft(2, '0')}.'
      '${w.minute.toString().padLeft(2, '0')} WIB';

  void _bukaHasil(BuildContext context, HasilKonsultasi hasil) {
    if (onTampilkanHasil != null) {
      onTampilkanHasil!(hasil);
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => HasilScreen(hasil: hasil)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: sebagaiHalaman ? AppBar(title: const Text('Riwayat Saya')) : null,
      body: SafeArea(
        bottom: false,
        child: FutureBuilder<List<HasilKonsultasi>>(
          future: RiwayatService.muat(),
          builder: (context, snapshot) {
            final daftar = snapshot.data ?? [];
            return ListView(
              padding:
                  EdgeInsets.fromLTRB(20, 22, 20, sebagaiHalaman ? 30 : 110),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Tersimpan per akun',
                            style: TextStyle(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                              fontSize: 12,
                            ),
                          ),
                          SizedBox(height: 3),
                          Text(
                            'Riwayat Konsultasi',
                            style: TextStyle(
                              fontSize: 23,
                              fontWeight: FontWeight.w900,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                    ChipInfo('Online'),
                  ],
                ),
                const SizedBox(height: 18),
                if (snapshot.connectionState != ConnectionState.done)
                  const KartuPutih(
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (daftar.isEmpty)
                  KartuPutih(
                    child: Column(
                      children: [
                        const IkonKotak(
                          ikon: Icons.history,
                          warnaLatar: Color(0xFFFCE7F3),
                          warnaIkon: WarnaAplikasi.pink,
                          ukuran: 56,
                        ),
                        SizedBox(height: 14),
                        Text(
                          AuthService.apakahDemo
                              ? 'Akun demo tidak menyimpan riwayat'
                              : 'Belum ada konsultasi',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          AuthService.apakahDemo
                              ? 'Kamu sedang memakai akun demo, jadi hasil '
                                  'konsultasi tidak disimpan. Daftar dan '
                                  'login dengan akunmu supaya riwayat '
                                  'tersimpan.'
                              : 'Hasil konsultasimu akan tersimpan di sini '
                                  'dan tidak hilang setelah logout.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                            height: 1.55,
                          ),
                        ),
                        if (onMulaiKonsultasi != null) ...[
                          const SizedBox(height: 16),
                          TombolGradasi(
                            teks: 'Mulai Konsultasi',
                            ikon: Icons.explore_outlined,
                            onPressed: onMulaiKonsultasi,
                          ),
                        ],
                      ],
                    ),
                  )
                else
                  for (var i = 0; i < daftar.length; i++) ...[
                    _KartuRiwayat(
                      hasil: daftar[i],
                      waktuTeks: _formatWaktu(daftar[i].waktu),
                      terbaru: i == 0,
                      onTap: () => _bukaHasil(context, daftar[i]),
                    ),
                    const SizedBox(height: 12),
                  ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _KartuRiwayat extends StatelessWidget {
  final HasilKonsultasi hasil;
  final String waktuTeks;
  final bool terbaru;
  final VoidCallback onTap;

  const _KartuRiwayat({
    required this.hasil,
    required this.waktuTeks,
    required this.terbaru,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final utama = hasil.rekomendasiUtama;
    if (terbaru) {
      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: WarnaAplikasi.gradasiRekomendasi,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ChipInfo(waktuTeks.toUpperCase(), gelap: true),
                const SizedBox(height: 13),
                Text(
                  utama?.nama ?? 'Belum ada rekomendasi pasti',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    height: 1.2,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  hasil.aturanTerpicu.isEmpty
                      ? 'Belum ada aturan yang terpicu.'
                      : 'Aturan terpicu: '
                          '${hasil.aturanTerpicu.map((a) => a.id).join(', ')}',
                  style: const TextStyle(color: Colors.white70, height: 1.5),
                ),
                if (hasil.alternatif.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 7,
                    runSpacing: 7,
                    children: [
                      for (final j in hasil.alternatif)
                        ChipInfo('Alternatif: ${j.kode}'),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    }
    return KartuPutih(
      onTap: onTap,
      child: Row(
        children: [
          const IkonKotak(
            ikon: Icons.school_outlined,
            warnaLatar: Color(0xFFEDE9FE),
            warnaIkon: WarnaAplikasi.ungu,
            ukuran: 50,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  utama?.nama ?? 'Belum ada rekomendasi pasti',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  hasil.alternatif.isEmpty
                      ? waktuTeks
                      : '$waktuTeks • Alternatif: '
                          '${hasil.alternatif.map((j) => j.kode).join(', ')}',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: Color(0xFF98A2B3)),
        ],
      ),
    );
  }
}
