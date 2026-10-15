import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fintuck/data/local/database.dart';
import 'package:fintuck/data/sync/cloud_dao.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class FirestoreCloudDao implements CloudDao {
  FirestoreCloudDao(this._firestore);

  final FirebaseFirestore _firestore;

  @override
  Future<void> writeBatch(List<PendingOperation> operations) async {
    if (operations.isEmpty) return;

    final batch = _firestore.batch();

    for (final op in operations) {
      final docRef = _firestore.doc(_buildPath(op));
      final data = _prepareData(op);

      batch.set(docRef, data, SetOptions(merge: true));

      final opRef = _firestore.doc(
        'users/${op.userFirebaseUid}/_operations/${op.uuid}',
      );
      batch.set(opRef, {'processedAt': Timestamp.now()});
    }

    await batch.commit();
  }

  String _buildPath(PendingOperation op) {
    final base = 'users/${op.userFirebaseUid}/workspaces/${op.workspaceUuid}';

    if (op.entityType == 'workspaces') return base;
    if (op.entityUuid.isEmpty) return '$base/${op.entityType}';

    return '$base/${op.entityType}/${op.entityUuid}';
  }

  Map<String, dynamic> _prepareData(PendingOperation op) {
    final payload = op.payload;
    if (payload == null) {
      throw ArgumentError('Payload required for ${op.uuid}');
    }
    final raw = jsonDecode(payload) as Map<String, dynamic>;
    return _convertDates(raw);
  }

  Map<String, dynamic> _convertDates(Map<String, dynamic> data) {
    final result = <String, dynamic>{};

    for (final entry in data.entries) {
      final key = entry.key;
      final value = entry.value;

      result[key] = (key.endsWith('At') || key == 'date') && value != null
          ? Timestamp.fromDate(DateTime.parse(value as String))
          : value;
    }

    return result;
  }
}

final firebaseFirestoreProvider = Provider<FirebaseFirestore>((ref) {
  return FirebaseFirestore.instance;
});

final cloudDaoProvider = Provider<CloudDao>((ref) {
  return FirestoreCloudDao(ref.read(firebaseFirestoreProvider));
});
