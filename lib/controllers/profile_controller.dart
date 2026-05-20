import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../services/storage_service.dart';
import '../services/notification_service.dart';

class ProfileController extends GetxController {
  final StorageService _storageService = Get.find<StorageService>();
  final NotificationService _notificationService = Get.find<NotificationService>();

  final String studentName = 'Athallah Joyoningrat';
  final String studentNim = '123230230';

  String get username => _storageService.username;

  final RxString profileImagePath = ''.obs;

  final ImagePicker _picker = ImagePicker();

  @override
  void onInit() {
    super.onInit();
    profileImagePath.value = _storageService.profileImagePath;
  }

  Future<void> pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 500,
        maxHeight: 500,
        imageQuality: 85,
      );

      if (image != null) {
        profileImagePath.value = image.path;
        await _storageService.saveProfileImagePath(image.path);

        await _notificationService.showNotification(
          id: 301,
          title: 'Profile Updated',
          body: 'gambar profil dirubah!',
        );

        Get.snackbar(
          'Success',
          'profil dirubah!',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'gabisa ambil gambar: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    }
  }

  Future<void> clearProfileImage() async {
    profileImagePath.value = '';
    await _storageService.saveProfileImagePath('');
  }
}
