import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:secondapp/manual_products/arabic_products.dart';
import 'package:secondapp/manual_products/french_products.dart';

class ProductProvider with ChangeNotifier {
  List<Map<String, String>> _products = [];
  List<Map<String, String>> _favorites = [];
  bool _isLoading = false;

  List<Map<String, String>> get products => _products;
  List<Map<String, String>> get favorites => _favorites;
  bool get isLoading => _isLoading;

  Future<void> fetchProducts() async {
    _isLoading = true;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    final langCode = prefs.getString('language') ?? 'en';
    final token = prefs.getString('auth_token');

    if (langCode == 'en') {
      if (token == null) return;
      try {
        final response = await http.get(
          Uri.parse('http://10.0.2.2:8000/api/products'),
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        );

        final body = jsonDecode(response.body);
        if (response.statusCode == 200 && body['success'] == true) {
          final items = body['data'] as List;
          _products = items.map<Map<String, String>>((item) {
            final image = item['image']?.toString();
            return {
              'title': item['name']?.toString() ?? 'No Title',
              'image': (image != null && image.isNotEmpty)
                  ? image
                  : 'assets/images/Media.jpg',
              'description': item['detail']?.toString() ?? '',
              'id': item['id']?.toString() ?? '',
            };
          }).toList();
        }
      } catch (e) {
        debugPrint('Fetch error: $e');
      }
    } else if (langCode == 'ar') {
      _products = arabicProductList;
    } else if (langCode == 'fr') {
      _products = frenchProductList;
    }

    _isLoading = false;
    notifyListeners();
  }

  bool isFavorite(String id) {
    return _favorites.any((item) => item['id'] == id);
  }

  Future<void> toggleFavorite(Map<String, String> product) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    if (token == null) return;

    final action = isFavorite(product['id']!) ? 'remove' : 'add';
    final data = {'action': action, 'product_id': product['id']};

    try {
      final response = await http.post(
        Uri.parse('http://10.0.2.2:8000/api/favorite'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(data),
      );

      if (response.statusCode == 200) {
        if (action == 'add') {
          _favorites.add(product);
        } else {
          _favorites.removeWhere((item) => item['id'] == product['id']);
        }
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Favorite toggle error: $e');
    }
  }
}
