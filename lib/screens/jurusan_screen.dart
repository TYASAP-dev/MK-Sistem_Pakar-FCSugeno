import 'package:flutter/material.dart';

import '../data/knowledge_base.dart';
import '../models/models.dart';
import '../utils/tema_aplikasi.dart';
import '../widgets/komponen_ui.dart';

// ============================================================================
// DAFTAR JURUSAN + DETAIL JURUSAN (tampilan mockup)
// Daftar dari knowledge_base lokal (7 jurusan), filter Semua/SMA/SMK dan
// pencarian berfungsi. Ketuk kartu -> Detail Jurusan, dari sana bisa
// langsung cek kecocokan lewat tab Konsultasi.
// Tujuan file: lib/screens/jurusan_screen.dart (menimpa yang lama)
// ============================================================================

class DaftarJurusanScreen extends StatefulWidget {
  final VoidCallback? onMulaiKonsultasi;

  const DaftarJurusanScreen({super.key, this.onMulaiKonsultasi});

  @override
  State<DaftarJurusanScreen> createState() => _DaftarJurusanScreenState();
}

class _DaftarJurusanScreenState extends State<DaftarJurusanScreen> {
  String _filterJalur = 'Semua';
  String _kataKunci = '';

  static const _gayaJurusan = <String, (IconData, Color, Color)>{
    'SMA_IPA': (Icons.science_outlined, Color(0xFFEDE9FE), WarnaAplikasi.ungu),
    'SMA_IPS': (Icons.groups_outlined, Color(0xFFDBEAFE), WarnaAplikasi.biru),
    'SMA_BAHASA': (
      Icons.translate_outlined,
      Color(0xFFFCE7F3),
      WarnaAplikasi.pink
    ),
    'SMK_TKJ': (Icons.computer_outlined, Color(0xFFDBEAFE), WarnaAplikasi.biru),
    'SMK_DKV': (Icons.palette_outlined, Color(0xFFFCE7F3), WarnaAplikasi.pink),
    'SMK_AKUNTANSI': (
      Icons.calculate_outlined,
      Color(0xFFCCFBF1),
      WarnaAplikasi.teal
    ),
    'SMK_TEKNOLOGI': (
      Icons.precision_manufacturing_outlined,
      Color(0xFFFEF3C7),
      Color(0xFFD97706)
    ),
  };

  List<Jurusan> get _daftarTampil {
    final kunci = _kataKunci.trim().toLowerCase();
    return daftarJurusan.where((j) {
      final cocokJalur = _filterJalur == 'Semua' || j.jalur == _filterJalur;
      final cocokKata = kunci.isEmpty ||
          j.nama.toLowerCase().contains(kunci) ||
          j.rumpun.toLowerCase().contains(kunci) ||
          j.kode.toLowerCase().contains(kunci);
      return cocokJalur && cocokKata;
    }).toList();
  }

  void _bukaDetail(Jurusan jurusan) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailJurusanScreen(
          jurusan: jurusan,
          onMulaiKonsultasi: widget.onMulaiKonsultasi == null
              ? null
              : () {
                  Navigator.pop(context);
                  widget.onMulaiKonsultasi!();
                },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final daftar = _daftarTampil;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(20, 22, 20, 110),
          children: [
            Text(
              'Jelajahi pilihan',
              style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontSize: 12),
            ),
            SizedBox(height: 3),
            Text(
              'Jurusan SMA & SMK',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.w900,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              onChanged: (v) => setState(() => _kataKunci = v),
              decoration: const InputDecoration(
                hintText: 'Cari jurusan atau rumpun ilmu',
                prefixIcon: Icon(Icons.search),
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              children: [
                for (final filter in const ['Semua', 'SMA', 'SMK'])
                  ChoiceChip(
                    label: Text(filter),
                    selected: _filterJalur == filter,
                    onSelected: (_) => setState(() => _filterJalur = filter),
                    selectedColor: WarnaAplikasi.ungu,
                    labelStyle: TextStyle(
                      color: _filterJalur == filter
                          ? Colors.white
                          : const Color(0xFF4F46E5),
                      fontWeight: FontWeight.w800,
                    ),
                    showCheckmark: false,
                  ),
              ],
            ),
            SizedBox(height: 16),
            if (daftar.isEmpty)
              KartuPutih(
                child: Text(
                  'Tidak ada jurusan yang cocok dengan filter dan '
                  'kata kunci itu. Coba kata kunci lain ya.',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    height: 1.55,
                  ),
                ),
              )
            else
              for (final j in daftar) ...[
                KartuPutih(
                  onTap: () => _bukaDetail(j),
                  child: Row(
                    children: [
                      IkonKotak(
                        ikon: _gayaJurusan[j.kode]?.$1 ?? Icons.school_outlined,
                        warnaLatar:
                            _gayaJurusan[j.kode]?.$2 ?? const Color(0xFFEEF2FF),
                        warnaIkon:
                            _gayaJurusan[j.kode]?.$3 ?? WarnaAplikasi.ungu,
                        ukuran: 52,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              j.nama,
                              style: TextStyle(
                                fontWeight: FontWeight.w900,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              j.rumpun,
                              style: TextStyle(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 8),
                            ChipInfo('Jalur ${j.jalur}'),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right,
                        color: Color(0xFF98A2B3),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],
          ],
        ),
      ),
    );
  }
}

class DetailJurusanScreen extends StatelessWidget {
  final Jurusan jurusan;
  final VoidCallback? onMulaiKonsultasi;

  const DetailJurusanScreen({
    super.key,
    required this.jurusan,
    this.onMulaiKonsultasi,
  });

  @override
  Widget build(BuildContext context) {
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
                      ChipInfo('${jurusan.jalur} • ${jurusan.rumpun}',
                          gelap: true),
                      const SizedBox(height: 15),
                      Text(
                        jurusan.nama,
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
                        jurusan.deskripsi,
                        style: const TextStyle(
                          color: Colors.white70,
                          height: 1.55,
                        ),
                      ),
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
                children: [
                  KartuPutih(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Prospek setelah lulus',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                        SizedBox(height: 7),
                        Text(
                          jurusan.prospek,
                          style: TextStyle(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                            height: 1.6,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 7,
                          runSpacing: 7,
                          children: [
                            ChipInfo('Kode ${jurusan.kode}'),
                            ChipInfo('Jalur ${jurusan.jalur}'),
                            ChipInfo(jurusan.rumpun),
                          ],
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
                          'Tentang jurusan ini',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                        SizedBox(height: 7),
                        Text(
                          jurusan.deskripsi,
                          style: TextStyle(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                            height: 1.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (onMulaiKonsultasi != null) ...[
                    const SizedBox(height: 18),
                    TombolGradasi(
                      teks: 'Cek Kecocokanku',
                      ikon: Icons.explore_outlined,
                      onPressed: onMulaiKonsultasi,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
