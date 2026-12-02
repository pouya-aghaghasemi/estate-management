import 'package:shared_preferences/shared_preferences.dart';

class LicenseStorage {
  static const String _licenseKey = 'estate_active_license';

  Future<void> saveLicense(String licenseCode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_licenseKey, licenseCode);
  }

  Future<String?> getLicense() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_licenseKey);
  }

  Future<void> removeLicense() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_licenseKey);
  }
}
