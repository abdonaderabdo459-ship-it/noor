import 'package:shared_preferences/shared_preferences.dart';

/// تخزين محلي بسيط فوق `SharedPreferences`.
/// كل حالة التطبيق تبقى على الجهاز، بدون أي حساب أو مزامنة.
class LocalStore {
  LocalStore._(this._preferences);

  final SharedPreferences _preferences;

  static Future<LocalStore> create() async {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    return LocalStore._(preferences);
  }

  String? readString(String key) => _preferences.getString(key);

  bool readBool(String key, {bool fallback = false}) =>
      _preferences.getBool(key) ?? fallback;

  int readInt(String key, {int fallback = 0}) =>
      _preferences.getInt(key) ?? fallback;

  double readDouble(String key, {double fallback = 0}) =>
      _preferences.getDouble(key) ?? fallback;

  Future<void> writeString(String key, String value) =>
      _preferences.setString(key, value);

  Future<void> writeBool(String key, {required bool value}) =>
      _preferences.setBool(key, value);

  Future<void> writeInt(String key, int value) =>
      _preferences.setInt(key, value);

  Future<void> writeDouble(String key, double value) =>
      _preferences.setDouble(key, value);

  Future<void> remove(String key) => _preferences.remove(key);
}
