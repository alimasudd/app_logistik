import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/user_model.dart';
import '../../../data/providers/api_provider.dart';
import '../../../data/providers/confirm_dialog.dart';

class UserController extends GetxController {
  final ApiProvider _apiProvider = ApiProvider();
  
  var users = <UserModel>[].obs;
  var isLoading = false.obs;
  var isMoreLoading = false.obs;
  var isFormLoading = false.obs; // Loader khusus untuk form CRUD
  var currentPage = 1;
  var lastPage = 1;
  final scrollController = ScrollController();

  // Form Controllers
  final nikController = TextEditingController();
  final namaController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final hpController = TextEditingController();
  final ktpController = TextEditingController();

  // Dropdown Values
  var selectedLevel = 5.obs; 
  var selectedStatus = 1.obs;
  var selectedJabatan = '-'.obs;

  // Level Options
  final List<Map<String, dynamic>> levelOptions = [
    {'id': 1, 'name': '1. Manager/Finance'},
    {'id': 2, 'name': '2. Operator Umum'},
    {'id': 3, 'name': '3. Consignee'},
    {'id': 4, 'name': '4. Shipper'},
    {'id': 5, 'name': '5. Supervisor'},
    {'id': 6, 'name': '6. Staf'},
    {'id': 7, 'name': '7. Operator Muatan'},
    {'id': 8, 'name': '8. Operator Bongkaran'},
  ];

  // Status Options
  final List<Map<String, dynamic>> statusOptions = [
    {'id': 1, 'name': 'Aktif'},
    {'id': 0, 'name': 'Tidak Aktif'},
  ];

  // Jabatan Options (Simplified based on image)
  final List<String> jabatanOptions = [
    '-',
    'Manager',
    'Finance',
    'Operator',
    'Supervisor',
    'Staf',
    'Driver',
  ];

  @override
  void onInit() {
    super.onInit();
    fetchUsers();
    scrollController.addListener(_scrollListener);
  }

  void _scrollListener() {
    if (scrollController.position.pixels == scrollController.position.maxScrollExtent) {
      if (currentPage < lastPage && !isMoreLoading.value) {
        loadMore();
      }
    }
  }

  Future<void> fetchUsers() async {
    isLoading.value = true;
    currentPage = 1;
    try {
      final result = await _apiProvider.getUsers(page: currentPage, perPage: 20);
      List<UserModel> fetchedUsers = result['users'];
      lastPage = result['last_page'];
      
      // Filter out users with level_id 0 if required by UI logic
      users.assignAll(fetchedUsers.where((u) => u.levelId != 0).toList());
      debugPrint('Fetch Users Success: ${users.length} items');
    } catch (e) {
      debugPrint('Fetch Users Error: $e');
      Get.snackbar('Error', 'Gagal mengambil data user',
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadMore() async {
    isMoreLoading.value = true;
    currentPage++;
    try {
      final result = await _apiProvider.getUsers(page: currentPage, perPage: 20);
      List<UserModel> fetchedUsers = result['users'];
      lastPage = result['last_page'];
      
      // Filter level_id 0 and add to list
      users.addAll(fetchedUsers.where((u) => u.levelId != 0).toList());
      debugPrint('Load More Success: Current items ${users.length}');
    } catch (e) {
      debugPrint('Load More Error: $e');
      currentPage--; // Revert page on error
    } finally {
      isMoreLoading.value = false;
    }
  }

  void clearForm() {
    nikController.clear();
    namaController.clear();
    emailController.clear();
    passwordController.clear();
    hpController.clear();
    ktpController.clear();
    selectedLevel.value = 5;
    selectedStatus.value = 1;
    selectedJabatan.value = '-';
  }

  Future<void> addUser() async {
    if (namaController.text.isEmpty || emailController.text.isEmpty || passwordController.text.isEmpty) {
      Get.snackbar('Error', 'Nama, Email, dan Password wajib diisi',
          backgroundColor: Colors.red, colorText: Colors.white);
      return;
    }

    isFormLoading.value = true;
    try {
      final data = {
        'nik': nikController.text,
        'nama': namaController.text,
        'email': emailController.text,
        'password': passwordController.text,
        'hp': hpController.text,
        'level_id': selectedLevel.value,
        'status_aktif': selectedStatus.value,
        'jabatan': selectedJabatan.value,
        'ktp': ktpController.text,
      };

      final response = await _apiProvider.createUser(data);
      final result = jsonDecode(response.body);

      if (response.statusCode == 201 || response.statusCode == 200) {
        if (Get.isBottomSheetOpen ?? false) Get.back(); // Tutup bottomsheet jika terbuka
        fetchUsers();
        Get.snackbar('Sukses', 'User berhasil ditambahkan',
            backgroundColor: Colors.green, colorText: Colors.white);
        debugPrint('Add User Success');
      } else {
        String errorMessage = result['message'] ?? 'Gagal menambah user';
        
        // Cek jika ada detail error validasi dari Laravel (dalam key 'data')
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

        Get.snackbar('Gagal', errorMessage,
            backgroundColor: Colors.red, colorText: Colors.white,
            duration: const Duration(seconds: 4));
        debugPrint('Add User Failed: ${response.body}');
      }
    } catch (e) {
      Get.snackbar('Error', 'Terjadi kesalahan sistem',
          backgroundColor: Colors.red, colorText: Colors.white);
      debugPrint('Add User Error: $e');
    } finally {
      isFormLoading.value = false;
    }
  }

  Future<void> editUser(int id) async {
    if (namaController.text.isEmpty || emailController.text.isEmpty) {
       Get.snackbar('Error', 'Nama dan Email wajib diisi',
          backgroundColor: Colors.red, colorText: Colors.white);
       return;
    }

    isFormLoading.value = true;
    try {
      final data = {
        'nik': nikController.text,
        'nama': namaController.text,
        'email': emailController.text,
        'hp': hpController.text,
        'level_id': selectedLevel.value,
        'status_aktif': selectedStatus.value,
        'jabatan': selectedJabatan.value,
        'ktp': ktpController.text,
      };

      if (passwordController.text.isNotEmpty) {
        data['password'] = passwordController.text;
      }

      final response = await _apiProvider.updateUser(id, data);
      final result = jsonDecode(response.body);

      if (response.statusCode == 200) {
        if (Get.isBottomSheetOpen ?? false) Get.back(); // Tutup bottomsheet jika terbuka
        fetchUsers();
        Get.snackbar('Sukses', 'Data user berhasil diperbarui',
            backgroundColor: Colors.green, colorText: Colors.white);
        debugPrint('Edit User Success');
      } else {
        String errorMessage = result['message'] ?? 'Gagal memperbarui user';
        
        // Cek jika ada detail error validasi dari Laravel (dalam key 'data')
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

        Get.snackbar('Gagal', errorMessage,
            backgroundColor: Colors.red, colorText: Colors.white,
            duration: const Duration(seconds: 4));
        debugPrint('Edit User Failed: ${response.body}');
      }
    } catch (e) {
      Get.snackbar('Error', 'Terjadi kesalahan sistem',
          backgroundColor: Colors.red, colorText: Colors.white);
      debugPrint('Edit User Error: $e');
    } finally {
      isFormLoading.value = false;
    }
  }

  Future<void> deleteUser(int id) async {
    ConfirmDialog.show(
      title: 'Konfirmasi Hapus',
      message: 'Apakah Anda yakin ingin menghapus user ini?',
      icon: Icons.warning_amber_rounded,
      onConfirm: () async {
        isLoading.value = true;
        try {
          final response = await _apiProvider.deleteUser(id);
          if (response.statusCode == 200 || response.statusCode == 204) {
            fetchUsers();
            Get.snackbar('Sukses', 'User berhasil dihapus',
                backgroundColor: Colors.green, colorText: Colors.white);
            debugPrint('Delete User Success');
          } else {
            Get.snackbar('Gagal', 'Gagal menghapus user',
                backgroundColor: Colors.red, colorText: Colors.white);
            debugPrint('Delete User Failed: ${response.body}');
          }
        } catch (e) {
          Get.snackbar('Error', 'Terjadi kesalahan sistem',
              backgroundColor: Colors.red, colorText: Colors.white);
          debugPrint('Delete User Error: $e');
        } finally {
          isLoading.value = false;
        }
      },
    );
  }

  void setFormForEdit(UserModel user) {
    nikController.text = user.nik ?? '';
    namaController.text = user.nama ?? '';
    emailController.text = user.email ?? '';
    hpController.text = user.hp ?? '';
    ktpController.text = user.ktp ?? '';
    
    // Ensure selectedLevel is one of the valid options (1-8), default to 5 if 0 or null
    if (user.levelId == null || user.levelId == 0) {
      selectedLevel.value = 5;
    } else {
      selectedLevel.value = user.levelId!;
    }
    
    selectedStatus.value = user.statusAktif ?? 1;
    passwordController.clear();
  }

  String getLevelName(int? id) {
    final level = levelOptions.firstWhere((element) => element['id'] == id, orElse: () => {'name': id?.toString() ?? '-'});
    return level['name'];
  }

  String getStatusName(int? id) {
    return id == 1 ? 'Aktif' : 'Tidak Aktif';
  }

  @override
  void onClose() {
    scrollController.dispose();
    nikController.dispose();
    namaController.dispose();
    emailController.dispose();
    passwordController.dispose();
    hpController.dispose();
    ktpController.dispose();
    super.onClose();
  }
}
