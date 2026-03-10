import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../../data/providers/api_provider.dart';
import '../../../routes/app_pages.dart';

class AuthController extends GetxController {
  final ApiProvider _apiProvider = ApiProvider();
  final storage = GetStorage();
  
  var isLoading = false.obs;
  var isPasswordVisible = false.obs;
  var rememberMe = false.obs;

  // Login Controllers
  final loginEmailController = TextEditingController();
  final loginPasswordController = TextEditingController();

  // Register Controllers
  final regNikController = TextEditingController();
  final regNamaController = TextEditingController();
  final regHpController = TextEditingController();
  final regEmailController = TextEditingController();
  final regPasswordController = TextEditingController();

  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  Future<void> login() async {
    if (loginEmailController.text.isEmpty || loginPasswordController.text.isEmpty) {
      Get.snackbar('Error', 'Email dan Password wajib diisi',
          backgroundColor: Colors.red, colorText: Colors.white);
      debugPrint('Login Error: Email atau Password kosong');
      return;
    }

    isLoading.value = true;
    try {
      final response = await _apiProvider.login(
        loginEmailController.text,
        loginPasswordController.text,
      );

      final result = jsonDecode(response.body);

      if (response.statusCode == 200 && result['success']) {
        final token = result['data']['access_token'];
        storage.write('token', token);
        
        // Get Profile to know user level
        final profileResponse = await _apiProvider.getProfile();
        final profileResult = jsonDecode(profileResponse.body);
        
        if (profileResponse.statusCode == 200) {
          storage.write('user', profileResult['data']);
          Get.offAllNamed(Routes.HOME);
        }
      } else {
        Get.snackbar('Login Gagal', result['message'] ?? 'Periksa kembali email dan password Anda',
            backgroundColor: Colors.red, colorText: Colors.white);
        debugPrint('Login Failed: ${result['message'] ?? 'Data tidak valid'}');
      }
    } catch (e) {
      Get.snackbar('Error', 'Terjadi kesalahan koneksi',
          backgroundColor: Colors.red, colorText: Colors.white);
      debugPrint('Login Connection Error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> register() async {
    if (regNamaController.text.isEmpty || 
        regEmailController.text.isEmpty || 
        regPasswordController.text.isEmpty || 
        regHpController.text.isEmpty) {
      Get.snackbar('Error', 'Harap lengkapi semua bidang',
          backgroundColor: Colors.red, colorText: Colors.white);
      debugPrint('Register Error: Field ada yang kosong');
      return;
    }

    isLoading.value = true;
    try {
      final data = {
        'nama': regNamaController.text,
        'email': regEmailController.text,
        'password': regPasswordController.text,
        'hp': regHpController.text,
        'nik': regNikController.text,
      };

      final response = await _apiProvider.register(data);
      final result = jsonDecode(response.body);

      if (response.statusCode == 201 && result['success']) {
        Get.snackbar('Sukses', 'Pendaftaran berhasil, silakan masuk',
            backgroundColor: Colors.green, colorText: Colors.white);
        debugPrint('Register Success: ${result['message']}');
        Get.back();
      } else {
        Get.snackbar('Registrasi Gagal', result['message'] ?? 'Data tidak valid',
            backgroundColor: Colors.red, colorText: Colors.white);
        debugPrint('Register Failed: ${result['message'] ?? 'Data tidak valid'}');
      }
    } catch (e) {
      Get.snackbar('Error', 'Terjadi kesalahan koneksi',
          backgroundColor: Colors.red, colorText: Colors.white);
      debugPrint('Register Connection Error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    loginEmailController.dispose();
    loginPasswordController.dispose();
    regNikController.dispose();
    regNamaController.dispose();
    regHpController.dispose();
    regEmailController.dispose();
    regPasswordController.dispose();
    super.onClose();
  }
}
