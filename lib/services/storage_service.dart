import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService extends GetxService {
  late final SharedPreferences _prefs;

  static const String _keyIsLoggedIn = 'is_logged_in';
  static const String _keyUsername = 'username';
  static const String _keyCartItems = 'cart_items';
  static const String _keyProfileImage = 'profile_image';
  static const String _keyRegUsername = 'reg_username';
  static const String _keyRegPassword = 'reg_password';

  Future<StorageService> init() async {
    _prefs = await SharedPreferences.getInstance();
    return this;
  }

  bool get isLoggedIn => _prefs.getBool(_keyIsLoggedIn) ?? false;
  String get username => _prefs.getString(_keyUsername) ?? '';

  Future<void> saveSession(String username) async {
    await _prefs.setBool(_keyIsLoggedIn, true);
    await _prefs.setString(_keyUsername, username);
  }

  Future<void> clearSession() async {
    await _prefs.setBool(_keyIsLoggedIn, false);
    await _prefs.remove(_keyUsername);
    await _prefs.remove(_keyCartItems);
    await _prefs.remove(_keyProfileImage);
  }

  List<String> getCartItems() {
    return _prefs.getStringList(_keyCartItems) ?? [];
  }

  Future<void> addToCart(String productId) async {
    final items = getCartItems();
    if (!items.contains(productId)) {
      items.add(productId);
      await _prefs.setStringList(_keyCartItems, items);
    }
  }

  Future<void> removeFromCart(String productId) async {
    final items = getCartItems();
    if (items.contains(productId)) {
      items.remove(productId);
      await _prefs.setStringList(_keyCartItems, items);
    }
  }

  bool isProductInCart(String productId) {
    return getCartItems().contains(productId);
  }

  String get profileImagePath => _prefs.getString(_keyProfileImage) ?? '';

  Future<void> saveProfileImagePath(String path) async {
    await _prefs.setString(_keyProfileImage, path);
  }

  Future<void> saveCredentials(String username, String password) async {
    await _prefs.setString(_keyRegUsername, username);
    await _prefs.setString(_keyRegPassword, password);
  }

  String get regUsername => _prefs.getString(_keyRegUsername) ?? '';
  String get regPassword => _prefs.getString(_keyRegPassword) ?? '';
}
