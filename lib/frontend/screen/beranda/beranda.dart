import 'package:flutter/material.dart';

import '../../../backend/data/model.dart';
import '../../../backend/layanan/auth.dart';
import '../../../backend/layanan/riwayat.dart';
import '../../tema/tema.dart';
import '../../komponen/komponen_ui.dart';

// ============================================================================
// DASHBOARD / BERANDA (tab pertama shell utama)
// Sapaan + avatar foto profil, kartu rekomendasi terakhir dari riwayat
// di DATABASE akun ini, menu grid, dan profil kekuatan dari fakta hasil
// terakhir. Tidak ada riwayat lokal.
// Semua angka/isi berasal dari data nyata riwayat akun ini; kalau belum
// ada konsultasi, yang tampil ajakan mulai, bukan data contoh.
// Tujuan file: lib/screens/home_screen.dart (menimpa yang lama)
// ============================================================================

class HomeScreen extends StatefulWidget {
  final ValueChanged<int>? onPindahTab;
  final ValueChanged<HasilKonsultasi>? onTampilkanHasil;

  const HomeScreen({
    super.key,
    this.onPindahTab,
    this.onTampilkanHasil,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Dimuat sekali per kunjungan tab (key dari main_container berubah
  // tiap pindah tab), langsung dari database.
  late final Future<List<HasilKonsultasi>> _muatanRiwayat;

  @override
  void initState() {
    super.initState();
    _muatanRiwayat = RiwayatService.muat();
  }

  static const _labelKekuatan = <String, String>{
    'SAINS_KUAT': 'Kekuatan Sains',
    'SOSIAL_KUAT': 'Kekuatan Sosial',
    'BAHASA_KUAT': 'Kekuatan Bahasa',
    'TEKNIS_KUAT': 'Kekuatan Teknis',
    'KOMPUTER_KUAT': 'Kekuatan Komputer',
    'GRAFIS_KUAT': 'Kekuatan Grafis',
    'EKONOMI_KUAT': 'Kekuatan Ekonomi',
    'SIAP_KERJA_TEKNIS': 'Siap Kerja Teknis',
  };

  String _sapaan() {
    final jam = DateTime.now().hour;
    if (jam < 11) return 'Halo, selamat pagi';
    if (jam < 15) return 'Halo, selamat siang';
    if (jam < 19) return 'Halo, selamat sore';
    return 'Halo, selamat malam';
  }

  @override
  Widget build(BuildContext context) {
    final pengguna = AuthService.penggunaAktif;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: FutureBuilder<List<HasilKonsultasi>>(
          future: _muatanRiwayat,
          builder: (context, snapshot) {
            final daftar = snapshot.data ?? [];
            final terakhir = daftar.isEmpty ? null : daftar.first;
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
              children: [
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => widget.onPindahTab?.call(4),
                      child: const AvatarProfil(ukuran: 54),
                    ),
                    SizedBox(width: 13),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _sapaan(),
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                              fontSize: 12,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            pengguna?.nama ?? 'Pengguna',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Pintasan tema di posisi bekas ikon orang:
                    // hanya Terang <-> Gelap. Pilihan 3 mode
                    // (termasuk Ikuti Sistem) ada di Profil.
                    IconButton(
                      onPressed: () => TemaService.toggleTerangGelap(
                        Theme.of(context).brightness,
                      ),
                      icon: Icon(
                        Theme.of(context).brightness == Brightness.dark
                            ? Icons.light_mode_outlined
                            : Icons.dark_mode_outlined,
                      ),
                      tooltip: Theme.of(context).brightness ==
                              Brightness.dark
                          ? 'Ganti ke tema terang'
                          : 'Ganti ke tema gelap',
                      style: IconButton.styleFrom(
                        backgroundColor:
                            Theme.of(context).colorScheme.surface,
                        foregroundColor:
                            Theme.of(context).colorScheme.onSurface,
                        side: BorderSide(
                          color:
                              Theme.of(context).colorScheme.outlineVariant,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                if (snapshot.connectionState != ConnectionState.done)
                  const KartuPutih(
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (snapshot.hasError)
                  KartuPutih(
                    child: Text(
                      'Rekomendasi terakhir gagal dimuat dari database. '
                      'Periksa koneksi internetmu, lalu buka tab ini lagi.',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        height: 1.55,
                      ),
                    ),
                  )
                else if (terakhir == null)
                  _KartuAjakanKonsultasi(
                    onMulai: () => widget.onPindahTab?.call(2),
                  )
                else
                  _KartuRekomendasiTerakhir(
                    hasil: terakhir,
                    onLihat: () => widget.onTampilkanHasil?.call(terakhir),
                    onKonsultasiLagi: () => widget.onPindahTab?.call(2),
                  ),
                SizedBox(height: 24),
                Text(
                  'Mau mulai dari mana?',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 13),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.95,
                  children: [
                    _MenuDashboard(
                      ikon: Icons.fact_check_outlined,
                      warnaLatar: const Color(0xFFF1E8D2),
                      warnaIkon: WarnaAplikasi.emasTua,
                      judul: 'Konsultasi',
                      keterangan: 'Nilai, minat, dan orientasi karier.',
                      onTap: () => widget.onPindahTab?.call(2),
                    ),
                    _MenuDashboard(
                      ikon: Icons.menu_book_outlined,
                      warnaLatar: const Color(0xFFEFE6D0),
                      warnaIkon: WarnaAplikasi.emas,
                      judul: 'Jelajahi Jurusan',
                      keterangan: '7 pilihan SMA dan SMK.',
                      onTap: () => widget.onPindahTab?.call(1),
                    ),
                    _MenuDashboard(
                      ikon: Icons.history,
                      warnaLatar: const Color(0xFFF3E9D7),
                      warnaIkon: WarnaAplikasi.perunggu,
                      judul: 'Riwayat',
                      keterangan: daftar.isEmpty
                          ? 'Belum ada hasil konsultasi.'
                          : '${daftar.length} hasil tersimpan di database.',
                      onTap: () => widget.onPindahTab?.call(3),
                    ),
                    _MenuDashboard(
                      ikon: Icons.person_outline,
                      warnaLatar: const Color(0xFFE9E4D8),
                      warnaIkon: WarnaAplikasi.zaitunEmas,
                      judul: 'Profil Saya',
                      keterangan: 'Foto dan data akunmu.',
                      onTap: () => widget.onPindahTab?.call(4),
                    ),
                  ],
                ),
                if (terakhir != null) ...[
                  const SizedBox(height: 16),
                  _KartuProfilKekuatan(
                    hasil: terakhir,
                    labelKekuatan: _labelKekuatan,
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _KartuAjakanKonsultasi extends StatelessWidget {
  final VoidCallback onMulai;

  const _KartuAjakanKonsultasi({required this.onMulai});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: WarnaAplikasi.gradasiRekomendasi,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ChipInfo('MULAI DARI SINI', gelap: true),
          const SizedBox(height: 14),
          const Text(
            'Belum ada rekomendasi',
            style: TextStyle(
              color: WarnaAplikasi.ivory,
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Isi nilai rapor, minat, dan rencanamu setelah lulus. '
            'Sistem akan menalar dengan Forward Chaining dan '
            'memberikan rekomendasi jurusan yang paling cocok.',
            style: TextStyle(color: Color(0xFFD8CFBB), height: 1.55),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: onMulai,
              style: FilledButton.styleFrom(
                backgroundColor: WarnaAplikasi.ivory,
                foregroundColor: const Color(0xFF8A6A24),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text(
                'Mulai Konsultasi',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _KartuRekomendasiTerakhir extends StatelessWidget {
  final HasilKonsultasi hasil;
  final VoidCallback onLihat;
  final VoidCallback onKonsultasiLagi;

  const _KartuRekomendasiTerakhir({
    required this.hasil,
    required this.onLihat,
    required this.onKonsultasiLagi,
  });

  @override
  Widget build(BuildContext context) {
    final utama = hasil.rekomendasiUtama;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: WarnaAplikasi.gradasiRekomendasi,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ChipInfo('REKOMENDASI TERAKHIR', gelap: true),
          const SizedBox(height: 14),
          Text(
            utama?.nama ?? 'Belum ada rekomendasi pasti',
            style: const TextStyle(
              color: WarnaAplikasi.ivory,
              fontSize: 22,
              height: 1.2,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            utama == null
                ? 'Data konsultasi terakhirmu belum cukup kuat untuk '
                    'memicu aturan jurusan. Coba lengkapi nilai dan '
                    'minat yang paling kamu kuasai.'
                : 'Jalur ${utama.jalur} • ${utama.rumpun}',
            style: const TextStyle(color: Color(0xFFD8CFBB), height: 1.55),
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
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: onLihat,
                  style: FilledButton.styleFrom(
                    backgroundColor: WarnaAplikasi.ivory,
                    foregroundColor: const Color(0xFF8A6A24),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Lihat Penjelasan',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  onPressed: onKonsultasiLagi,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: WarnaAplikasi.ivory,
                    side: const BorderSide(color: Color(0xFFB8AE97)),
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
        ],
      ),
    );
  }
}

class _MenuDashboard extends StatelessWidget {
  final IconData ikon;
  final Color warnaLatar;
  final Color warnaIkon;
  final String judul;
  final String keterangan;
  final VoidCallback onTap;

  const _MenuDashboard({
    required this.ikon,
    required this.warnaLatar,
    required this.warnaIkon,
    required this.judul,
    required this.keterangan,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return KartuPutih(
      onTap: onTap,
      padding: const EdgeInsets.all(17),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IkonKotak(ikon: ikon, warnaLatar: warnaLatar, warnaIkon: warnaIkon),
          SizedBox(height: 12),
          Text(
            judul,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w900,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          SizedBox(height: 4),
          Text(
            keterangan,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontSize: 12,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

class _KartuProfilKekuatan extends StatelessWidget {
  final HasilKonsultasi hasil;
  final Map<String, String> labelKekuatan;

  const _KartuProfilKekuatan({
    required this.hasil,
    required this.labelKekuatan,
  });

  @override
  Widget build(BuildContext context) {
    final kekuatan = [
      for (final entri in labelKekuatan.entries)
        if (hasil.faktaAkhir.contains(entri.key)) entri.value,
    ];
    return KartuPutih(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Profil kekuatanmu',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ),
              ChipInfo('Forward Chaining'),
            ],
          ),
          SizedBox(height: 8),
          if (kekuatan.isEmpty)
            Text(
              'Belum ada fakta kekuatan yang terbentuk dari konsultasi '
              'terakhir. Lengkapi nilai dan minatmu, lalu konsultasi lagi.',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                height: 1.55,
              ),
            )
          else
            for (final label in kekuatan)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Row(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: WarnaAplikasi.emas,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.check,
                        color: WarnaAplikasi.noir,
                        size: 15,
                      ),
                    ),
                    const SizedBox(width: 11),
                    Expanded(child: Text(label)),
                    const Text(
                      'Terbentuk',
                      style: TextStyle(
                        color: WarnaAplikasi.zaitunEmas,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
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
