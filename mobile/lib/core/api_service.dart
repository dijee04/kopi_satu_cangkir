import 'dart:convert';
import 'package:http/http.dart' as http;
import 'constants.dart';

class ApiService {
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
      print('Error fetching categories: $e');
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
      print('Error fetching products: $e');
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
  Future<bool> placeOrder({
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
          'items': json.encode(items),
          'total': total,
          'orderType': orderType,
          'paymentMethod': paymentMethod,
        }),
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Error placing order: $e');
      return false;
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
      print('Error fetching orders: $e');
      return [];
    }
  }
}
