import 'package:flutter/material.dart';

import '../models/models.dart';
import '../utils/tema_aplikasi.dart';
import '../widgets/komponen_ui.dart';
import 'jurusan_screen.dart';
import 'konsultasi_screen.dart';
import 'riwayat_screen.dart';

// ============================================================================
// HASIL KONSULTASI (tampilan mockup: hero gradasi)
// Rekomendasi utama, alternatif, aturan terpicu, dan fakta akhir.
// Kalau tidak ada rekomendasi, tampil pesan jelas bahwa data belum cukup
// kuat beserta saran melengkapinya (kasus nyata saat pengujian).
// Tujuan file: lib/screens/hasil_screen.dart (menimpa yang lama)
// ============================================================================

class HasilScreen extends StatelessWidget {
  final HasilKonsultasi hasil;
  final VoidCallback? onLihatRiwayat;
  final VoidCallback? onKonsultasiLagi;
  final VoidCallback? onMulaiKonsultasi;

  const HasilScreen({
    super.key,
    required this.hasil,
    this.onLihatRiwayat,
    this.onKonsultasiLagi,
    this.onMulaiKonsultasi,
  });

  void _bukaDetail(BuildContext context, Jurusan jurusan) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailJurusanScreen(
          jurusan: jurusan,
          onMulaiKonsultasi: onMulaiKonsultasi == null
              ? null
              : () {
                  Navigator.pop(context);
                  onMulaiKonsultasi!();
                },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final utama = hasil.rekomendasiUtama;
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          HeroGradasi(
            padding: const EdgeInsets.fromLTRB(12, 44, 24, 52),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  tooltip: 'Kembali',
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const ChipInfo('HASIL KONSULTASI', gelap: true),
                      const SizedBox(height: 15),
                      Text(
                        utama?.nama ?? 'Belum ada rekomendasi pasti',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 27,
                          height: 1.18,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.4,
                        ),
                      ),
                      const SizedBox(height: 9),
                      Text(
                        utama == null
                            ? 'Untuk ${hasil.namaSiswa}, data yang masuk '
                                'belum cukup kuat untuk memicu aturan '
                                'jurusan mana pun.'
                            : 'Rekomendasi utama untuk ${hasil.namaSiswa} '
                                'berdasarkan nilai, minat, dan orientasi '
                                'yang kamu isi.',
                        style: const TextStyle(
                          color: Colors.white70,
                          height: 1.55,
                        ),
                      ),
                      if (utama != null) ...[
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 7,
                          runSpacing: 7,
                          children: [
                            ChipInfo('Jalur ${utama.jalur}'),
                            ChipInfo(utama.rumpun),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          Transform.translate(
            offset: const Offset(0, -24),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (hasil.skorSugeno != null) ...[
                    KartuPutih(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Skor Kecocokan (Fuzzy Sugeno)',
                              style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w900,
                                  color:
                                      Theme.of(context).colorScheme.onSurface)),
                          const SizedBox(height: 8),
                          Text(
                            '${(hasil.skorSugeno! * 100).toStringAsFixed(1)}% • '
                            'Kategori ${hasil.kategoriSugeno ?? '-'}',
                            style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: Theme.of(context).colorScheme.primary),
                          ),
                          const SizedBox(height: 6),
                          Text(
                              'Dihitung dari rata-rata nilai, minat teori, dan minat praktik '
                              'dengan 27 aturan Sugeno orde-nol (Heri dkk. 2026).',
                              style: TextStyle(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                  height: 1.6)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],
                  if (hasil.peringkatTopsis.isNotEmpty) ...[
                    KartuPutih(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Peringkat Jurusan (TOPSIS)',
                              style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w900,
                                  color:
                                      Theme.of(context).colorScheme.onSurface)),
                          const SizedBox(height: 8),
                          for (final t in hasil.peringkatTopsis)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 3),
                              child: Row(children: [
                                Text('${t.peringkat}. ',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w800)),
                                Expanded(child: Text(t.nama)),
                                Text('Vi ${t.nilaiVi.toStringAsFixed(3)}',
                                    style: TextStyle(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onSurfaceVariant)),
                              ]),
                            ),
                          const SizedBox(height: 6),
                          Text(
                              '6 kriteria berbobot adaptif (Khalidzah dkk. 2025). '
                              'Rekomendasi utama tetap dari Forward Chaining.',
                              style: TextStyle(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                  height: 1.6)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],
                  if (utama == null)
                    KartuPutih(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              IkonKotak(
                                ikon: Icons.info_outline,
                                warnaLatar: Color(0xFFFEF3C7),
                                warnaIkon: Color(0xFFD97706),
                              ),
                              SizedBox(width: 13),
                              Expanded(
                                child: Text(
                                  'Data belum cukup kuat',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w900,
                                    color:
                                        Theme.of(context).colorScheme.onSurface,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 13),
                          Text(
                            'Belum ada aturan yang terpenuhi penuh, jadi '
                            'sistem belum bisa memberikan rekomendasi pasti. '
                            'Coba konsultasi lagi dengan melengkapi nilai '
                            'rapor dan minat yang paling kamu kuasai, '
                            'misalnya nilai mata pelajaran terkuatmu dan '
                            'skor minat teori/praktiknya.',
                            style: TextStyle(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                              height: 1.6,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    KartuPutih(
                      onTap: () => _bukaDetail(context, utama),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Kenapa jurusan ini?',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                          SizedBox(height: 7),
                          Text(
                            utama.deskripsi,
                            style: TextStyle(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                              height: 1.6,
                            ),
                          ),
                          SizedBox(height: 10),
                          Text(
                            'Prospek: ${utama.prospek}',
                            style: TextStyle(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                              height: 1.6,
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Row(
                            children: [
                              Text(
                                'Lihat detail jurusan',
                                style: TextStyle(
                                  color: Color(0xFF6D28D9),
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Icon(
                                Icons.chevron_right,
                                color: Color(0xFF6D28D9),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  if (hasil.alternatif.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    KartuPutih(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Alternatif lain',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                          for (final j in hasil.alternatif)
                            BarisMenu(
                              ikon: Icons.school_outlined,
                              warnaLatar: const Color(0xFFFCE7F3),
                              warnaIkon: WarnaAplikasi.pink,
                              judul: j.nama,
                              keterangan: 'Jalur ${j.jalur} • ${j.rumpun}',
                              onTap: () => _bukaDetail(context, j),
                            ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  KartuPutih(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Jejak penalaran Forward Chaining',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Aturan yang terpicu, berurutan dari fakta awal '
                          'sampai kesimpulan jurusan.',
                          style: TextStyle(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                            height: 1.55,
                          ),
                        ),
                        if (hasil.aturanTerpicu.isEmpty) ...[
                          SizedBox(height: 12),
                          Text(
                            'Belum ada aturan yang terpicu pada konsultasi ini.',
                            style: TextStyle(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
                          ),
                        ] else
                          for (final a in hasil.aturanTerpicu)
                            Padding(
                              padding: const EdgeInsets.only(top: 14),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ChipInfo(a.id, gelap: true),
                                  const SizedBox(width: 11),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'IF ${a.premis.join(' AND ')} '
                                          'THEN ${a.kesimpulan}',
                                          style: TextStyle(
                                            fontWeight: FontWeight.w800,
                                            fontSize: 12,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onSurface,
                                          ),
                                        ),
                                        SizedBox(height: 3),
                                        Text(
                                          a.penjelasan,
                                          style: TextStyle(
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onSurfaceVariant,
                                            fontSize: 12,
                                            height: 1.5,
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
                  ),
                  const SizedBox(height: 14),
                  KartuPutih(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Fakta akhir',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                        SizedBox(height: 12),
                        if (hasil.faktaAkhir.isEmpty)
                          Text(
                            'Tidak ada fakta yang terbentuk.',
                            style: TextStyle(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
                          )
                        else
                          Wrap(
                            spacing: 7,
                            runSpacing: 7,
                            children: [
                              for (final f in hasil.faktaAkhir) ChipInfo(f),
                            ],
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  TombolGradasi(
                    teks: 'Lihat Riwayat',
                    ikon: Icons.history,
                    onPressed: onLihatRiwayat ??
                        () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const RiwayatScreen(),
                              ),
                            ),
                  ),
                  const SizedBox(height: 11),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: onKonsultasiLagi ??
                          () => Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const KonsultasiScreen(),
                                ),
                              ),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text(
                        'Konsultasi Lagi',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
