import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'constants.dart';

class ApiService {
  // GET Outlets Kedai Kopi
  Future<List<dynamic>> getOutlets() async {
    try {
      final response = await http.get(Uri.parse('$kBaseUrl/outlets'));
      if (response.statusCode == 200) {
        return json.decode(response.body)['data'] ?? [];
      }
      return [];
    } catch (e) {
      debugPrint('Error fetching outlets: $e');
      return [];
    }
  }

  // GET AI Recommendations (Pastry Pairing)
  Future<List<dynamic>> getRecommendations(int productId) async {
    try {
      final response = await http.get(Uri.parse('$kBaseUrl/recommendations?productId=$productId'));
      if (response.statusCode == 200) {
        return json.decode(response.body)['data'] ?? [];
      }
      return [];
    } catch (e) {
      debugPrint('Error fetching AI recommendations: $e');
      return [];
    }
  }

  // GET Real-time Order Tracking Status
  Future<Map<String, dynamic>?> getOrderTrackingStatus(int orderId) async {
    try {
      final response = await http.get(Uri.parse('$kBaseUrl/orders/$orderId/status'));
      if (response.statusCode == 200) {
        return json.decode(response.body)['data'];
      }
      return null;
    } catch (e) {
      debugPrint('Error fetching order status: $e');
      return null;
    }
  }

  // AUTH: Login
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$kBaseUrl/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'email': email, 'password': password}),
      );

      final data = json.decode(response.body);
      if (response.statusCode == 200) {
        return {'success': true, 'user': data['user'], 'message': data['message']};
      }
      return {'success': false, 'message': data['error'] ?? 'Login gagal.'};
    } catch (e) {
      return {'success': false, 'message': 'Gagal terhubung ke server: $e'};
    }
  }

  // AUTH: Register
  Future<Map<String, dynamic>> register(String name, String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$kBaseUrl/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'name': name, 'email': email, 'password': password}),
      );

      final data = json.decode(response.body);
      if (response.statusCode == 200) {
        return {'success': true, 'user': data['user'], 'message': data['message']};
      }
      return {'success': false, 'message': data['error'] ?? 'Registrasi gagal.'};
    } catch (e) {
      return {'success': false, 'message': 'Gagal terhubung ke server: $e'};
    }
  }

  // AUTH: Get Profile
  Future<Map<String, dynamic>?> getUserProfile(int userId) async {
    try {
      final response = await http.get(Uri.parse('$kBaseUrl/users/$userId'));
      if (response.statusCode == 200) {
        return json.decode(response.body)['data'];
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // GET Categories
  Future<List<dynamic>> getCategories() async {
    try {
      final response = await http.get(Uri.parse('$kBaseUrl/categories'));
      if (response.statusCode == 200) {
        return json.decode(response.body)['data'] ?? [];
      }
      return [];
    } catch (e) {
      debugPrint('Error fetching categories: $e');
      return [];
    }
  }

  // GET Products
  Future<List<dynamic>> getProducts({String? categoryId, String? search}) async {
    try {
      final queryParams = <String>[];
      if (categoryId != null && categoryId != '1') {
        queryParams.add('categoryId=${Uri.encodeComponent(categoryId)}');
      }
      if (search != null && search.trim().isNotEmpty) {
        queryParams.add('search=${Uri.encodeComponent(search.trim())}');
      }

      String url = '$kBaseUrl/products';
      if (queryParams.isNotEmpty) {
        url += '?${queryParams.join('&')}';
      }

      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        return json.decode(response.body)['data'] ?? [];
      }
      return [];
    } catch (e) {
      debugPrint('Error fetching products: $e');
      return [];
    }
  }

  // GET Product Detail
  Future<Map<String, dynamic>> getProductDetail(int id) async {
    try {
      final response = await http.get(Uri.parse('$kBaseUrl/products/$id'));
      if (response.statusCode == 200) {
        return json.decode(response.body)['data'];
      }
      throw Exception('Produk tidak ditemukan');
    } catch (e) {
      throw Exception('Gagal mengambil detail produk: $e');
    }
  }

  // POST Order
  Future<Map<String, dynamic>> placeOrder({
    int? userId,
    required List<Map<String, dynamic>> items,
    required int total,
    String orderType = 'Dine In',
    String paymentMethod = 'QRIS',
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$kBaseUrl/orders'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'userId': userId,
          'items': items,
          'total': total,
          'orderType': orderType,
          'paymentMethod': paymentMethod,
        }),
      );

      final data = json.decode(response.body);
      if (response.statusCode == 200) {
        return {
          'success': true,
          'orderId': data['orderId'],
          'message': data['message'],
          'snapToken': data['snapToken'],
          'snapRedirectUrl': data['snapRedirectUrl'],
        };
      }
      return {'success': false, 'message': data['error'] ?? 'Gagal memproses pesanan.'};
    } catch (e) {
      debugPrint('Error placing order: $e');
      return {'success': false, 'message': 'Gagal terhubung ke server.'};
    }
  }

  // GET Orders
  Future<List<dynamic>> getOrders({int? userId}) async {
    try {
      String url = '$kBaseUrl/orders';
      if (userId != null) {
        url += '?userId=$userId';
      }
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        return json.decode(response.body)['data'] ?? [];
      }
      return [];
    } catch (e) {
      debugPrint('Error fetching orders: $e');
      return [];
    }
  }

  // ADDRESS API
  Future<List<dynamic>> getAddresses(int userId) async {
    try {
      final response = await http.get(Uri.parse('$kBaseUrl/addresses/$userId'));
      if (response.statusCode == 200) {
        return json.decode(response.body)['data'] ?? [];
      }
      return [];
    } catch (e) {
      debugPrint('Error fetching addresses: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>> addAddress(Map<String, dynamic> addressData) async {
    try {
      final response = await http.post(
        Uri.parse('$kBaseUrl/addresses'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(addressData),
      );
      final data = json.decode(response.body);
      if (response.statusCode == 200) {
        return {'success': true, 'data': data['data'], 'message': data['message']};
      }
      return {'success': false, 'message': data['error'] ?? 'Gagal menambah alamat.'};
    } catch (e) {
      return {'success': false, 'message': 'Gagal terhubung ke server: $e'};
    }
  }

  Future<Map<String, dynamic>> updateAddress(int id, Map<String, dynamic> addressData) async {
    try {
      final response = await http.put(
        Uri.parse('$kBaseUrl/addresses/$id'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(addressData),
      );
      final data = json.decode(response.body);
      if (response.statusCode == 200) {
        return {'success': true, 'data': data['data'], 'message': data['message']};
      }
      return {'success': false, 'message': data['error'] ?? 'Gagal memperbarui alamat.'};
    } catch (e) {
      return {'success': false, 'message': 'Gagal terhubung ke server: $e'};
    }
  }

  Future<bool> deleteAddress(int id) async {
    try {
      final response = await http.delete(Uri.parse('$kBaseUrl/addresses/$id'));
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  Future<bool> setPrimaryAddress(int id, int userId) async {
    try {
      final response = await http.put(
        Uri.parse('$kBaseUrl/addresses/$id/primary'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'userId': userId}),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}
