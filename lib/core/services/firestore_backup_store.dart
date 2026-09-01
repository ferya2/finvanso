import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'backup_service.dart';

/// Firestore-backed cloud store for the backup blob: one document per user at
/// `backups/{uid}`, holding a single gzipped blob. Access is locked to the
/// owning UID by security rules (see firestore.rules). Stays comfortably within
/// the Spark free tier — one small write per manual backup, one read per
/// restore.
class FirestoreBackupStore implements CloudBackupStore {
  FirestoreBackupStore({FirebaseFirestore? firestore})
      : _col = (firestore ?? FirebaseFirestore.instance).collection('backups');

  final CollectionReference<Map<String, dynamic>> _col;

  /// Firestore hard-limits a document to 1 MiB; keep margin for metadata.
  static const int maxBytes = 900 * 1024;

  @override
  Future<void> upload(String uid, Uint8List blob, {BackupMeta? meta}) async {
    if (blob.length > maxBytes) {
      throw StateError(
          'Data terlalu besar untuk cloud backup (${(blob.length / 1024).round()} KB, '
          'maks ${(maxBytes / 1024).round()} KB). Gunakan "Export ke File".');
    }
    await _col.doc(uid).set({
      'blob': Blob(blob),
      'size': blob.length,
      'itemCount': meta?.itemCount ?? 0,
      'device': meta?.device,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<Uint8List?> download(String uid) async {
    final doc = await _col.doc(uid).get();
    if (!doc.exists) return null;
    final blob = doc.data()?['blob'];
    if (blob is Blob) return blob.bytes;
    return null;
  }

  @override
  Future<BackupMeta?> metadata(String uid) async {
    final doc = await _col.doc(uid).get();
    if (!doc.exists) return null;
    final data = doc.data()!;
    final ts = data['createdAt'];
    return BackupMeta(
      createdAt: ts is Timestamp ? ts.toDate() : null,
      itemCount: (data['itemCount'] as num?)?.toInt() ?? 0,
      device: data['device'] as String?,
    );
  }
}
