import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../services/storage_service.dart';
import '../services/notification_service.dart';

class AuthController extends GetxController {
  final StorageService _storageService = Get.find<StorageService>();
  final NotificationService _notificationService = Get.find<NotificationService>();

  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  final regUsernameController = TextEditingController();
  final regPasswordController = TextEditingController();
  final regConfirmPasswordController = TextEditingController();

  final RxBool isLoading = false.obs;
  final RxBool isPasswordVisible = false.obs;
  final RxBool isRegPasswordVisible = false.obs;
  final RxBool isRegConfirmPasswordVisible = false.obs;

  @override
  void onInit() {
    super.onInit();
    if (_storageService.isLoggedIn) {
      usernameController.text = _storageService.username;
    }
  }

  @override
  void onClose() {
    usernameController.dispose();
    passwordController.dispose();
    regUsernameController.dispose();
    regPasswordController.dispose();
    regConfirmPasswordController.dispose();
    super.onClose();
  }

  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  void toggleRegPasswordVisibility() {
    isRegPasswordVisible.value = !isRegPasswordVisible.value;
  }

  void toggleRegConfirmPasswordVisibility() {
    isRegConfirmPasswordVisible.value = !isRegConfirmPasswordVisible.value;
  }

  bool checkLoginBypass() {
    return _storageService.isLoggedIn;
  }

  Future<void> login() async {
    final username = usernameController.text.trim();
    final password = passwordController.text.trim();

    if (username.isEmpty) {
      Get.snackbar(
        'validasi elrorrrrrr',
        'username gabisa kosong lah',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent.withAlpha(230),
        colorText: Colors.white,
      );
      return;
    }

    if (password.isEmpty || password.length < 4) {
      Get.snackbar(
        'validasi elrorrr',
        'minimal 4 hurup lah',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent.withAlpha(230),
        colorText: Colors.white,
      );
      return;
    }

    isLoading.value = true;
    await Future.delayed(const Duration(milliseconds: 800));

    try {
      final regUser = _storageService.regUsername;
      final regPass = _storageService.regPassword;

      bool isValid = false;
      if (regUser.isNotEmpty) {
        isValid = (username == regUser && password == regPass);
      } else {
        isValid = (username == 'admin' && password == 'admin');
      }

      if (isValid) {
        await _storageService.saveSession(username);
        passwordController.clear();
        await _notificationService.showNotification(
          id: 101,
          title: 'Login berhasilll',
          body: 'Welcome to waroengsss, $username!',
        );
        Get.offAllNamed('/dashboard');
      } else {
        Get.snackbar(
          'Login gagal',
          'salah username atauu password',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.redAccent.withAlpha(230),
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Login gagal',
        'pokomnya ada error: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> register() async {
    final username = regUsernameController.text.trim();
    final password = regPasswordController.text.trim();
    final confirm = regConfirmPasswordController.text.trim();

    if (username.isEmpty) {
      Get.snackbar(
        'validasi eror',
        'username gbs kosong lah',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent.withAlpha(230),
        colorText: Colors.white,
      );
      return;
    }

    if (password.isEmpty || password.length < 4) {
      Get.snackbar(
        'validasi eror',
        'password minimal 4 hurup lah',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent.withAlpha(230),
        colorText: Colors.white,
      );
      return;
    }

    if (password != confirm) {
      Get.snackbar(
        'validasi eror',
        'Password nya salachh',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent.withAlpha(230),
        colorText: Colors.white,
      );
      return;
    }

    isLoading.value = true;
    await Future.delayed(const Duration(milliseconds: 800));

    try {
      await _storageService.saveCredentials(username, password);
      regUsernameController.clear();
      regPasswordController.clear();
      regConfirmPasswordController.clear();

      await _notificationService.showNotification(
        id: 103,
        title: 'mantap brek bisa register',
        body: 'akiun sudah dibuat dgn nama $username!',
      );

      Get.snackbar(
        'regois berhasillll',
        'regis berhasil, lgojin dulu.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.indigo,
        colorText: Colors.white,
      );
      Get.offNamed('/login');
    } catch (e) {
      Get.snackbar(
        'regis gagal',
        'ada error: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    isLoading.value = true;
    try {
      final username = _storageService.username;
      await _storageService.clearSession();
      await _notificationService.showNotification(
        id: 102,
        title: 'logot ot',
        body: 'babay $username, kamu jelek!',
      );
      Get.offAllNamed('/login');
    } catch (e) {
      Get.snackbar(
        'Logout gagal',
        'gabisa di clear: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }
}
