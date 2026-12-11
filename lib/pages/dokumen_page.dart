import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/storage_service.dart';
import '../utils/format.dart';

class DokumenPage extends StatefulWidget {
  const DokumenPage({super.key});

  @override
  State<DokumenPage> createState() => _DokumenPageState();
}

class _DokumenPageState extends State<DokumenPage> {
  final _storage = StorageService();
  final _uid = FirebaseAuth.instance.currentUser!.uid;
  late Future<List<FullMetadata>> _future = _storage.listDokumen(_uid);
  double? _progress;

  void _muatUlang() => setState(() {
        _future = _storage.listDokumen(_uid);
      });

  void _pesan(String teks, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(teks),
      backgroundColor: error ? Colors.red : null,
    ));
  }

  Future<void> _unggah() async {
    final x = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (x == null) return;
    setState(() => _progress = 0);
    try {
      await _storage.uploadDokumen(
        uid: _uid,
        file: File(x.path),
        nama: x.name,
        onProgress: (p) {
          if (mounted) setState(() => _progress = p);
        },
      );
      _muatUlang();
    } on FirebaseException catch (e) {
      if (mounted) _pesan('Gagal: ${e.message ?? e.code}', error: true);
    } finally {
      if (mounted) setState(() => _progress = null);
    }
  }

  Future<void> _hapus(FullMetadata m) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus dokumen?'),
        content: Text('${m.name} akan dihapus permanen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (yakin != true) return;
    try {
      await _storage.hapus(m.fullPath);
      _muatUlang();
      if (mounted) _pesan('Dokumen dihapus');
    } on FirebaseException catch (e) {
      if (mounted) _pesan('Gagal: ${e.message ?? e.code}', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = _progress;
    return Scaffold(
      appBar: AppBar(title: const Text('Dokumen Saya')),
      floatingActionButton: FloatingActionButton(
        onPressed: progress == null ? _unggah : null,
        child: const Icon(Icons.upload_file),
      ),
      body: Column(
        children: [
          if (progress != null) LinearProgressIndicator(value: progress),
          Expanded(
            child: FutureBuilder<List<FullMetadata>>(
              future: _future,
              builder: (context, snap) {
                if (snap.hasError) {
                  return Center(child: Text('Error: ${snap.error}'));
                }
                if (!snap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final files = snap.data!;
                if (files.isEmpty) {
                  return const Center(child: Text('Belum ada dokumen'));
                }
                return ListView(
                  children: [
                    for (final m in files)
                      ListTile(
                        leading: const Icon(Icons.description_outlined),
                        title: Text(m.name),
                        subtitle: Text([
                          '${((m.size ?? 0) / 1024).toStringAsFixed(1)} KB',
                          if (m.timeCreated != null)
                            formatTanggal(m.timeCreated!),
                        ].join(' • ')),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => _hapus(m),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}