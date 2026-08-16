import 'package:flutter/material.dart';
import 'api_service.dart';

class AuthProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  Map<String, dynamic>? _user;
  bool _isLoading = false;

  Map<String, dynamic>? get user => _user;
  bool get isLoggedIn => _user != null;
  bool get isLoading => _isLoading;
  int get userPoints => _user?['points'] ?? 0;

  Future<Map<String, dynamic>> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    final result = await _apiService.login(email, password);
    _isLoading = false;

    if (result['success']) {
      _user = result['user'];
      notifyListeners();
    } else {
      notifyListeners();
    }
    return result;
  }

  Future<Map<String, dynamic>> register(String name, String email, String password) async {
    _isLoading = true;
    notifyListeners();

    final result = await _apiService.register(name, email, password);
    _isLoading = false;

    if (result['success']) {
      _user = result['user'];
      notifyListeners();
    } else {
      notifyListeners();
    }
    return result;
  }

  Future<void> refreshProfile() async {
    if (_user != null && _user!['id'] != null) {
      final updated = await _apiService.getUserProfile(_user!['id']);
      if (updated != null) {
        _user = updated;
        notifyListeners();
      }
    }
  }

  void logout() {
    _user = null;
    notifyListeners();
  }
}
