import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._service);

  final AuthService _service;
  bool _loading = false;
  String? _error;

  bool get loading => _loading;
  String? get error => _error;

  Future<bool> register(String name, String email, String password) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      await _service.register(name, email, password);
      return true;
    } on FirebaseAuthException catch (e) {
      _error = _service.errorMessage(e);
      return false;
    } catch (_) {
      _error = 'Registrasi gagal. Silakan coba kembali.';
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      await _service.login(email, password);
      return true;
    } on FirebaseAuthException catch (e) {
      _error = _service.errorMessage(e);
      return false;
    } catch (_) {
      _error = 'Login gagal. Silakan coba kembali.';
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> loginGoogle() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      await _service.loginGoogle();
      return true;
    } on FirebaseAuthException catch (e) {
      _error = _service.errorMessage(e);
      return false;
    } catch (_) {
      _error = 'Login Google gagal. Silakan coba kembali.';
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> kirimResetPassword(String email) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      await _service.kirimResetPassword(email);
      return true;
    } on FirebaseAuthException catch (e) {
      _error = e.code == 'user-not-found'
          ? 'Email belum terdaftar.'
          : _service.errorMessage(e);
      return false;
    } catch (_) {
      _error = 'Gagal mengirim email. Silakan coba kembali.';
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> logout() => _service.logout();
}
