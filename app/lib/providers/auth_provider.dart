import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../repositories/auth_repository.dart';

import 'package:google_sign_in/google_sign_in.dart';

class AuthProvider extends ChangeNotifier {
  static const _tokenKey = 'auth_token';
  static const _userKey = 'auth_user';
  static const String _webClientId =
      '347952003102-1i1unpugipp7pgjj4r0o3q81mu7arujg.apps.googleusercontent.com';

  final SharedPreferences _prefs;
  final AuthRepository _repo;

  String? _token;
  Map<String, dynamic>? _user;
  bool _googleInitialized = false;
  bool _isInitializing = true;

  AuthProvider(this._prefs, this._repo) {
    _token = _prefs.getString(_tokenKey);
    final raw = _prefs.getString(_userKey);
    if (raw != null) {
      try {
        _user = jsonDecode(raw) as Map<String, dynamic>;
      } catch (_) {
        _user = null;
      }
    }

    // Jangan panggil notifyListeners() secara sinkron di constructor.
    // Gunakan Future.microtask agar inisialisasi selesai terlebih dahulu.
    Future.microtask(() {
      _isInitializing = false;
      notifyListeners();
    });
  }

  String? get token => _token;
  Map<String, dynamic>? get user => _user;
  bool get isLoggedIn => _token != null;
  bool get isInitializing => _isInitializing;

  Future<void> login(String username, String password) async {
    try {
      final data = await _repo.login(username, password).timeout(
        const Duration(seconds: 5),
      );
      await _applyLoginResult(data);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> _applyLoginResult(Map<String, dynamic> data) {
    _token = data['token'] as String;
    _user = Map<String, dynamic>.of(data)..remove('token');
    return Future.wait([
      _prefs.setString(_tokenKey, _token!),
      _prefs.setString(_userKey, jsonEncode(_user)),
    ]).then((_) => notifyListeners());
  }

  Future<void> register({
    required String username,
    required String email,
    required String password,
    required String fullName,
  }) async {
    try {
      await _repo.register(
        username: username,
        email: email,
        password: password,
        fullName: fullName,
      ).timeout(const Duration(seconds: 5));
    } catch (e) {
      rethrow;
    }
  }

  Future<bool> loginWithGoogle() async {
    try {
      if (!_googleInitialized) {
        await GoogleSignIn.instance.initialize(serverClientId: _webClientId);
        _googleInitialized = true;
      }
      final auth = await GoogleSignIn.instance.authenticate();
      final idToken = auth.authentication.idToken;
      if (idToken == null) throw Exception('ID Token kosong');
      final data = await _repo.googleLogin(idToken).timeout(
        const Duration(seconds: 5),
      );
      await _applyLoginResult(data);
      return true;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        return false;
      }
      throw Exception(e.details?.toString() ?? 'Login Google gagal');
    }
  }

  Future<void> updateProfile({
    required String fullName,
    String? username,
    String? phone,
    String? birthDate,
  }) async {
    try {
      final data = await _repo.updateProfile(
        _token!,
        fullName: fullName,
        username: username,
        phone: phone,
        birthDate: birthDate,
      ).timeout(const Duration(seconds: 5));
      final updatedUser = Map<String, dynamic>.from(_user ?? {})..addAll(data);
      if (username != null) {
        updatedUser['username'] = username;
      }
      _user = updatedUser;
      await _prefs.setString(_tokenKey, _token!);
      await _prefs.setString(_userKey, jsonEncode(_user));
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (_token == null) {
      throw Exception('Silakan login terlebih dahulu');
    }
    try {
      await _repo.changePassword(
        _token!,
        currentPassword: currentPassword,
        newPassword: newPassword,
      ).timeout(const Duration(seconds: 5));
    } catch (e) {
      rethrow;
    }
  }

  Future<void> forgotPassword(String email) async {
    try {
      await _repo.forgotPassword(email).timeout(const Duration(seconds: 5));
    } catch (e) {
      rethrow;
    }
  }

  Future<String> verifyOtp(String email, String otp) async {
    try {
      return await _repo.verifyOtp(email, otp).timeout(
        const Duration(seconds: 5),
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<void> resetPassword(String resetToken, String newPassword) async {
    try {
      await _repo.resetPassword(resetToken, newPassword).timeout(
        const Duration(seconds: 5),
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateProfilePhoto(List<int> bytes, String filename) async {
    try {
      final avatar = await _repo.uploadAvatar(_token!, bytes, filename).timeout(
        const Duration(seconds: 5),
      );
      _user = Map<String, dynamic>.from(_user ?? {})..['avatar'] = avatar;
      await _prefs.setString(_tokenKey, _token!);
      await _prefs.setString(_userKey, jsonEncode(_user));
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> logout() async {
    try {
      await GoogleSignIn.instance.signOut();
    } catch (_) {}
    final tokenLama = _token;
    _token = null;
    _user = null;
    await _prefs.remove(_tokenKey);
    await _prefs.remove(_userKey);
    notifyListeners();
    if (tokenLama != null) {
      try {
        await _repo.logout(tokenLama).timeout(const Duration(seconds: 5));
      } catch (_) {}
    }
  }

  /// Hapus token dan user yang tersimpan (dipakai saat token tidak valid / 401).
  Future<void> clearToken() async {
    _token = null;
    _user = null;
    await _prefs.remove(_tokenKey);
    await _prefs.remove(_userKey);
    notifyListeners();
  }
}
