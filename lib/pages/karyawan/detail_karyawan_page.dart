import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../models/karyawan.dart';
import '../../services/karyawan_service.dart';
import 'form_karyawan_page.dart';

class DetailKaryawanPage extends StatelessWidget {
  const DetailKaryawanPage({super.key, required this.karyawan});
  final Karyawan karyawan;

  Future<void> _konfirmasiNonaktif(BuildContext context) async {
    final setuju = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nonaktifkan Karyawan?'),
        content: Text(
          'Karyawan ${karyawan.nama} (${karyawan.nik}) akan ditandai '
          'tidak aktif (soft-delete).',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Nonaktifkan'),
          ),
        ],
      ),
    );
    if (setuju != true || !context.mounted) return;
    await KaryawanService().nonaktifkanKaryawan(karyawan);
    if (!context.mounted) return;
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Karyawan dinonaktifkan')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final service = KaryawanService();

    return Scaffold(
      appBar: AppBar(
        title: Text(karyawan.nama),
        actions: [
          IconButton(
            tooltip: 'Edit',
            icon: const Icon(Icons.edit),
            onPressed: () async {
              final edited = await Navigator.push<bool>(
                context,
                MaterialPageRoute(
                  builder: (_) => FormKaryawanPage(karyawanEdit: karyawan),
                ),
              );
              if (edited == true && context.mounted) {
                Navigator.pop(context);
              }
            },
          ),
          IconButton(
            tooltip: 'Nonaktifkan',
            icon: const Icon(Icons.person_off),
            onPressed: () => _konfirmasiNonaktif(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    karyawan.nik,
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    karyawan.nama,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const Divider(height: 24),
                  _baris('Divisi', karyawan.divisi),
                  _baris('Jabatan', karyawan.jabatan),
                  _baris('Gaji Pokok', 'Rp ${karyawan.gajiPokok}'),
                  const SizedBox(height: 12),
                  const Text(
                    'Keahlian:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  karyawan.skills.isEmpty
                      ? const Text('-')
                      : Wrap(
                          spacing: 8,
                          children: karyawan.skills
                              .map((s) => Chip(label: Text(s)))
                              .toList(),
                        ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Riwayat Aktivitas (Sub-koleksi Firestore)',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          StreamBuilder<QuerySnapshot>(
            stream: service.streamLog(karyawan.nik),
            builder: (context, snap) {
              if (!snap.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final docs = snap.data!.docs;
              if (docs.isEmpty) {
                return const Text('Belum ada riwayat aktivitas.');
              }
              return Column(
                children: docs.map((doc) {
                  final d = doc.data() as Map<String, dynamic>;
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.history),
                    title: Text('${d['keterangan'] ?? d['aksi'] ?? '-'}'),
                    subtitle: Text('Oleh: ${d['olehNama'] ?? '-'}'),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _baris(String label, String nilai) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(color: Colors.grey)),
            Text(nilai, style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
      );
}