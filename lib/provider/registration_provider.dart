import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class RegistrationProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _error;
  bool _success = false;

  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get success => _success;

  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    _isLoading = true;
    _error = null;
    _success = false;
    notifyListeners();

    final url = Uri.parse('http://10.0.2.2:8000/api/register');
    final data = {
      "name": name,
      "email": email,
      "password": password,
      "c_password": confirmPassword,
    };

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(data),
      );
      final body = jsonDecode(response.body);

      if (response.statusCode == 200 && body['success'] == true) {
        _success = true;
      } else {
        _error = body['data']?.toString() ?? "Registration failed";
      }
    } catch (e) {
      _error = "Connection error: $e";
    }

    _isLoading = false;
    notifyListeners();
  }

  void reset() {
    _isLoading = false;
    _success = false;
    _error = null;
    notifyListeners();
  }
}
