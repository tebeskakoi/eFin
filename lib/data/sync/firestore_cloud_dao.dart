import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fintuck/data/local/daos/account_dao.dart';
import 'package:fintuck/data/local/daos/category_dao.dart';
import 'package:fintuck/data/local/daos/fund_dao.dart';
import 'package:fintuck/data/local/daos/transaction_dao.dart';
import 'package:fintuck/data/local/daos/transaction_fund_dao.dart';
import 'package:fintuck/data/local/daos/user_dao.dart';
import 'package:fintuck/data/local/daos/workspace_dao.dart';
import 'package:fintuck/data/local/database.dart';
import 'package:fintuck/data/local/database_providers.dart';
import 'package:fintuck/data/local/firestore/account_firestore.dart';
import 'package:fintuck/data/local/firestore/category_firestore.dart';
import 'package:fintuck/data/local/firestore/fund_firestore.dart';
import 'package:fintuck/data/local/firestore/transaction_firestore.dart';
import 'package:fintuck/data/local/firestore/transaction_fund_firestore.dart';
import 'package:fintuck/data/local/firestore/user_firestore.dart';
import 'package:fintuck/data/local/firestore/workspace_firestore.dart';
import 'package:fintuck/data/sync/cloud_dao.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class FirestoreCloudDao implements CloudDao {
  FirestoreCloudDao(
    this._firestore,
    this._userDao,
    this._workspaceDao,
    this._accountDao,
    this._fundDao,
    this._categoryDao,
    this._transactionDao,
    this._transactionFundDao,
  );

  final FirebaseFirestore _firestore;
  final UserDao _userDao;
  final WorkspaceDao _workspaceDao;
  final AccountDao _accountDao;
  final FundDao _fundDao;
  final CategoryDao _categoryDao;
  final TransactionDao _transactionDao;
  final TransactionFundDao _transactionFundDao;

  @override
  Future<void> writeBatch(List<PendingOperation> operations) async {
    if (operations.isEmpty) return;

    final batch = _firestore.batch();

    for (final op in operations) {
      final raw = await _materialize(op);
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
    final doc = await _firestore
        .collection('workspaces')
        .doc(workspaceUuid)
        .get();
    return doc.exists ? doc.data() : null;
  }

  @override
  Future<List<Map<String, dynamic>>> getWorkspacesByOwnerUuid(
    String userUuid,
  ) async {
    final snapshot = await _firestore
        .collection('workspaces')
        .where('owner_uuid', isEqualTo: userUuid)
        .get();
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
    final doc = await _firestore.collection('users').doc(userFirebaseUid).get();
    return doc.exists && doc.data()?['uuid'] != null;
  }

  String _buildPath(PendingOperation op, Map<String, dynamic> row) {
    final userUid = op.userFirebaseUid;
    final wsUuid = op.workspaceUuid;
    final entityType = op.entityType;

    if (entityType == 'users') return _createPath(userUid);
    if (entityType == 'workspaces') return _createPath(userUid, wsUuid);
    return _createPath(
      userUid,
      wsUuid,
      entityType,
      op.entityUuid ?? row['uuid'],
    );
  }

  String _createPath(
    String userUid, [
    String? wsUuid,
    String? entityType,
    String? entityUuid,
  ]) {
    String path = wsUuid == null ? 'users/$userUid' : 'workspaces/$wsUuid';
    if (entityType != null && entityUuid != null) {
      path += '/$entityType/$entityUuid';
    }
    return path;
  }

  Future<List<Map<String, dynamic>>> _materialize(PendingOperation op) async {
    switch (op.entityType) {
      case 'users':
        final u = await _userDao.getByFirebaseUid(op.userFirebaseUid);
        return [if (u != null) UserFirestore.toFirestore(u)];
      case 'workspaces':
        final w = await _workspaceDao.get(op.entityUuid!);
        return [if (w != null) WorkspaceFirestore.toFirestore(w)];
      case 'accounts':
        final a = await _accountDao.get(op.entityUuid!);
        return [if (a != null) AccountFirestore.toFirestore(a)];
      case 'funds':
        final f = await _fundDao.getByWorkspaceUuid(op.workspaceUuid);
        return f.map(FundFirestore.toFirestore).toList();
      case 'categories':
        final c = await _categoryDao.get(op.entityUuid!);
        return [if (c != null) CategoryFirestore.toFirestore(c)];
      case 'transactions':
        final t = await _transactionDao.get(op.entityUuid!);
        return [if (t != null) TransactionFirestore.toFirestore(t)];
      case 'transactionFunds':
        final tf = await _transactionFundDao.get(op.entityUuid!);
        return [if (tf != null) TransactionFundFirestore.toFirestore(tf)];
    }
    return [];
  }
}

final firebaseFirestoreProvider = Provider<FirebaseFirestore>((ref) {
  return FirebaseFirestore.instance;
});

final cloudDaoProvider = Provider<CloudDao>((ref) {
  return FirestoreCloudDao(
    ref.read(firebaseFirestoreProvider),
    ref.read(userDaoProvider),
    ref.read(workspaceDaoProvider),
    ref.read(accountDaoProvider),
    ref.read(fundDaoProvider),
    ref.read(categoryDaoProvider),
    ref.read(transactionDaoProvider),
    ref.read(transactionFundDaoProvider),
  );
});
