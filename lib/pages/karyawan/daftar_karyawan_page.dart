import 'package:flutter/material.dart';
import '../../models/karyawan.dart';
import '../../services/karyawan_service.dart';
import 'arsip_page.dart';
import 'detail_karyawan_page.dart';
import 'form_karyawan_page.dart';

class DaftarKaryawanPage extends StatefulWidget {
  const DaftarKaryawanPage({super.key});

  @override
  State<DaftarKaryawanPage> createState() => _DaftarKaryawanPageState();
}

class _DaftarKaryawanPageState extends State<DaftarKaryawanPage> {
  final _service = KaryawanService();
  final _cariC = TextEditingController();
  String _divisiTerpilih = 'Semua';
  String _kataKunci = '';

  @override
  void dispose() {
    _cariC.dispose();
    super.dispose();
  }

  String _formatRupiah(int angka) {
    final s = angka.toString();
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return 'Rp $buf';
  }

  @override
  Widget build(BuildContext context) {
    final pilihanDivisi = ['Semua', ...Karyawan.daftarDivisi];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Karyawan'),
        actions: [
          IconButton(
            tooltip: 'Arsip Karyawan',
            icon: const Icon(Icons.inventory_2_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ArsipPage()),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const FormKaryawanPage()),
        ),
        icon: const Icon(Icons.person_add),
        label: const Text('Tambah'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _cariC,
              decoration: InputDecoration(
                hintText: 'Cari nama atau NIK...',
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(),
                suffixIcon: _kataKunci.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _cariC.clear();
                          setState(() => _kataKunci = '');
                        },
                      )
                    : null,
              ),
              onChanged: (v) => setState(() => _kataKunci = v.toLowerCase()),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: pilihanDivisi.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final div = pilihanDivisi[i];
                return FilterChip(
                  label: Text(div),
                  selected: _divisiTerpilih == div,
                  onSelected: (_) => setState(() => _divisiTerpilih = div),
                );
              },
            ),
          ),
          const Divider(height: 16),
          Expanded(
            child: StreamBuilder<List<Karyawan>>(
              stream: _service.streamKaryawan(divisi: _divisiTerpilih),
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snap.hasError) {
                  return Center(child: Text('Error: ${snap.error}'));
                }
                final semua = snap.data ?? [];
                final hasil = _kataKunci.isEmpty
                    ? semua
                    : semua
                        .where((k) =>
                            k.nama.toLowerCase().contains(_kataKunci) ||
                            k.nik.toLowerCase().contains(_kataKunci))
                        .toList();

                if (hasil.isEmpty) {
                  return const Center(
                    child: Text('Belum ada data karyawan yang sesuai.'),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.only(bottom: 80),
                  itemCount: hasil.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, i) {
                    final k = hasil[i];
                    return ListTile(
                      leading: CircleAvatar(
                        child: Text(
                          k.nama.isNotEmpty ? k.nama[0].toUpperCase() : '?',
                        ),
                      ),
                      title: Text(k.nama),
                      subtitle: Text('${k.nik} • ${k.divisi} (${k.jabatan})'),
                      trailing: Text(
                        _formatRupiah(k.gajiPokok),
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DetailKaryawanPage(karyawan: k),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}