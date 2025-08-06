import 'package:shared_preferences/shared_preferences.dart';

class SharedPrefsHelper {
  static Future<void> saveAdminCredentials(
    String email,
    String password,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('admin_email', email);
    await prefs.setString('admin_password', password);
  }

  static Future<Map<String, String?>> getAdminCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'email': prefs.getString('admin_email'),
      'password': prefs.getString('admin_password'),
    };
  }

  static Future<bool> checkCredentials(String email, String password) async {
    final creds = await getAdminCredentials();
    return creds['email'] == email && creds['password'] == password;
  }

  static Future<bool> adminExists() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey('admin_email') &&
        prefs.containsKey('admin_password');
  }
}
