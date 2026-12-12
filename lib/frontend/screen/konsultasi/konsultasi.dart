import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../backend/logika/fc/mesin_fc.dart';
import '../../../backend/logika/sugeno/mesin_sugeno.dart';
import '../../../backend/logika/topsis/mesin_topsis.dart';
import '../../../backend/data/model.dart';
import '../../../backend/layanan/api.dart';
import '../../../backend/layanan/auth.dart';
import '../../komponen/notifikasi.dart';
import '../../tema/tema.dart';
import '../../../backend/data/validator.dart';
import '../../komponen/komponen_ui.dart';
import 'hasil_konsultasi.dart';

// ============================================================================
// KONSULTASI (tampilan mockup: kartu-kartu form)
// Logika dipertahankan persis dari versi sebelumnya:
// nilai rapor teks tervalidasi 0-100, slider minat teori/praktik,
// dropdown mapel favorit/hobi/orientasi, proses Forward Chaining,
// simpan hasil HANYA ke database via RPC simpan_konsultasi (tidak ada
// riwayat lokal), popup sukses/gagal, lalu tampil Hasil. Kalau simpan
// ke database gagal (offline), pengguna diberi tahu jujur bahwa hasil
// tidak tersimpan; hasil tetap ditampilkan.
// Di dalam shell utama, Hasil ditampilkan lewat callback onHasil supaya
// nav bar dan tab tidak tertumpuk route.
// Tujuan file: lib/screens/konsultasi_screen.dart (menimpa yang lama)
// ============================================================================

class KonsultasiScreen extends StatefulWidget {
  final ValueChanged<HasilKonsultasi>? onHasil;

  const KonsultasiScreen({super.key, this.onHasil});

  @override
  State<KonsultasiScreen> createState() => _KonsultasiScreenState();
}

class _KonsultasiScreenState extends State<KonsultasiScreen> {
  final _formKey = GlobalKey<FormState>();
  final _input = InputSiswa();
  final _namaCtrl = TextEditingController();
  bool _sedangProses = false;

  late final _mtkCtrl = TextEditingController(text: '${_input.nilaiMatematika}');
  late final _ipaCtrl = TextEditingController(text: '${_input.nilaiIpa}');
  late final _ipsCtrl = TextEditingController(text: '${_input.nilaiIps}');
  late final _bIndoCtrl =
      TextEditingController(text: '${_input.nilaiBahasaIndonesia}');
  late final _bIngCtrl =
      TextEditingController(text: '${_input.nilaiBahasaInggris}');
  late final _infoCtrl =
      TextEditingController(text: '${_input.nilaiInformatika}');
  late final _seniCtrl = TextEditingController(text: '${_input.nilaiSeni}');

  @override
  void initState() {
    super.initState();
    // Nama siswa otomatis terisi dari nama akun yang login (boleh diubah).
    _namaCtrl.text = AuthService.penggunaAktif?.nama ?? '';
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _mtkCtrl.dispose();
    _ipaCtrl.dispose();
    _ipsCtrl.dispose();
    _bIndoCtrl.dispose();
    _bIngCtrl.dispose();
    _infoCtrl.dispose();
    _seniCtrl.dispose();
    super.dispose();
  }

  Widget _fieldNilai(String label, TextEditingController ctrl) {
    return TextFormField(
      controller: ctrl,
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(3),
      ],
      decoration: InputDecoration(labelText: label, hintText: '0-100'),
      validator: Validators.nilaiRapor,
    );
  }

  Widget _sliderMinat(String label, int nilai, ValueChanged<int> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(label)),
            ChipInfo('$nilai dari 5'),
          ],
        ),
        Slider(
          value: nilai.toDouble(),
          min: 1,
          max: 5,
          divisions: 4,
          label: '$nilai',
          onChanged: (v) => setState(() => onChanged(v.round())),
        ),
      ],
    );
  }

  Widget _dropdown({
    required String label,
    required String nilai,
    required List<String> pilihan,
    required ValueChanged<String> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: nilai,
      decoration: InputDecoration(labelText: label),
      items: pilihan
          .map((e) => DropdownMenuItem(value: e, child: Text(e)))
          .toList(),
      onChanged: (v) {
        if (v != null) setState(() => onChanged(v));
      },
      validator: Validators.wajibPilih,
    );
  }

  Future<void> _proses() async {
    if (_sedangProses) return;
    // Validasi SEMUA isian form dulu. Kalau ada yang salah, field-nya
    // ditandai merah oleh validator dan proses tidak dilanjutkan.
    if (!_formKey.currentState!.validate()) {
      await popupGagal(
        context,
        judul: 'Konsultasi Gagal',
        pesan: 'Masih ada isian yang belum benar, periksa yang '
            'ditandai merah ya.',
      );
      return;
    }
    setState(() => _sedangProses = true);
    _input.nama = _namaCtrl.text.trim();
    _input.nilaiMatematika = int.parse(_mtkCtrl.text);
    _input.nilaiIpa = int.parse(_ipaCtrl.text);
    _input.nilaiIps = int.parse(_ipsCtrl.text);
    _input.nilaiBahasaIndonesia = int.parse(_bIndoCtrl.text);
    _input.nilaiBahasaInggris = int.parse(_bIngCtrl.text);
    _input.nilaiInformatika = int.parse(_infoCtrl.text);
    _input.nilaiSeni = int.parse(_seniCtrl.text);
    final hasilFc = jalankanForwardChaining(_input);
    // FC menentukan rekomendasi (Wardani 2022), Sugeno memberi skor
    // kecocokan (Heri 2026), TOPSIS memberi peringkat (Khalidzah 2025).
    final rataRata = (_input.nilaiMatematika + _input.nilaiIpa +
            _input.nilaiIps + _input.nilaiBahasaIndonesia +
            _input.nilaiBahasaInggris + _input.nilaiInformatika +
            _input.nilaiSeni) /
        7;
    final sugeno = hitungSugeno(
        nilaiRataRata: rataRata,
        minatTeori: _input.minatTeori,
        minatPraktik: _input.minatPraktik);
    final hasil = HasilKonsultasi(
      namaSiswa: hasilFc.namaSiswa,
      rekomendasiUtama: hasilFc.rekomendasiUtama,
      alternatif: hasilFc.alternatif,
      faktaAkhir: hasilFc.faktaAkhir,
      aturanTerpicu: hasilFc.aturanTerpicu,
      waktu: hasilFc.waktu,
      skorSugeno: sugeno.skor,
      kategoriSugeno: sugeno.kategori,
      peringkatTopsis: hitungTopsis(_input),
    );
    final demo = AuthService.apakahDemo;
    var tersimpanDiDatabase = false;
    if (!demo) {
      // Satu-satunya penyimpanan: database Supabase lewat RPC.
      // Tidak ada lagi riwayat lokal di HP.
      try {
        await ApiService.simpanHasil(hasil,
            penggunaId: AuthService.penggunaAktif?.id, input: _input);
        tersimpanDiDatabase = true;
      } catch (_) {
        tersimpanDiDatabase = false;
      }
    }
    // Akun demo: hasil hanya ditampilkan, tidak disimpan ke mana pun.
    if (!mounted) return;
    setState(() => _sedangProses = false);
    if (!demo && !tersimpanDiDatabase) {
      // Jujur ke pengguna: hasil tampil, tapi TIDAK tersimpan karena
      // gagal terhubung ke database. Konsultasi ulang saat online
      // supaya masuk riwayat.
      await popupGagal(
        context,
        judul: 'Tidak Tersimpan',
        pesan: 'Hasil konsultasi tidak tersimpan ke database. '
            'Pastikan terhubung ke internet, lalu konsultasi lagi '
            'supaya masuk riwayat.',
      );
    } else {
      // Popup dulu: konsultasi berhasil diproses. Ke Hasil setelah OK.
      await popupSukses(
        context,
        judul: 'Konsultasi Berhasil',
        pesan: '',
      );
    }
    if (!mounted) return;
    if (widget.onHasil != null) {
      widget.onHasil!(hasil);
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => HasilScreen(hasil: hasil)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 110),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Analisis nilai dan minatmu',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                            fontSize: 12,
                          ),
                        ),
                        SizedBox(height: 3),
                        Text(
                          'Konsultasi Jurusan',
                          style: TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.w900,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ChipInfo('30 aturan'),
                ],
              ),
              const SizedBox(height: 16),
              KartuPutih(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _JudulKartu(
                      ikon: Icons.person_outline,
                      warnaLatar: Color(0xFFF1E8D2),
                      warnaIkon: WarnaAplikasi.emasTua,
                      judul: 'Data siswa',
                      keterangan: 'Nama yang akan tampil di hasil konsultasi.',
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _namaCtrl,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Nama siswa',
                        prefixIcon: Icon(Icons.badge_outlined),
                      ),
                      validator: Validators.nama,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              KartuPutih(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _JudulKartu(
                      ikon: Icons.grade_outlined,
                      warnaLatar: Color(0xFFEFE6D0),
                      warnaIkon: WarnaAplikasi.emas,
                      judul: 'Nilai rapor',
                      keterangan:
                          'Isi nilai 0-100. Nilai 80 ke atas dianggap tinggi.',
                    ),
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _fieldNilai('Matematika', _mtkCtrl)),
                        const SizedBox(width: 12),
                        Expanded(child: _fieldNilai('IPA', _ipaCtrl)),
                      ],
                    ),
                    const SizedBox(height: 13),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _fieldNilai('IPS', _ipsCtrl)),
                        const SizedBox(width: 12),
                        Expanded(
                            child: _fieldNilai('Informatika', _infoCtrl)),
                      ],
                    ),
                    const SizedBox(height: 13),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                            child: _fieldNilai('B. Indonesia', _bIndoCtrl)),
                        const SizedBox(width: 12),
                        Expanded(child: _fieldNilai('B. Inggris', _bIngCtrl)),
                      ],
                    ),
                    const SizedBox(height: 13),
                    _fieldNilai('Seni / Prakarya', _seniCtrl),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              KartuPutih(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _JudulKartu(
                      ikon: Icons.favorite_outline,
                      warnaLatar: Color(0xFFF3E9D7),
                      warnaIkon: WarnaAplikasi.perunggu,
                      judul: 'Minat belajar',
                      keterangan:
                          'Skor 4-5 dianggap minat tinggi oleh sistem.',
                    ),
                    const SizedBox(height: 16),
                    _sliderMinat('Minat belajar teori', _input.minatTeori,
                        (v) => _input.minatTeori = v),
                    _sliderMinat('Minat praktik langsung', _input.minatPraktik,
                        (v) => _input.minatPraktik = v),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              KartuPutih(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _JudulKartu(
                      ikon: Icons.explore_outlined,
                      warnaLatar: Color(0xFFE9E4D8),
                      warnaIkon: WarnaAplikasi.zaitunEmas,
                      judul: 'Pilihan dan rencana',
                      keterangan:
                          'Mapel favorit, hobi, dan rencana setelah lulus.',
                    ),
                    const SizedBox(height: 16),
                    _dropdown(
                      label: 'Mata pelajaran favorit',
                      nilai: _input.mapelFavorit,
                      pilihan: const [
                        'Matematika',
                        'IPA',
                        'IPS / Ekonomi',
                        'Bahasa Indonesia',
                        'Bahasa Inggris',
                        'Informatika',
                        'Seni / Prakarya',
                      ],
                      onChanged: (v) => _input.mapelFavorit = v,
                    ),
                    const SizedBox(height: 13),
                    _dropdown(
                      label: 'Hobi / kegiatan yang paling disukai',
                      nilai: _input.hobi,
                      pilihan: const [
                        'Teknis / ngoprek',
                        'Diskusi / membaca',
                        'Menggambar / desain',
                        'Menghitung / jualan',
                        'Olahraga / kegiatan fisik',
                      ],
                      onChanged: (v) => _input.hobi = v,
                    ),
                    const SizedBox(height: 13),
                    _dropdown(
                      label: 'Rencana setelah lulus',
                      nilai: _input.orientasi,
                      pilihan: const [
                        'Kuliah dulu',
                        'Langsung kerja',
                        'Belum tahu',
                      ],
                      onChanged: (v) => _input.orientasi = v,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              TombolGradasi(
                teks: _sedangProses
                    ? 'Memproses...'
                    : 'Proses dengan Forward Chaining',
                ikon: Icons.psychology_outlined,
                onPressed: _sedangProses ? null : _proses,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _JudulKartu extends StatelessWidget {
  final IconData ikon;
  final Color warnaLatar;
  final Color warnaIkon;
  final String judul;
  final String keterangan;

  const _JudulKartu({
    required this.ikon,
    required this.warnaLatar,
    required this.warnaIkon,
    required this.judul,
    required this.keterangan,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IkonKotak(ikon: ikon, warnaLatar: warnaLatar, warnaIkon: warnaIkon),
        const SizedBox(width: 13),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                judul,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              SizedBox(height: 3),
              Text(
                keterangan,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontSize: 12,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
