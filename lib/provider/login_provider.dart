import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class LoginProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _error;
  bool _success = false;

  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get success => _success;

  Future<void> login({required String email, required String password}) async {
    final url = Uri.parse('http://10.0.2.2:8000/api/login');
    final data = {"email": email, "password": password};

    _isLoading = true; //i am loading data
    _error = null; //clear errors
    _success = false; //no success
    notifyListeners(); //for UI to be ready to change

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(data),
      );

      final body = jsonDecode(response.body);

      if (response.statusCode == 200 && body['success'] == true) {
        _success = true;

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', body['data']['token']);
      } else {
        _error = jsonEncode(body['data']);
      }
    } catch (e) {
      _error = "Connection error: $e";
    }

    _isLoading = false;
    notifyListeners();
  }

  void reset() {
    _error = null;
    _success = false;
    notifyListeners();
  }
}
