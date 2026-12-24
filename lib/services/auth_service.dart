import 'package:firebase_auth/firebase_auth.dart';
import '../models/auth_user.dart';
import 'firestore_service.dart';

class AuthService {
  AuthService({
    FirebaseAuth? auth,
    FirestoreService? firestore,
  })  : _auth = auth,
        _firestore = firestore;

  final FirebaseAuth? _auth;
  final FirestoreService? _firestore;

  FirebaseAuth get _firebaseAuth => _auth ?? FirebaseAuth.instance;
  FirestoreService get _firestoreService => _firestore ?? FirestoreService();

  AuthUser? _mapUser(User? user) {
    if (user == null) return null;
    return AuthUser(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName,
    );
  }

  AuthUser? get currentUser => _mapUser(_firebaseAuth.currentUser);

  Stream<AuthUser?> authStateChanges() =>
      _firebaseAuth.authStateChanges().map(_mapUser);

  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = _mapUser(credential.user);
      if (user == null) {
        throw Exception('Akun tidak ditemukan setelah login.');
      }
      return user;
    } on FirebaseAuthException catch (e) {
      throw Exception(mapAuthError(e.code));
    }
  }

  Future<AuthUser> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final fbUser = credential.user;
      if (fbUser == null) {
        throw Exception('Gagal membuat akun.');
      }
      await fbUser.updateDisplayName(name.trim());
      await _firestoreService.saveUserProfile(
        uid: fbUser.uid,
        name: name.trim(),
        email: email.trim(),
      );
      return AuthUser(
        uid: fbUser.uid,
        email: email.trim(),
        displayName: name.trim(),
      );
    } on FirebaseAuthException catch (e) {
      throw Exception(mapAuthError(e.code));
    }
  }

  Future<void> signOut() => _firebaseAuth.signOut();

  static String mapAuthError(String code) {
    switch (code) {
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'user-disabled':
        return 'Akun ini telah dinonaktifkan.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau password salah.';
      case 'email-already-in-use':
        return 'Email sudah terdaftar. Silakan login.';
      case 'weak-password':
        return 'Password terlalu lemah (minimal 6 karakter).';
      case 'network-request-failed':
        return 'Tidak ada koneksi internet. Coba lagi nanti.';
      default:
        return 'Autentikasi gagal ($code).';
    }
  }
}
