import 'dart:convert';
import 'package:http/http.dart' as http;
import 'constants.dart';

class ApiService {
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

  Future<bool> placeOrder({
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

  Future<List<dynamic>> getOrders() async {
    try {
      final response = await http.get(Uri.parse('$kBaseUrl/orders'));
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
