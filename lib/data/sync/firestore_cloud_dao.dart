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
      final raw = _prepareData(op.payload);
      for (final r in raw) {
        final docRef = _firestore.doc(_buildPath(op, r));
        batch.set(docRef, r, SetOptions(merge: true));
      }
    }

    await batch.commit();
  }

  @override
  Future<List<Map<String, dynamic>>> query({
    required String workspaceUuid,
    required String collection,
    DateTime? whereUpdatedAtAfter,
  }) async {
    Query<Map<String, dynamic>> ref = _firestore
        .collection('workspaces')
        .doc(workspaceUuid)
        .collection(collection);

    if (whereUpdatedAtAfter != null) {
      ref = ref.where(
        'updated_at',
        isGreaterThan: Timestamp.fromDate(whereUpdatedAtAfter),
      );
    }

    final snapshot = await ref.get();
    return snapshot.docs.map((doc) => doc.data()).toList();
  }

  @override
  Future<Map<String, dynamic>?> getUser(String userFirebaseUid) async {
    final doc = await _firestore.collection('users').doc(userFirebaseUid).get();
    return doc.exists ? doc.data() : null;
  }

  @override
  Future<Map<String, dynamic>?> getWorkspace(String workspaceUuid) async {
    final doc = await _firestore.collection('workspaces').doc(workspaceUuid).get();
    return doc.exists ? doc.data() : null;
  }

  @override
  Future<List<Map<String, dynamic>>> getWorkspacesByOwnerUuid(String userUuid) async {
    final snapshot = await _firestore.collection('workspaces').where(
      'owner_uuid',
      isEqualTo: userUuid,
    ).get();
    return snapshot.docs.map((doc) => doc.data()).toList();
  }

  @override
  Stream<List<Map<String, dynamic>>> watch({
    required String workspaceUuid,
    required String collection,
  }) {
    return _firestore
        .collection('workspaces')
        .doc(workspaceUuid)
        .collection(collection)
        .snapshots()
        .map((snap) => snap.docs.map((d) => d.data()).toList());
  }

  @override
  Stream<Map<String, dynamic>?> watchUser(String userFirebaseUid) {
    return _firestore
        .collection('users')
        .doc(userFirebaseUid)
        .snapshots()
        .map((doc) => doc.exists ? doc.data() : null);
  }

  @override
  Stream<Map<String, dynamic>?> watchWorkspace(String workspaceUuid) {
    return _firestore
        .collection('workspaces')
        .doc(workspaceUuid)
        .snapshots()
        .map((doc) => doc.exists ? doc.data() : null);
  }

  @override
  Future<void> setSession(
    String userFirebaseUid,
    String sessionUuid,
    Map<String, dynamic> data,
  ) async {
    await _firestore
        .collection('users')
        .doc(userFirebaseUid)
        .collection('sessions')
        .doc(sessionUuid)
        .set(data, SetOptions(merge: true));
  }

  @override
  Stream<Map<String, dynamic>?> watchSession(
    String userFirebaseUid,
    String sessionUuid,
  ) {
    return _firestore
        .collection('users')
        .doc(userFirebaseUid)
        .collection('sessions')
        .doc(sessionUuid)
        .snapshots()
        .map((doc) => doc.exists ? doc.data() : null);
  }

  @override
  Future<void> revokeSession(String userFirebaseUid, String sessionUuid) async {
    await _firestore
      .collection('users')
      .doc(userFirebaseUid)
      .collection('sessions')
      .doc(sessionUuid)
      .update({'revoked_at': FieldValue.serverTimestamp()});
  }

  @override
  Future<bool> hasCloudData(String userFirebaseUid) async {
    final doc = await _firestore
        .collection('users')
        .doc(userFirebaseUid)
        .get();
    return doc.exists && doc.data()?['uuid'] != null;
  }

  String _buildPath(PendingOperation op, Map<String, dynamic> row) {
    final userUid = op.userFirebaseUid;
    final wsUuid = op.workspaceUuid;
    final entityType = op.entityType;

    if (entityType == 'users') return _createPath(userUid);
    if (entityType == 'workspaces') return _createPath(userUid, wsUuid);
    return _createPath(userUid, wsUuid, entityType, op.entityUuid ?? row['uuid']);
  }

  String _createPath(
    String userUid, [
    String? wsUuid,
    String? entityType,
    String? entityUuid,
  ]) {
    String path = wsUuid == null
        ? 'users/$userUid'
        : 'workspaces/$wsUuid';
    if (entityType != null && entityUuid != null) path += '/$entityType/$entityUuid';
    return path;
  }

  List<Map<String, dynamic>> _prepareData(String? payload) {
    if (payload == null) return const [];

    final decoded = jsonDecode(payload);

    if (decoded is List) {
      return decoded.cast<Map<String, dynamic>>().map(_convertDates).toList();
    }

    return [_convertDates(decoded as Map<String, dynamic>)];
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
