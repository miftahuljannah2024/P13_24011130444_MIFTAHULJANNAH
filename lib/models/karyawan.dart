import 'package:cloud_firestore/cloud_firestore.dart';

class Karyawan {
  const Karyawan({
    required this.nik,
    required this.nama,
    required this.divisi,
    required this.jabatan,
    required this.gajiPokok,
    required this.aktif,
    required this.skills,
    this.dibuatPada,
  });

  final String nik;
  final String nama;
  final String divisi;
  final String jabatan;
  final int gajiPokok;
  final bool aktif;
  final List<String> skills;
  final DateTime? dibuatPada;

  static const daftarDivisi = [
    'Engineering',
    'Finance',
    'HR',
    'Marketing',
    'Sales',
  ];

  factory Karyawan.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    final ts = d['dibuatPada'];
    return Karyawan(
      nik: doc.id,
      nama: (d['nama'] as String?) ?? '',
      divisi: (d['divisi'] as String?) ?? 'Engineering',
      jabatan: (d['jabatan'] as String?) ?? '',
      gajiPokok: (d['gajiPokok'] as num?)?.toInt() ?? 0,
      aktif: (d['aktif'] as bool?) ?? true,
      skills: List<String>.from(d['skills'] ?? const []),
      dibuatPada: ts is Timestamp ? ts.toDate() : null,
    );
  }

  Map<String, dynamic> toMap({bool baru = false}) => {
        'nama': nama.trim(),
        'divisi': divisi,
        'jabatan': jabatan.trim(),
        'gajiPokok': gajiPokok,
        'aktif': aktif,
        'skills': skills,
        if (baru) 'dibuatPada': FieldValue.serverTimestamp(),
        'diubahPada': FieldValue.serverTimestamp(),
      };
}