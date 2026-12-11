import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/storage_service.dart';

class FotoProfilUploader extends StatefulWidget {
  const FotoProfilUploader({super.key, required this.user});
  final User user;

  @override
  State<FotoProfilUploader> createState() => _FotoProfilUploaderState();
}

class _FotoProfilUploaderState extends State<FotoProfilUploader> {
  final _storage = StorageService();
  File? _preview;
  double? _progress;

  Future<void> _pilih() async {
    final sumber = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Kamera'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Galeri'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (sumber == null) return;
    final x = await ImagePicker().pickImage(
      source: sumber,
      imageQuality: 80,
      maxWidth: 800,
      maxHeight: 800,
    );
    if (x != null) setState(() => _preview = File(x.path));
  }

  Future<void> _upload() async {
    final file = _preview;
    if (file == null) return;
    setState(() => _progress = 0);
    final messenger = ScaffoldMessenger.of(context);
    final uid = widget.user.uid;
    try {
      final url = await _storage.uploadFotoProfil(
        uid: uid,
        file: file,
        onProgress: (p) {
          if (mounted) setState(() => _progress = p);
        },
      );
      await widget.user.updatePhotoURL(url);
      await FirebaseFirestore.instance.collection('users').doc(uid).set(
        {'fotoUrl': url},
        SetOptions(merge: true),
      );
      if (mounted) setState(() => _preview = null);
      messenger.showSnackBar(const SnackBar(
        content: Text('Foto profil diperbarui'),
        backgroundColor: Colors.green,
      ));
    } on FirebaseException catch (e) {
      messenger.showSnackBar(SnackBar(
        content: Text('Upload gagal: ${e.message ?? e.code}'),
        backgroundColor: Colors.red,
      ));
    } finally {
      if (mounted) setState(() => _progress = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final url = widget.user.photoURL;
    final ImageProvider? gambar = _preview != null
        ? FileImage(_preview!)
        : (url != null ? NetworkImage(url) : null);
    final progress = _progress;

    return Column(
      children: [
        Stack(
          children: [
            CircleAvatar(
              radius: 56,
              backgroundImage: gambar,
              child: gambar == null
                  ? const Icon(Icons.person, size: 56)
                  : null,
            ),
            Positioned(
              right: 0,
              bottom: 0,
              child: IconButton.filled(
                icon: const Icon(Icons.camera_alt, size: 18),
                onPressed: progress == null ? _pilih : null,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (progress != null) ...[
          LinearProgressIndicator(value: progress),
          Text('Mengunggah ${(progress * 100).toStringAsFixed(0)}%'),
        ] else if (_preview != null)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextButton(
                onPressed: () => setState(() => _preview = null),
                child: const Text('Batal'),
              ),
              FilledButton.icon(
                onPressed: _upload,
                icon: const Icon(Icons.upload),
                label: const Text('Simpan Foto Baru'),
              ),
            ],
          ),
      ],
    );
  }
}