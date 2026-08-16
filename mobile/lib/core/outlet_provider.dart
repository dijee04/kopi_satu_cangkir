import 'package:flutter/material.dart';
import 'api_service.dart';

class OutletProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  List<dynamic> _outlets = [];
  Map<String, dynamic>? _selectedOutlet;
  bool _isLoading = false;

  List<dynamic> get outlets => _outlets;
  Map<String, dynamic>? get selectedOutlet => _selectedOutlet;
  bool get isLoading => _isLoading;

  OutletProvider() {
    fetchOutlets();
  }

  Future<void> fetchOutlets() async {
    _isLoading = true;
    notifyListeners();

    final fetched = await _apiService.getOutlets();
    _outlets = fetched;
    _isLoading = false;

    if (_outlets.isNotEmpty && _selectedOutlet == null) {
      _selectedOutlet = _outlets.first;
    }

    notifyListeners();
  }

  void selectOutlet(Map<String, dynamic> outlet) {
    _selectedOutlet = outlet;
    notifyListeners();
  }
}
