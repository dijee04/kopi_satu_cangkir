import 'package:flutter/foundation.dart';
import 'api_service.dart';

class AddressModel {
  final int id;
  final int userId;
  final String label; // Rumah, Kantor, Apartemen, Lainnya
  final String recipientName;
  final String phone;
  final String fullAddress;
  final String benchmarkNote;
  final String cityDistrict;
  final String postalCode;
  final bool isPrimary;

  AddressModel({
    required this.id,
    required this.userId,
    required this.label,
    required this.recipientName,
    required this.phone,
    required this.fullAddress,
    required this.benchmarkNote,
    required this.cityDistrict,
    required this.postalCode,
    required this.isPrimary,
  });

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    return AddressModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      userId: json['userId'] is int ? json['userId'] : int.parse((json['userId'] ?? 1).toString()),
      label: json['label'] ?? 'Rumah',
      recipientName: json['recipientName'] ?? '',
      phone: json['phone'] ?? '',
      fullAddress: json['fullAddress'] ?? '',
      benchmarkNote: json['benchmarkNote'] ?? '',
      cityDistrict: json['cityDistrict'] ?? '',
      postalCode: json['postalCode'] ?? '',
      isPrimary: json['isPrimary'] == 1 || json['isPrimary'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'label': label,
      'recipientName': recipientName,
      'phone': phone,
      'fullAddress': fullAddress,
      'benchmarkNote': benchmarkNote,
      'cityDistrict': cityDistrict,
      'postalCode': postalCode,
      'isPrimary': isPrimary ? 1 : 0,
    };
  }
}

class AddressProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  List<AddressModel> _addresses = [
    AddressModel(
      id: 1,
      userId: 1,
      label: 'Rumah',
      recipientName: 'Pelanggan Setia',
      phone: '0812-9876-5432',
      fullAddress: 'Jl. Sudirman No. 123, RT 02/RW 05',
      benchmarkNote: 'Pagar Hitam, Samping Alfamart',
      cityDistrict: 'Jakarta Pusat, Tanah Abang',
      postalCode: '10210',
      isPrimary: true,
    ),
    AddressModel(
      id: 2,
      userId: 1,
      label: 'Kantor',
      recipientName: 'Pelanggan Setia (Kantor)',
      phone: '0812-9876-5432',
      fullAddress: 'Menara BCA Lt. 25, Jl. M.H. Thamrin No. 1',
      benchmarkNote: 'Lobi Utama, Masuk via Lift Utara',
      cityDistrict: 'Jakarta Pusat, Menteng',
      postalCode: '10310',
      isPrimary: false,
    ),
  ];

  int? _selectedAddressId = 1;
  bool _isLoading = false;

  List<AddressModel> get addresses => _addresses;
  bool get isLoading => _isLoading;

  AddressModel? get selectedAddress {
    if (_addresses.isEmpty) return null;
    return _addresses.firstWhere(
      (a) => a.id == _selectedAddressId,
      orElse: () => primaryAddress ?? _addresses.first,
    );
  }

  AddressModel? get primaryAddress {
    if (_addresses.isEmpty) return null;
    return _addresses.firstWhere(
      (a) => a.isPrimary,
      orElse: () => _addresses.first,
    );
  }

  void selectAddress(int id) {
    _selectedAddressId = id;
    notifyListeners();
  }

  Future<void> fetchAddresses(int userId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final data = await _apiService.getAddresses(userId);
      if (data.isNotEmpty) {
        _addresses = data.map((json) => AddressModel.fromJson(json)).toList();
        if (_selectedAddressId == null || !_addresses.any((a) => a.id == _selectedAddressId)) {
          _selectedAddressId = primaryAddress?.id ?? _addresses.first.id;
        }
      }
    } catch (e) {
      debugPrint('Error loading addresses: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addAddress(Map<String, dynamic> addressData) async {
    _isLoading = true;
    notifyListeners();

    try {
      final res = await _apiService.addAddress(addressData);
      if (res['success'] == true && res['data'] != null) {
        final newAddr = AddressModel.fromJson(res['data']);
        if (newAddr.isPrimary) {
          _addresses = _addresses.map((a) => AddressModel.fromJson({...a.toJson(), 'isPrimary': 0})).toList();
        }
        _addresses.insert(0, newAddr);
        _selectedAddressId = newAddr.id;
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } catch (e) {
      debugPrint('Error adding address: $e');
    }

    // Fallback local addition if offline
    final int newId = DateTime.now().millisecondsSinceEpoch % 10000;
    final bool isPrimary = addressData['isPrimary'] == true || addressData['isPrimary'] == 1;
    if (isPrimary) {
      _addresses = _addresses.map((a) => AddressModel.fromJson({...a.toJson(), 'isPrimary': 0})).toList();
    }

    final newAddr = AddressModel(
      id: newId,
      userId: addressData['userId'] ?? 1,
      label: addressData['label'] ?? 'Rumah',
      recipientName: addressData['recipientName'] ?? '',
      phone: addressData['phone'] ?? '',
      fullAddress: addressData['fullAddress'] ?? '',
      benchmarkNote: addressData['benchmarkNote'] ?? '',
      cityDistrict: addressData['cityDistrict'] ?? '',
      postalCode: addressData['postalCode'] ?? '',
      isPrimary: isPrimary,
    );

    _addresses.insert(0, newAddr);
    _selectedAddressId = newAddr.id;
    _isLoading = false;
    notifyListeners();
    return true;
  }

  Future<bool> updateAddress(int id, Map<String, dynamic> addressData) async {
    _isLoading = true;
    notifyListeners();

    try {
      final res = await _apiService.updateAddress(id, addressData);
      if (res['success'] == true && res['data'] != null) {
        final updated = AddressModel.fromJson(res['data']);
        final index = _addresses.indexWhere((a) => a.id == id);
        if (index != -1) {
          if (updated.isPrimary) {
            _addresses = _addresses.map((a) => AddressModel.fromJson({...a.toJson(), 'isPrimary': 0})).toList();
          }
          _addresses[index] = updated;
        }
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } catch (e) {
      debugPrint('Error updating address: $e');
    }

    // Fallback local update
    final index = _addresses.indexWhere((a) => a.id == id);
    if (index != -1) {
      final bool isPrimary = addressData['isPrimary'] == true || addressData['isPrimary'] == 1;
      if (isPrimary) {
        _addresses = _addresses.map((a) => AddressModel.fromJson({...a.toJson(), 'isPrimary': 0})).toList();
      }
      _addresses[index] = AddressModel(
        id: id,
        userId: addressData['userId'] ?? _addresses[index].userId,
        label: addressData['label'] ?? _addresses[index].label,
        recipientName: addressData['recipientName'] ?? _addresses[index].recipientName,
        phone: addressData['phone'] ?? _addresses[index].phone,
        fullAddress: addressData['fullAddress'] ?? _addresses[index].fullAddress,
        benchmarkNote: addressData['benchmarkNote'] ?? _addresses[index].benchmarkNote,
        cityDistrict: addressData['cityDistrict'] ?? _addresses[index].cityDistrict,
        postalCode: addressData['postalCode'] ?? _addresses[index].postalCode,
        isPrimary: isPrimary,
      );
    }

    _isLoading = false;
    notifyListeners();
    return true;
  }

  Future<bool> deleteAddress(int id) async {
    _addresses.removeWhere((a) => a.id == id);
    if (_selectedAddressId == id) {
      _selectedAddressId = _addresses.isNotEmpty ? _addresses.first.id : null;
    }
    notifyListeners();
    await _apiService.deleteAddress(id);
    return true;
  }

  Future<bool> setPrimaryAddress(int id, int userId) async {
    _addresses = _addresses.map((a) {
      return AddressModel.fromJson({...a.toJson(), 'isPrimary': a.id == id ? 1 : 0});
    }).toList();
    _selectedAddressId = id;
    notifyListeners();
    await _apiService.setPrimaryAddress(id, userId);
    return true;
  }
}
