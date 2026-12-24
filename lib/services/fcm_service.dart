import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import '../firebase_options.dart';
import 'firestore_service.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  debugPrint(
    'FCM background message: ${message.notification?.title ?? message.messageId}',
  );
}

class FcmService {
  FcmService({
    FirebaseMessaging? messaging,
    FirestoreService? firestore,
  })  : _messaging = messaging,
        _firestore = firestore;

  final FirebaseMessaging? _messaging;
  final FirestoreService? _firestore;

  StreamSubscription<String>? _tokenSub;
  StreamSubscription<RemoteMessage>? _messageSub;
  String? _lastToken;

  String? get lastToken => _lastToken;

  FirebaseMessaging get _fcm => _messaging ?? FirebaseMessaging.instance;
  FirestoreService get _firestoreService => _firestore ?? FirestoreService();

  Future<String?> initForUser(
    String uid, {
    required void Function(String title, String body) onForegroundMessage,
  }) async {
    await stop();
    try {
      await _fcm.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      final token = await _fcm.getToken();
      _lastToken = token;
      if (token != null) {
        await _firestoreService.saveFcmToken(uid: uid, token: token);
      }

      _tokenSub = _fcm.onTokenRefresh.listen((newToken) {
        _lastToken = newToken;
        _firestoreService.saveFcmToken(uid: uid, token: newToken).catchError(
              (Object e) => debugPrint('Gagal simpan refresh FCM token: $e'),
            );
      });

      _messageSub = FirebaseMessaging.onMessage.listen((message) {
        final title = message.notification?.title ?? 'Peringatan SmartRoom';
        final body = message.notification?.body ?? 'Ada pembaruan sensor suhu.';
        onForegroundMessage(title, body);
      });

      return token;
    } catch (e) {
      debugPrint('Inisialisasi FCM dilewati/gagal: $e');
      return null;
    }
  }

  Future<void> stop() async {
    await _tokenSub?.cancel();
    await _messageSub?.cancel();
    _tokenSub = null;
    _messageSub = null;
  }
}
