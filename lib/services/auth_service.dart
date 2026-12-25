import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_sign_in/google_sign_in.dart';

import '../models/app_user.dart';
import 'user_service.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Web client ID (client_type 3) dari google-services.json
  static const _serverClientId =
      '813060485714-3mcejv3t8tk0ste1300gj0mmri5kduni.apps.googleusercontent.com';

  static bool _googleReady = false;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<void> register(String name, String email, String password) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = cred.user!;
    await user.updateDisplayName(name);
    await UserService().simpanProfil(
      AppUser(uid: user.uid, name: name, email: email),
    );
  }

  Future<void> login(String email, String password) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<void> kirimResetPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  Future<void> loginGoogle() async {
    final UserCredential cred;

    if (kIsWeb) {
      cred = await _auth.signInWithPopup(GoogleAuthProvider());
    } else {
      if (!_googleReady) {
        await GoogleSignIn.instance.initialize(serverClientId: _serverClientId);
        _googleReady = true;
      }
      try {
        final account = await GoogleSignIn.instance.authenticate();
        final credential = GoogleAuthProvider.credential(
          idToken: account.authentication.idToken,
        );
        cred = await _auth.signInWithCredential(credential);
      } on GoogleSignInException catch (e) {
        if (e.code == GoogleSignInExceptionCode.canceled) {
          throw FirebaseAuthException(code: 'canceled');
        }
        rethrow;
      }
    }

    final user = cred.user!;
    await UserService().simpanProfil(
      AppUser(
        uid: user.uid,
        name: user.displayName ?? (user.email ?? 'Pengguna'),
        email: user.email ?? '',
      ),
    );
  }

  Future<void> logout() async {
    if (!kIsWeb && _googleReady) {
      await GoogleSignIn.instance.signOut();
    }
    await _auth.signOut();
  }

  String errorMessage(FirebaseAuthException error) {
    switch (error.code) {
      case 'weak-password':
        return 'Kata sandi minimal 6 karakter.';
      case 'email-already-in-use':
        return 'Email sudah terdaftar.';
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau kata sandi salah.';
      case 'network-request-failed':
        return 'Periksa koneksi internet.';
      case 'operation-not-allowed':
        return 'Aktifkan metode login ini di Firebase Console.';
      case 'popup-closed-by-user':
      case 'canceled':
      case 'cancelled-popup-request':
        return 'Login Google dibatalkan.';
      default:
        return error.message ?? 'Terjadi kesalahan autentikasi.';
    }
  }
}
