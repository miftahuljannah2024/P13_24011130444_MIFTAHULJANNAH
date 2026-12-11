import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/karyawan.dart';
import '../../services/karyawan_service.dart';

class FormKaryawanPage extends StatefulWidget {
  const FormKaryawanPage({super.key, this.karyawanEdit});
  final Karyawan? karyawanEdit;

  @override
  State<FormKaryawanPage> createState() => _FormKaryawanPageState();
}

class _FormKaryawanPageState extends State<FormKaryawanPage> {
  final _formKey = GlobalKey<FormState>();
  final _service = KaryawanService();

  late final TextEditingController _nikC;
  late final TextEditingController _namaC;
  late final TextEditingController _jabatanC;
  late final TextEditingController _gajiC;
  late final TextEditingController _skillC;
  late String _divisi;
  late List<String> _skills;
  bool _loading = false;

  bool get _isEdit => widget.karyawanEdit != null;

  @override
  void initState() {
    super.initState();
    final k = widget.karyawanEdit;
    _nikC = TextEditingController(text: k?.nik ?? '');
    _namaC = TextEditingController(text: k?.nama ?? '');
    _jabatanC = TextEditingController(text: k?.jabatan ?? '');
    _gajiC = TextEditingController(
      text: k != null ? k.gajiPokok.toString() : '',
    );
    _skillC = TextEditingController();
    _divisi = k?.divisi ?? Karyawan.daftarDivisi.first;
    _skills = List<String>.from(k?.skills ?? const []);
  }

  @override
  void dispose() {
    for (final c in [_nikC, _namaC, _jabatanC, _gajiC, _skillC]) {
      c.dispose();
    }
    super.dispose();
  }

  void _tambahSkill() {
    final teks = _skillC.text.trim();
    if (teks.isEmpty) return;
    if (!_skills.contains(teks)) {
      setState(() => _skills.add(teks));
    }
    _skillC.clear();
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    final data = Karyawan(
      nik: _nikC.text.trim(),
      nama: _namaC.text.trim(),
      divisi: _divisi,
      jabatan: _jabatanC.text.trim(),
      gajiPokok: int.parse(_gajiC.text.trim()),
      aktif: true,
      skills: _skills,
    );

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      if (_isEdit) {
        await _service.ubahKaryawan(widget.karyawanEdit!, data);
      } else {
        await _service.tambahKaryawan(data);
      }
      navigator.pop(true);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            _isEdit ? 'Data karyawan diperbarui' : 'Karyawan berhasil ditambah',
          ),
        ),
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text('Gagal: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Karyawan' : 'Tambah Karyawan'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              controller: _nikC,
              enabled: !_isEdit,
              decoration: const InputDecoration(
                labelText: 'NIK (ID Dokumen)',
                hintText: 'Contoh: EMP-001',
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'NIK wajib diisi' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _namaC,
              decoration: const InputDecoration(
                labelText: 'Nama Lengkap',
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Nama wajib diisi' : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _divisi,
              decoration: const InputDecoration(
                labelText: 'Divisi',
                border: OutlineInputBorder(),
              ),
              items: Karyawan.daftarDivisi
                  .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _divisi = v);
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _jabatanC,
              decoration: const InputDecoration(
                labelText: 'Jabatan',
                hintText: 'Contoh: Mobile Developer',
                border: OutlineInputBorder(),
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Jabatan wajib diisi'
                  : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _gajiC,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'Gaji Pokok (Rp)',
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                final angka = int.tryParse(v ?? '');
                if (angka == null || angka <= 0) {
                  return 'Gaji harus lebih dari 0';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _skillC,
                    decoration: const InputDecoration(
                      labelText: 'Tambah Keahlian (Skill)',
                      hintText: 'Misal: Flutter, SQL',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _tambahSkill(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: _tambahSkill,
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: _skills
                  .map(
                    (s) => Chip(
                      label: Text(s),
                      onDeleted: () => setState(() => _skills.remove(s)),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _loading ? null : _simpan,
              child: Text(_loading ? 'Menyimpan...' : 'Simpan Data'),
            ),
          ],
        ),
      ),
    );
  }
}