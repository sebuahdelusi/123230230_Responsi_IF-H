import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:get/get.dart';
import '../models/product.dart';

class ApiService extends GetxService {
  static const String _baseUrl = 'https://dummyjson.com';

  Future<ApiService> init() async {
    return this;
  }

  Future<List<Product>> fetchProducts() async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/products?limit=100'));
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final List<dynamic> productsJson = data['products'] ?? [];
        return productsJson.map((json) => Product.fromJson(json)).toList();
      } else {
        throw 'gabisa loadddd: Server returned code ${response.statusCode}';
      }
    } catch (e) {
      throw 'Failed to fetch products: $e';
    }
  }

  Future<List<String>> fetchCategories() async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/products/category-list'));
      if (response.statusCode == 200) {
        final List<dynamic> categoriesJson = json.decode(response.body);
        return categoriesJson.map((e) => e.toString()).toList();
      } else {
        throw 'gabisa load kategoliee: Server returned code ${response.statusCode}';
      }
    } catch (e) {
      throw 'gabisa fetch kategoliii: $e';
    }
  }
}
