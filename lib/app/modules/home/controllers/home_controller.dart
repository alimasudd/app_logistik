import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../data/providers/confirm_dialog.dart';
import '../../../routes/app_pages.dart';

class HomeController extends GetxController {
  var selectedIndex = 0.obs;
  var userName = 'User'.obs;
  var userEmail = ''.obs;
  var userLevel = 0.obs;

  @override
  void onInit() {
    super.onInit();
    _loadUserProfile();
  }

  void _loadUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString('user');
    if (userJson != null) {
      final user = jsonDecode(userJson);
      userName.value = user['nama'] ?? 'User';
      userEmail.value = user['email'] ?? '';
      userLevel.value = user['level_id'] ?? 0;
    }
  }

  void changeIndex(int index) {
    selectedIndex.value = index;
  }

  void logout() {
    ConfirmDialog.show(
      title: 'Konfirmasi Log Out',
      message: 'Apakah Anda yakin ingin keluar dari aplikasi?',
      confirmText: 'Ya, Keluar',
      confirmColor: Colors.red,
      icon: Icons.logout_rounded,
      onConfirm: () async {
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove('token');
        await prefs.remove('user');
        debugPrint('Logout Success: Session Cleared');
        Get.offAllNamed(Routes.LOGIN);
      },
    );
  }
}
