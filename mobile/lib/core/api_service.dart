import 'dart:convert';
import 'package:http/http.dart' as http;
import 'constants.dart';

class ApiService {
  Future<List<dynamic>> getCategories() async {
    try {
      final response = await http.get(Uri.parse('$kBaseUrl/categories'));
      if (response.statusCode == 200) {
        return json.decode(response.body)['data'];
      }
      return [];
    } catch (e) {
      print('Error fetching categories: $e');
      return [];
    }
  }

  Future<List<dynamic>> getProducts({String? categoryId}) async {
    try {
      String url = '$kBaseUrl/products';
      if (categoryId != null) {
        url += '?categoryId=$categoryId';
      }
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        return json.decode(response.body)['data'];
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
      throw Exception('Product not found');
    } catch (e) {
      throw Exception('Error fetching detail: $e');
    }
  }

  Future<bool> placeOrder(List<Map<String, dynamic>> items, int total) async {
    try {
      final response = await http.post(
        Uri.parse('$kBaseUrl/orders'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'items': json.encode(items), // Double encode internal structure or specific protocol
          'total': total
        }),
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Error placing order: $e');
      return false;
    }
  }
}
