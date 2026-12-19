import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/bimbingan_model.dart';
import '../models/ketersediaan_model.dart';
import '../models/pesan_bimbingan_model.dart';
import '../models/progres_skripsi_model.dart';
import '../models/user_model.dart';
import '../utils/app_utils.dart';

/// Semua akses Cloud Firestore. Koleksi:
///  - users          : profil mahasiswa & dosen
///  - bimbingan      : pengajuan bimbingan
///  - ketersediaan   : hari & jam dosen bisa dibimbing
///  - slot_terisi    : "kunci" jam agar tidak bentrok (id = dosen_tanggal_jam)
class FirestoreService {
  FirestoreService._();
  static final FirestoreService instance = FirestoreService._();

  final _db = FirebaseFirestore.instance;
  CollectionReference<Map<String, dynamic>> get _bimbingan =>
      _db.collection('bimbingan');
  CollectionReference<Map<String, dynamic>> get _slot =>
      _db.collection('slot_terisi');
  CollectionReference<Map<String, dynamic>> get _ketersediaan =>
      _db.collection('ketersediaan');
  CollectionReference<Map<String, dynamic>> get _progres =>
      _db.collection('progres_skripsi');

  Map<String, dynamic> _riw(String label) => {
    'label': label,
    'waktu': Timestamp.now(),
  };

  String slotId(String dosenId, DateTime tgl, String jam) =>
      '${dosenId}_${tanggalKey(tgl)}_${jam.replaceAll(':', '')}';

  // ---------------------------------------------------------------- READ
  List<Bimbingan> _mapList(QuerySnapshot<Map<String, dynamic>> s) =>
      s.docs.map((d) => Bimbingan.fromDoc(d)).toList();

  /// Daftar bimbingan milik pengguna (mahasiswa atau dosen), real-time.
  /// includeMetadataChanges -> badge "Menunggu koneksi" saat data belum terkirim.
  Stream<List<Bimbingan>> bimbinganUntuk(UserModel u) {
    final field = u.isDosen ? 'dosenId' : 'mahasiswaId';
    return _bimbingan
        .where(field, isEqualTo: u.uid)
        .snapshots(includeMetadataChanges: true)
        .map(_mapList);
  }

  Stream<Bimbingan?> detail(String id) => _bimbingan
      .doc(id)
      .snapshots(includeMetadataChanges: true)
      .map((d) => d.exists ? Bimbingan.fromDoc(d) : null);

  Stream<List<UserModel>> daftarDosen() => _db
      .collection('users')
      .where('peran', isEqualTo: 'dosen')
      .snapshots()
      .map((s) => s.docs.map((d) => UserModel.fromDoc(d)).toList());

  Stream<List<Ketersediaan>> ketersediaan(String dosenId) => _ketersediaan
      .where('dosenId', isEqualTo: dosenId)
      .snapshots()
      .map((s) => s.docs.map((d) => Ketersediaan.fromDoc(d)).toList());

  /// Jam yang sudah terisi pada tanggal tertentu.
  Stream<Set<String>> slotTerisi(String dosenId, DateTime tgl) => _slot
      .where('dosenId', isEqualTo: dosenId)
      .where('tanggalKey', isEqualTo: tanggalKey(tgl))
      .snapshots()
      .map((s) => s.docs.map((d) => d['jamMulai'] as String).toSet());

  Stream<List<PesanBimbingan>> pesanUntuk(String bimbinganId) => _bimbingan
      .doc(bimbinganId)
      .collection('pesan')
      .orderBy('waktuDibuat', descending: true)
      .snapshots(includeMetadataChanges: true)
      .map((s) => s.docs.map(PesanBimbingan.fromDoc).toList());

  String idPesanBaru(String bimbinganId) =>
      _bimbingan.doc(bimbinganId).collection('pesan').doc().id;

  Stream<ProgresSkripsi?> progresSkripsi(String uid) => _progres
      .doc(uid)
      .snapshots()
      .map((doc) => doc.exists ? ProgresSkripsi.fromDoc(doc) : null);

  // -------------------------------------------------------------- CREATE
  Future<void> kirimPesan({
    required String bimbinganId,
    required String senderId,
    required String senderNama,
    required String text,
    String? messageId,
    String storagePath = '',
    String fileName = '',
    int fileSize = 0,
  }) async {
    final isi = text.trim();
    if (isi.isEmpty && storagePath.isEmpty) {
      throw ArgumentError('Pesan atau lampiran harus diisi.');
    }
    final collection = _bimbingan.doc(bimbinganId).collection('pesan');
    final ref = messageId == null
        ? collection.doc()
        : collection.doc(messageId);
    await ref.set({
      'senderId': senderId,
      'senderNama': senderNama,
      'text': isi,
      'storagePath': storagePath,
      'fileName': fileName,
      'fileSize': fileSize,
      'waktuDibuat': FieldValue.serverTimestamp(),
    });
  }

  Future<void> simpanStatusBab(String uid, int bab, StatusBab status) {
    if (bab < 1 || bab > 3) {
      throw ArgumentError.value(bab, 'bab', 'Nomor bab harus antara 1 dan 3.');
    }
    return _progres.doc(uid).set({
      'uid': uid,
      'bab$bab': status.name,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> simpanTargetSelesai(String uid, DateTime? tanggal) =>
      _progres.doc(uid).set({
        'uid': uid,
        'targetSelesai': tanggal == null
            ? FieldValue.delete()
            : Timestamp.fromDate(hanyaTanggal(tanggal)),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

  /// Membuat pengajuan + mengunci slot dalam satu batch. Jika slot sudah ada,
  /// aturan keamanan menolak batch (jadwal bentrok).
  Future<void> ajukan(Bimbingan b) {
    final ref = _bimbingan.doc();
    final batch = _db.batch();
    batch.set(_slot.doc(slotId(b.dosenId, b.tanggal, b.jamMulai)), {
      'dosenId': b.dosenId,
      'mahasiswaId': b.mahasiswaId,
      'tanggalKey': tanggalKey(b.tanggal),
      'jamMulai': b.jamMulai,
      'bimbinganId': ref.id,
    });
    batch.set(ref, b.toCreateMap());
    return batch.commit();
  }

  // -------------------------------------------------------------- UPDATE
  Future<void> setujui(Bimbingan b) => _bimbingan.doc(b.id).update({
    'status': StatusBimbingan.disetujui.name,
    'riwayat': FieldValue.arrayUnion([_riw('Disetujui oleh ${b.dosenNama}')]),
  });

  Future<void> tolak(Bimbingan b, String alasan) async {
    final bimbinganRef = _bimbingan.doc(b.id);
    final slotRef = _slot.doc(slotId(b.dosenId, b.tanggal, b.jamMulai));
    await _db.runTransaction((tx) async {
      final bimbinganDoc = await tx.get(bimbinganRef);
      final slotDoc = await tx.get(slotRef);
      if (!bimbinganDoc.exists) {
        throw StateError('Pengajuan tidak ditemukan. Muat ulang daftar.');
      }
      tx.update(bimbinganRef, {
        'status': StatusBimbingan.ditolak.name,
        'alasan': alasan,
        'riwayat': FieldValue.arrayUnion([_riw('Ditolak oleh ${b.dosenNama}')]),
      });
      // Pengajuan lama mungkin belum memiliki dokumen kunci slot.
      if (slotDoc.exists) tx.delete(slotRef);
    });
  }

  Future<void> usulkanWaktuLain(
    Bimbingan b,
    DateTime tgl,
    String jam,
    String pesan,
  ) async {
    final pengajuanRef = _bimbingan.doc(b.id);
    final slotLama = _slot.doc(slotId(b.dosenId, b.tanggal, b.jamMulai));
    final slotBaru = _slot.doc(slotId(b.dosenId, tgl, jam));

    await _db.runTransaction((tx) async {
      final pengajuan = await tx.get(pengajuanRef);
      final slot = await tx.get(slotBaru);
      final slotLamaDoc = slotBaru.path == slotLama.path
          ? null
          : await tx.get(slotLama);
      if (!pengajuan.exists ||
          pengajuan.data()?['status'] != StatusBimbingan.diajukan.name) {
        throw StateError('Pengajuan sudah berubah. Muat ulang daftar.');
      }
      // Slot lama boleh dipakai kembali saat tanggal/jam tidak berubah.
      if (slot.exists && slotBaru.path != slotLama.path) {
        throw StateError('Jadwal tersebut baru saja terisi. Pilih waktu lain.');
      }

      if (slotLamaDoc?.exists == true) tx.delete(slotLama);
      tx.set(slotBaru, {
        'dosenId': b.dosenId,
        'mahasiswaId': b.mahasiswaId,
        'tanggalKey': tanggalKey(tgl),
        'jamMulai': jam,
        'bimbinganId': b.id,
      });
      tx.update(pengajuanRef, {
        'tanggal': Timestamp.fromDate(hanyaTanggal(tgl)),
        'jamMulai': jam,
        'jamSelesai': jamSelesaiSlot(jam),
        'status': StatusBimbingan.diusulkanUlang.name,
        'pesanDosen': pesan,
        'riwayat': FieldValue.arrayUnion([
          _riw('Usulan waktu baru dari ${b.dosenNama}'),
        ]),
      });
    });
  }

  Future<void> terimaUsulan(Bimbingan b) => _bimbingan.doc(b.id).update({
    'status': StatusBimbingan.disetujui.name,
    'riwayat': FieldValue.arrayUnion([_riw('Usulan waktu diterima')]),
  });

  Future<void> tolakUsulan(Bimbingan b) async {
    final bimbinganRef = _bimbingan.doc(b.id);
    final slotRef = _slot.doc(slotId(b.dosenId, b.tanggal, b.jamMulai));
    await _db.runTransaction((tx) async {
      final bimbinganDoc = await tx.get(bimbinganRef);
      final slotDoc = await tx.get(slotRef);
      if (!bimbinganDoc.exists) {
        throw StateError('Pengajuan tidak ditemukan. Muat ulang daftar.');
      }
      tx.update(bimbinganRef, {
        'status': StatusBimbingan.dibatalkan.name,
        'riwayat': FieldValue.arrayUnion([_riw('Usulan waktu ditolak')]),
      });
      if (slotDoc.exists) tx.delete(slotRef);
    });
  }

  Future<void> tandaiSelesai(Bimbingan b) => _bimbingan.doc(b.id).update({
    'status': StatusBimbingan.selesai.name,
    'riwayat': FieldValue.arrayUnion([_riw('Bimbingan selesai')]),
  });

  Future<void> simpanKetersediaan(List<Ketersediaan> list) {
    final batch = _db.batch();
    for (final k in list) {
      batch.set(_ketersediaan.doc(k.id), k.toMap());
    }
    return batch.commit();
  }

  // -------------------------------------------------------------- DELETE
  /// Mahasiswa membatalkan pengajuan yang masih berstatus "diajukan".
  Future<void> batalkan(Bimbingan b) async {
    final bimbinganRef = _bimbingan.doc(b.id);
    final slotRef = _slot.doc(slotId(b.dosenId, b.tanggal, b.jamMulai));
    await _db.runTransaction((tx) async {
      final bimbinganDoc = await tx.get(bimbinganRef);
      final slotDoc = await tx.get(slotRef);
      if (!bimbinganDoc.exists ||
          bimbinganDoc.data()?['status'] != StatusBimbingan.diajukan.name) {
        throw StateError(
          'Pengajuan tidak lagi menunggu persetujuan. Muat ulang daftar.',
        );
      }
      tx.delete(bimbinganRef);
      if (slotDoc.exists) tx.delete(slotRef);
    });
  }
}
