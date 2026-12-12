import 'dart:io';

import 'package:flutter/material.dart';

import '../../backend/layanan/auth.dart';
import '../../backend/layanan/status_koneksi.dart';
import '../../backend/layanan/foto_profil.dart';
import '../tema/tema.dart';

// ============================================================================
// KOMPONEN UI BERSAMA (hasil implementasi mockup)
// Hero gradasi, kartu putih, tombol gradasi, ikon kotak berwarna,
// chip, dan avatar foto profil. Dipakai semua layar supaya konsisten.
// Tujuan file: lib/widgets/komponen_ui.dart
// ============================================================================

/// Kepala layar bergradasi noir-emas dengan sudut bawah membulat.
class HeroGradasi extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;

  const HeroGradasi({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(24, 36, 24, 34),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: const BoxDecoration(
        gradient: WarnaAplikasi.gradasiUtama,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(34)),
      ),
      child: child,
    );
  }
}

/// Kartu putih radius 24 dengan bayangan halus.
class KartuPutih extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;

  const KartuPutih({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isi = Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF141416).withValues(alpha: 0.06),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );
    if (onTap == null) return isi;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: isi,
      ),
    );
  }
}

/// Tombol utama bergradasi emas.
class TombolGradasi extends StatelessWidget {
  final String teks;
  final IconData? ikon;
  final VoidCallback? onPressed;

  const TombolGradasi({
    super.key,
    required this.teks,
    this.ikon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final aktif = onPressed != null;
    return Opacity(
      opacity: aktif ? 1 : 0.55,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: WarnaAplikasi.gradasiTombol,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: WarnaAplikasi.emas.withValues(alpha: 0.35),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 15),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (ikon != null) ...[
                    Icon(ikon, color: WarnaAplikasi.noir, size: 19),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    teks,
                    style: const TextStyle(
                      color: WarnaAplikasi.noir,
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Ikon di dalam kotak berwarna lembut (menu grid, daftar, profil).
class IkonKotak extends StatelessWidget {
  final IconData ikon;
  final Color warnaLatar;
  final Color warnaIkon;
  final double ukuran;

  const IkonKotak({
    super.key,
    required this.ikon,
    required this.warnaLatar,
    required this.warnaIkon,
    this.ukuran = 44,
  });

  @override
  Widget build(BuildContext context) {
    // Di mode gelap kotak ivory terang diganti noir hangat dan
    // ikonnya emas, supaya tetap harmonis dengan Noir Gold.
    final gelap = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: ukuran,
      height: ukuran,
      decoration: BoxDecoration(
        color: gelap ? const Color(0xFF26221A) : warnaLatar,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Icon(
        ikon,
        color: gelap ? WarnaAplikasi.aksenGelap : warnaIkon,
        size: ukuran * 0.52,
      ),
    );
  }
}

/// Chip kecil untuk label fakta, aturan, jalur, dan sebagainya.
class ChipInfo extends StatelessWidget {
  final String teks;
  final bool gelap;

  const ChipInfo(this.teks, {super.key, this.gelap = false});

  @override
  Widget build(BuildContext context) {
    final modeGelap = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: gelap
            ? WarnaAplikasi.ivory.withValues(alpha: 0.14)
            : modeGelap
                ? const Color(0xFF26221A)
                : const Color(0xFFF1EAD9),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        teks,
        style: TextStyle(
          color: gelap
              ? WarnaAplikasi.ivory
              : modeGelap
                  ? WarnaAplikasi.emasMuda
                  : WarnaAplikasi.emasTua,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

String inisialNama(String nama) {
  final bagian = nama.trim().split(RegExp(r'\s+'));
  if (bagian.isEmpty || bagian.first.isEmpty) return '?';
  if (bagian.length == 1) return bagian.first[0].toUpperCase();
  return (bagian.first[0] + bagian[1][0]).toUpperCase();
}

/// Avatar foto profil akun aktif.
/// Prioritas gambar: URL foto di Supabase Storage
/// (akun_pengguna.foto_profil, ikut akun di HP lain), lalu salinan
/// lokal di HP sebagai fallback offline, terakhir inisial nama di atas
/// gradasi emas.
/// [penandaMuatUlang] diganti nilainya untuk memaksa muat ulang
/// setelah foto diganti.
class AvatarProfil extends StatefulWidget {
  final double ukuran;
  final Object? penandaMuatUlang;

  /// Tampilkan dot status di pojok kanan bawah foto:
  /// hijau = aplikasi sedang aktif dibuka (online),
  /// abu-abu = aplikasi di latar belakang.
  final bool tampilkanStatusOnline;

  /// Badge pensil di kanan bawah foto (pengganti dot online di
  /// Edit Profil). [onBadgeEdit] dipanggil saat badge/foto dipencet.
  final bool tampilkanBadgeEdit;
  final VoidCallback? onBadgeEdit;

  const AvatarProfil({
    super.key,
    this.ukuran = 54,
    this.penandaMuatUlang,
    this.tampilkanStatusOnline = true,
    this.tampilkanBadgeEdit = false,
    this.onBadgeEdit,
  });

  @override
  State<AvatarProfil> createState() => _AvatarProfilState();
}

class _AvatarProfilState extends State<AvatarProfil>
    with WidgetsBindingObserver {
  bool _online = true;

  double get ukuran => widget.ukuran;

  @override
  void initState() {
    super.initState();
    StatusKoneksiService.mulai();
    WidgetsBinding.instance.addObserver(this);
    final awal = WidgetsBinding.instance.lifecycleState;
    _online = awal == null || awal == AppLifecycleState.resumed;
  }

  @override
  void dispose() {
    StatusKoneksiService.berhenti();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final online = state == AppLifecycleState.resumed;
    if (online != _online && mounted) {
      setState(() => _online = online);
    }
  }

  Widget _inisial(String nama) {
    return Container(
      width: ukuran,
      height: ukuran,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [Color(0xFFC9A24B), Color(0xFF8A6A24)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Text(
        inisialNama(nama),
        style: TextStyle(
          color: WarnaAplikasi.noir,
          fontWeight: FontWeight.w900,
          fontSize: ukuran * 0.34,
        ),
      ),
    );
  }

  Widget _foto(ImageProvider sumber, String nama) {
    return Image(
      image: sumber,
      width: ukuran,
      height: ukuran,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => _inisial(nama),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pengguna = AuthService.penggunaAktif;
    final nama = pengguna?.nama ?? 'Pengguna';
    final urlFoto = pengguna?.urlFotoProfil;
    return FutureBuilder<String?>(
      key: ValueKey(widget.penandaMuatUlang),
      future: FotoProfilService.muatPath(),
      builder: (context, snapshot) {
        final pathLokal = snapshot.data;
        final Widget isi;
        if (urlFoto != null && urlFoto.isNotEmpty) {
          isi = _foto(NetworkImage(urlFoto), nama);
        } else if (pathLokal != null) {
          isi = _foto(FileImage(File(pathLokal)), nama);
        } else {
          isi = _inisial(nama);
        }
        final avatar = Container(
          width: ukuran,
          height: ukuran,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: WarnaAplikasi.ivory, width: ukuran > 80 ? 5 : 3),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.16),
                blurRadius: 16,
                offset: const Offset(0, 7),
              ),
            ],
          ),
          child: ClipOval(child: isi),
        );
        if (widget.tampilkanBadgeEdit) {
          final badge = (ukuran * 0.34).clamp(26.0, 40.0);
          return GestureDetector(
            onTap: widget.onBadgeEdit,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                avatar,
                Positioned(
                  right: -2,
                  bottom: -2,
                  child: Container(
                    width: badge,
                    height: badge,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: WarnaAplikasi.gradasiTombol,
                      border: Border.all(color: WarnaAplikasi.ivory, width: 3),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.18),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.edit,
                      color: WarnaAplikasi.noir,
                      size: badge * 0.48,
                    ),
                  ),
                ),
              ],
            ),
          );
        }
        if (!widget.tampilkanStatusOnline) return avatar;
        // Dot status online di pojok kanan bawah foto profil,
        // standar seperti WhatsApp/Instagram.
        final dot = (ukuran * 0.27).clamp(12.0, 30.0);
        return Stack(
          clipBehavior: Clip.none,
          children: [
            avatar,
            Positioned(
              right: ukuran * 0.03,
              bottom: ukuran * 0.03,
              child: ValueListenableBuilder<bool>(
                valueListenable: StatusKoneksiService.online,
                builder: (context, adaInternet, _) => Container(
                  width: dot,
                  height: dot,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    // Merah = tidak ada internet, hijau = online,
                    // abu-abu = aplikasi di latar belakang.
                    color: !adaInternet
                        ? const Color(0xFFEF4444)
                        : _online
                            ? const Color(0xFF22C55E)
                            : const Color(0xFF9CA3AF),
                    border: Border.all(
                      color: WarnaAplikasi.ivory,
                      width: ukuran > 80 ? 3.5 : 2.5,
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Baris menu di kartu profil / daftar.
class BarisMenu extends StatelessWidget {
  final IconData ikon;
  final Color warnaLatar;
  final Color warnaIkon;
  final String judul;
  final String keterangan;
  final VoidCallback? onTap;
  final Widget? trailing;

  const BarisMenu({
    super.key,
    required this.ikon,
    required this.warnaLatar,
    required this.warnaIkon,
    required this.judul,
    this.keterangan = '',
    this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 13),
        child: Row(
          children: [
            IkonKotak(
              ikon: ikon,
              warnaLatar: warnaLatar,
              warnaIkon: warnaIkon,
              ukuran: 42,
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    judul,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  if (keterangan.isNotEmpty) ...[
                    SizedBox(height: 2),
                    Text(
                      keterangan,
                      style: TextStyle(
                        color:
                            Theme.of(context).colorScheme.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            trailing ??
                const Icon(Icons.chevron_right, color: Color(0xFF8A8478)),
          ],
        ),
      ),
    );
  }
}
