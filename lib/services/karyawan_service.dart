import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/karyawan.dart';

class KaryawanService {
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  CollectionReference get _col => _db.collection('karyawan');

  Stream<List<Karyawan>> streamKaryawan({String? divisi}) {
    Query q = _col.where('aktif', isEqualTo: true);
    if (divisi != null && divisi != 'Semua') {
      q = q.where('divisi', isEqualTo: divisi);
    }
    return q.snapshots().map((snap) {
      final list = snap.docs
          .map((d) => Karyawan.fromDoc(d as dynamic))
          .toList();
      list.sort((a, b) => a.nama.compareTo(b.nama));
      return list;
    });
  }

  Stream<List<Karyawan>> streamArsip() {
    return _col.where('aktif', isEqualTo: false).snapshots().map((snap) {
      final list = snap.docs
          .map((d) => Karyawan.fromDoc(d as dynamic))
          .toList();
      list.sort((a, b) => a.nama.compareTo(b.nama));
      return list;
    });
  }

  Stream<QuerySnapshot> streamLog(String nik) {
    return _col
        .doc(nik)
        .collection('log_aktivitas')
        .orderBy('waktu', descending: true)
        .snapshots();
  }

  Future<void> tambahKaryawan(Karyawan k) async {
    final user = _auth.currentUser!;
    final docRef = _col.doc(k.nik.trim());
    final statRef = _db.collection('statistik').doc('ringkasan');
    final logRef = docRef.collection('log_aktivitas').doc();

    await _db.runTransaction((tx) async {
      final existing = await tx.get(docRef);
      if (existing.exists) {
        throw Exception('NIK ${k.nik} sudah terdaftar!');
      }

      tx.set(docRef, k.toMap(baru: true));
      tx.set(logRef, {
        'aksi': 'TAMBAH',
        'keterangan': 'Menambahkan karyawan ${k.nama} (${k.divisi})',
        'olehUid': user.uid,
        'olehNama': user.displayName ?? user.email ?? 'User',
        'waktu': FieldValue.serverTimestamp(),
      });
      tx.set(
        statRef,
        {
          'totalAktif': FieldValue.increment(1),
          'totalGaji': FieldValue.increment(k.gajiPokok),
          'diperbarui': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    });
  }

  Future<void> ubahKaryawan(Karyawan lama, Karyawan baru) async {
    final user = _auth.currentUser!;
    final docRef = _col.doc(baru.nik);
    final statRef = _db.collection('statistik').doc('ringkasan');
    final logRef = docRef.collection('log_aktivitas').doc();
    final selisihGaji = baru.gajiPokok - lama.gajiPokok;

    final batch = _db.batch();
    batch.update(docRef, baru.toMap());
    batch.set(logRef, {
      'aksi': 'UBAH',
      'keterangan':
          'Memperbarui data (${baru.divisi} - ${baru.jabatan}, Gaji: ${baru.gajiPokok})',
      'olehUid': user.uid,
      'olehNama': user.displayName ?? user.email ?? 'User',
      'waktu': FieldValue.serverTimestamp(),
    });
    if (selisihGaji != 0) {
      batch.set(
        statRef,
        {
          'totalGaji': FieldValue.increment(selisihGaji),
          'diperbarui': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    }
    await batch.commit();
  }

  Future<void> nonaktifkanKaryawan(Karyawan k) async {
    final user = _auth.currentUser!;
    final docRef = _col.doc(k.nik);
    final statRef = _db.collection('statistik').doc('ringkasan');
    final logRef = docRef.collection('log_aktivitas').doc();

    final batch = _db.batch();
    batch.update(docRef, {
      'aktif': false,
      'diubahPada': FieldValue.serverTimestamp(),
    });
    batch.set(logRef, {
      'aksi': 'NONAKTIFKAN',
      'keterangan': 'Menonaktifkan karyawan ${k.nama}',
      'olehUid': user.uid,
      'olehNama': user.displayName ?? user.email ?? 'User',
      'waktu': FieldValue.serverTimestamp(),
    });
    batch.set(
      statRef,
      {
        'totalAktif': FieldValue.increment(-1),
        'totalGaji': FieldValue.increment(-k.gajiPokok),
        'diperbarui': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
    await batch.commit();
  }

  Future<void> pulihkanKaryawan(Karyawan k) async {
    final user = _auth.currentUser!;
    final docRef = _col.doc(k.nik);
    final statRef = _db.collection('statistik').doc('ringkasan');
    final logRef = docRef.collection('log_aktivitas').doc();

    final batch = _db.batch();
    batch.update(docRef, {
      'aktif': true,
      'diubahPada': FieldValue.serverTimestamp(),
    });
    batch.set(logRef, {
      'aksi': 'PULIHKAN',
      'keterangan': 'Memulihkan karyawan ${k.nama} ke direktori aktif',
      'olehUid': user.uid,
      'olehNama': user.displayName ?? user.email ?? 'User',
      'waktu': FieldValue.serverTimestamp(),
    });
    batch.set(
      statRef,
      {
        'totalAktif': FieldValue.increment(1),
        'totalGaji': FieldValue.increment(k.gajiPokok),
        'diperbarui': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
    await batch.commit();
  }
}