import 'package:flutter/material.dart';
import 'package:localstorage/localstorage.dart';
import 'package:ps_rental/models/user.dart';
import 'package:ps_rental/services/api_service.dart';

class AuthProvider with ChangeNotifier {
  User? _user;
  String? _token;
  bool _isLoading = true;
  String? _error;
  
  final LocalStorage _localStorage = LocalStorage('ps_rental_storage');

  User? get user => _user;
  String? get token => _token;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _token != null;
  String? get error => _error;

  AuthProvider() {
    _initializeAuth();
  }

  Future<void> _initializeAuth() async {
    try {
      await _localStorage.ready;
      _token = _localStorage.getItem('auth_token');

      if (_token != null) {
        ApiService.setToken(_token!);
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Hanya panggil register - akan return user data tapi tanpa token
      // User harus login setelah registrasi
      await ApiService.register(
        name: name,
        email: email,
        password: password,
      );

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Registrasi gagal: ${e.toString().replaceFirst('Exception: ', '')}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiService.login(
        email: email,
        password: password,
      );

      _token = response.data.accessToken;
      _user = response.data.user;

      // Save token to local storage
      await _localStorage.ready;
      await _localStorage.setItem('auth_token', _token!);

      ApiService.setToken(_token!);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Login gagal: ${e.toString().replaceFirst('Exception: ', '')}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    try {
      await ApiService.logout();
    } catch (e) {
      _error = e.toString();
    }

    _token = null;
    _user = null;
    ApiService.clearToken();

    await _localStorage.ready;
    await _localStorage.deleteItem('auth_token');

    notifyListeners();
  }
}
