import 'package:flutter/material.dart';
import '../../models/karyawan.dart';
import '../../services/karyawan_service.dart';

class ArsipPage extends StatelessWidget {
  const ArsipPage({super.key});

  @override
  Widget build(BuildContext context) {
    final service = KaryawanService();

    return Scaffold(
      appBar: AppBar(title: const Text('Arsip Karyawan')),
      body: StreamBuilder<List<Karyawan>>(
        stream: service.streamArsip(),
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(child: Text('Error: ${snap.error}'));
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final list = snap.data!;
          if (list.isEmpty) {
            return const Center(child: Text('Arsip kosong'));
          }
          return ListView.separated(
            itemCount: list.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final k = list[i];
              return ListTile(
                leading: const Icon(Icons.person_off_outlined),
                title: Text(k.nama),
                subtitle: Text('${k.nik} • ${k.divisi}'),
                trailing: TextButton(
                  onPressed: () async {
                    await service.pulihkanKaryawan(k);
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('${k.nama} dipulihkan')),
                    );
                  },
                  child: const Text('Pulihkan'),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
