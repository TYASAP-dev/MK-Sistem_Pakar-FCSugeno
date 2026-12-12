import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../tema/tema.dart';
import '../../komponen/komponen_ui.dart';

// ============================================================================
// TIM PENGEMBANG
// Halaman profil tim ala developer: kartu tiap anggota dengan avatar
// inisial, nama, dan peran. GitHub lead developer bisa dibuka.
// Tujuan file: lib/frontend/screen/info/about_group.dart
// ============================================================================

class _Anggota {
  final String nama;
  final String peran;
  final List<Color> gradasi;
  final String? github;

  const _Anggota(this.nama, this.peran, this.gradasi, {this.github});
}

const _tim = <_Anggota>[
  _Anggota(
    'Muhammad Aditya Saputra',
    'Lead Developer',
    [Color(0xFF8A6A24), Color(0xFFB89038)],
    github: 'TYASAP-dev',
  ),
  _Anggota(
    'Maulana Khadafi',
    'Developer',
    [Color(0xFF7A6A3A), Color(0xFF8A6A24)],
  ),
  _Anggota(
    'Muhammad Aldiansyah',
    'Developer',
    [Color(0xFF9A7B4F), Color(0xFFC9A24B)],
  ),
];

class TentangScreen extends StatelessWidget {
  const TentangScreen({super.key});

  Future<void> _bukaGithub(BuildContext context, String username) async {
    final uri = Uri.parse('https://github.com/$username');
    final terbuka = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!terbuka && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Tidak bisa membuka github.com/$username')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tim Pengembang')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 30),
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.all(Radius.circular(24)),
            child: HeroGradasi(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: WarnaAplikasi.ivory.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.explore_outlined,
                          color: WarnaAplikasi.ivory,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'ArahMasaDepan',
                              style: TextStyle(
                                color: WarnaAplikasi.ivory,
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -0.5,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Versi 1.0.0',
                              style: TextStyle(color: Color(0xFFD8CFBB)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Temukan arah masa depanmu. Rekomendasi jalur dan '
                    'jurusan SMA/SMK dengan metode Forward Chaining, '
                    'Fuzzy Sugeno, dan TOPSIS.',
                    style: TextStyle(color: Color(0xFFD8CFBB), height: 1.55),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          Text(
            'Tim Pengembang',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 12),
          for (final anggota in _tim) ...[
            KartuPutih(
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: anggota.gradasi,
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Text(
                      inisialNama(anggota.nama),
                      style: const TextStyle(
                        color: WarnaAplikasi.noir,
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          anggota.nama,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          anggota.peran,
                          style: TextStyle(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                            fontSize: 12.5,
                          ),
                        ),
                        if (anggota.github != null) ...[
                          const SizedBox(height: 7),
                          InkWell(
                            onTap: () =>
                                _bukaGithub(context, anggota.github!),
                            borderRadius: BorderRadius.circular(999),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: Theme.of(context)
                                    .colorScheme
                                    .surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.code,
                                    size: 14,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'github.com/${anggota.github}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Icon(
                                    Icons.open_in_new,
                                    size: 12,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 10),
          KartuPutih(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Teknologi',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 12),
                const Wrap(
                  spacing: 7,
                  runSpacing: 7,
                  children: [
                    ChipInfo('Flutter'),
                    ChipInfo('Dart'),
                    ChipInfo('Supabase'),
                    ChipInfo('PostgreSQL'),
                    ChipInfo('Forward Chaining'),
                    ChipInfo('Fuzzy Sugeno'),
                    ChipInfo('TOPSIS'),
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
