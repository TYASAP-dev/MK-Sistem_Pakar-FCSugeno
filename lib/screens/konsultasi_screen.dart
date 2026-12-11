import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../logic/forward_chaining.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../services/riwayat_service.dart';
import '../utils/notifikasi.dart';
import '../utils/validators.dart';
import 'hasil_screen.dart';

class KonsultasiScreen extends StatefulWidget {
  const KonsultasiScreen({super.key});

  @override
  State<KonsultasiScreen> createState() => _KonsultasiScreenState();
}

class _KonsultasiScreenState extends State<KonsultasiScreen> {
  final _formKey = GlobalKey<FormState>();
  final _input = InputSiswa();
  final _namaCtrl = TextEditingController();

  // Nilai rapor sekarang diisi lewat kolom teks supaya bisa divalidasi
  // (wajib diisi, harus angka, rentang 0-100) - lihat validators.dart.
  late final _mtkCtrl =
      TextEditingController(text: '${_input.nilaiMatematika}');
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

  Widget _fieldNilai(String label, TextEditingController ctrl) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: ctrl,
        keyboardType: TextInputType.number,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(3),
        ],
        decoration: InputDecoration(
          labelText: label,
          hintText: '0-100',
          border: const OutlineInputBorder(),
        ),
        validator: Validators.nilaiRapor,
      ),
    );
  }

  Widget _sliderMinat(String label, int nilai, ValueChanged<int> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$label : $nilai dari 5'),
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

  Future<void> _proses() async {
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
    _input.nama = _namaCtrl.text.trim();
    _input.nilaiMatematika = int.parse(_mtkCtrl.text);
    _input.nilaiIpa = int.parse(_ipaCtrl.text);
    _input.nilaiIps = int.parse(_ipsCtrl.text);
    _input.nilaiBahasaIndonesia = int.parse(_bIndoCtrl.text);
    _input.nilaiBahasaInggris = int.parse(_bIngCtrl.text);
    _input.nilaiInformatika = int.parse(_infoCtrl.text);
    _input.nilaiSeni = int.parse(_seniCtrl.text);
    final hasil = jalankanForwardChaining(_input);
    // Simpan persisten per akun (bukan lagi cuma di memori).
    await RiwayatService.simpan(hasil);
    // Simpan ke database lewat API kalau server Laragon sedang jalan.
    // Kalau gagal (offline), abaikan saja - hasil tetap tampil.
    var tersimpanOnline = true;
    try {
      await ApiService.simpanHasil(hasil,
          penggunaId: AuthService.penggunaAktif?.id);
    } catch (_) {
      tersimpanOnline = false;
    }
    if (!mounted) return;
    // Popup dulu: konsultasi berhasil diproses. Ke Hasil setelah tekan OK.
    await popupSukses(
      context,
      judul: 'Konsultasi Berhasil',
      pesan: 'Rekomendasi utama: '
              '${hasil.rekomendasiUtama?.nama ?? 'belum ada rekomendasi pasti'}.\n' +
          (tersimpanOnline
              ? 'Hasil kamu juga tersimpan ke database Supabase.'
              : 'Hasil tersimpan di riwayat lokal HP ini '
                  '(offline / belum konek ke Supabase).'),
    );
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => HasilScreen(hasil: hasil)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Konsultasi')),
      body: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _namaCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Nama Siswa',
                border: OutlineInputBorder(),
              ),
              validator: Validators.nama,
            ),
            const SizedBox(height: 20),
            Text('Nilai Rapor (0-100)',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            _fieldNilai('Matematika', _mtkCtrl),
            _fieldNilai('IPA', _ipaCtrl),
            _fieldNilai('IPS', _ipsCtrl),
            _fieldNilai('Bahasa Indonesia', _bIndoCtrl),
            _fieldNilai('Bahasa Inggris', _bIngCtrl),
            _fieldNilai('Informatika', _infoCtrl),
            _fieldNilai('Seni / Prakarya', _seniCtrl),
            const SizedBox(height: 12),
            Text('Minat (1 = rendah, 5 = tinggi)',
                style: Theme.of(context).textTheme.titleMedium),
            _sliderMinat('Minat belajar teori', _input.minatTeori,
                (v) => _input.minatTeori = v),
            _sliderMinat('Minat praktik langsung', _input.minatPraktik,
                (v) => _input.minatPraktik = v),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _input.mapelFavorit,
              decoration: const InputDecoration(
                  labelText: 'Mata pelajaran favorit',
                  border: OutlineInputBorder()),
              items: const [
                'Matematika',
                'IPA',
                'IPS / Ekonomi',
                'Bahasa Indonesia',
                'Bahasa Inggris',
                'Informatika',
                'Seni / Prakarya',
              ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (v) => setState(() => _input.mapelFavorit = v!),
              validator: Validators.wajibPilih,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _input.hobi,
              decoration: const InputDecoration(
                  labelText: 'Hobi / kegiatan yang paling disukai',
                  border: OutlineInputBorder()),
              items: const [
                'Teknis / ngoprek',
                'Diskusi / membaca',
                'Menggambar / desain',
                'Menghitung / jualan',
                'Olahraga / kegiatan fisik',
              ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (v) => setState(() => _input.hobi = v!),
              validator: Validators.wajibPilih,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _input.orientasi,
              decoration: const InputDecoration(
                  labelText: 'Rencana setelah lulus',
                  border: OutlineInputBorder()),
              items: const ['Kuliah dulu', 'Langsung kerja', 'Belum tahu']
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (v) => setState(() => _input.orientasi = v!),
              validator: Validators.wajibPilih,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              icon: const Icon(Icons.psychology),
              label: const Text('Proses dengan Forward Chaining'),
              onPressed: _proses,
            ),
          ],
        ),
      ),
    );
  }
}
