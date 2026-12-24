import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/room_log.dart';
import '../models/smart_device.dart';

class FirestoreService {
  FirestoreService({FirebaseFirestore? firestore}) : _firestore = firestore;

  final FirebaseFirestore? _firestore;

  FirebaseFirestore get _db => _firestore ?? FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      _db.collection('users').doc(uid);

  CollectionReference<Map<String, dynamic>> _devicesCol(String uid) =>
      _userDoc(uid).collection('devices');

  CollectionReference<Map<String, dynamic>> _logsCol(String uid) =>
      _userDoc(uid).collection('logs');

  Future<void> saveUserProfile({
    required String uid,
    required String name,
    required String email,
  }) async {
    await _userDoc(uid).set(
      {
        'name': name,
        'email': email,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  Future<void> saveFcmToken({
    required String uid,
    required String token,
  }) async {
    await _userDoc(uid).set(
      {
        'fcmToken': token,
        'tokenUpdatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  Future<void> saveAutomationSettings({
    required String uid,
    required double setPoint,
    required bool automationEnabled,
  }) async {
    await _userDoc(uid).set(
      {
        'setPoint': setPoint,
        'automationEnabled': automationEnabled,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  Stream<List<SmartDevice>> watchDevices(String uid) {
    return _devicesCol(uid).orderBy('updatedAt', descending: false).snapshots().map(
          (snap) => snap.docs
              .map((doc) => SmartDevice.fromFirestore(doc.data(), docId: doc.id))
              .toList(),
        );
  }

  Future<void> upsertDevice(String uid, SmartDevice device) async {
    await _devicesCol(uid).doc(device.id).set(
          device.toFirestore(),
          SetOptions(merge: true),
        );
  }

  Future<void> deleteDevice(String uid, String deviceId) async {
    await _devicesCol(uid).doc(deviceId).delete();
  }

  Stream<List<RoomLog>> watchLogs(String uid) {
    return _logsCol(uid)
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => RoomLog.fromFirestore(doc.data(), docId: doc.id))
              .toList(),
        );
  }

  Future<void> addLog(String uid, RoomLog log) async {
    await _logsCol(uid).doc(log.id).set(log.toFirestore());
  }
}
