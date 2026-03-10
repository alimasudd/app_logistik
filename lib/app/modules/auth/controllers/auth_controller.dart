import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../data/providers/api_provider.dart';
import '../../../routes/app_pages.dart';

class AuthController extends GetxController {
  final ApiProvider _apiProvider = ApiProvider();
  
  var isLoading = false.obs;
  var isPasswordVisibleLogin = false.obs;
  var isPasswordVisibleRegister = false.obs;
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

  void togglePasswordVisibilityLogin() {
    isPasswordVisibleLogin.value = !isPasswordVisibleLogin.value;
  }

  void togglePasswordVisibilityRegister() {
    isPasswordVisibleRegister.value = !isPasswordVisibleRegister.value;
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
        
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', token);
        
        // Get Profile to know user level
        final profileResponse = await _apiProvider.getProfile();
        final profileResult = jsonDecode(profileResponse.body);
        
        if (profileResponse.statusCode == 200) {
          final userData = profileResult['data'];
          await prefs.setString('user', jsonEncode(userData));
          
          if (rememberMe.value) {
            await prefs.setString('remember_email', loginEmailController.text);
          } else {
            await prefs.remove('remember_email');
          }
          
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

      if (response.statusCode == 201 || response.statusCode == 200) {
        // Unfocus untuk menghindari error 'TextEditingController used after disposed'
        FocusManager.instance.primaryFocus?.unfocus();
        
        // Beri jeda sangat singkat agar UI tenang sebelum pindah page
        await Future.delayed(const Duration(milliseconds: 100));

        Get.offAllNamed(Routes.LOGIN); // Arahkan ke login dan hapus stack sebelumnya
        Get.snackbar('Sukses', 'Pendaftaran berhasil, silakan masuk',
            backgroundColor: Colors.green, colorText: Colors.white,
            duration: const Duration(seconds: 4));
        debugPrint('Register Success');
      } else {
        String errorMessage = result['message'] ?? 'Data tidak valid';
        
        // Parsing error detail dari Laravel (key 'data')
        if (result['data'] != null && result['data'] is Map) {
          Map<String, dynamic> errors = result['data'];
          List<String> errorList = [];
          errors.forEach((key, value) {
            if (value is List) {
              errorList.add(value.join(', '));
            } else {
              errorList.add(value.toString());
            }
          });
          if (errorList.isNotEmpty) {
            errorMessage = errorList.join('\n');
          }
        }

        Get.snackbar('Registrasi Gagal', errorMessage,
            backgroundColor: Colors.red, colorText: Colors.white,
            duration: const Duration(seconds: 5));
        debugPrint('Register Failed: ${response.body}');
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
  void onInit() {
    super.onInit();
    _loadRememberedEmail();
  }

  void _loadRememberedEmail() async {
    final prefs = await SharedPreferences.getInstance();
    String? rememberedEmail = prefs.getString('remember_email');
    if (rememberedEmail != null) {
      loginEmailController.text = rememberedEmail;
      rememberMe.value = true;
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
