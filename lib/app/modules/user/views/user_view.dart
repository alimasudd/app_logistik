import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/user_controller.dart';
import '../../../data/models/user_model.dart';

class UserView extends GetView<UserController> {
  const UserView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      // AppBar removed as requested
      body: Column(
        children: [
          _buildSearchBar(),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }
              if (controller.users.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.person_off_outlined, size: 64, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      Text('Tidak ada data user', style: GoogleFonts.poppins(color: Colors.grey)),
                    ],
                  ),
                );
              }
              return ListView.builder(
                controller: controller.scrollController, // Attach scroll controller
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemCount: controller.users.length + 1, // Add one for loading indicator
                itemBuilder: (context, index) {
                  if (index == controller.users.length) {
                    return Obx(() => controller.isMoreLoading.value
                        ? const Padding(
                            padding: EdgeInsets.all(16.0),
                            child: Center(child: CircularProgressIndicator()),
                          )
                        : const SizedBox(height: 80)); // Bottom padding
                  }
                  return _buildUserCard(controller.users[index]);
                },
              );
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showFormDialog(),
        backgroundColor: const Color(0xFF1E3A8A), // Base App Color
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(30),
        ),
        child: TextField(
          decoration: InputDecoration(
            hintText: 'Cari berdasarkan nama atau email...',
            hintStyle: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[600]),
            prefixIcon: const Icon(Icons.search, color: Colors.grey),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 12),
          ),
        ),
      ),
    );
  }

  Widget _buildUserCard(UserModel user) {
    String initial = user.nama != null && user.nama!.isNotEmpty ? user.nama![0].toUpperCase() : '?';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: const Color(0xFFE3F2FD),
              child: Text(
                initial,
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1E88E5),
                  fontSize: 18,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.nama ?? '-',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.black87),
                  ),
                  Text(
                    user.email ?? '-',
                    style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.phone_outlined, size: 14, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(
                        user.hp ?? '-',
                        style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.orange, size: 20),
                  onPressed: () {
                    controller.setFormForEdit(user);
                    _showFormDialog(user: user);
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                  onPressed: () => controller.deleteUser(user.id!),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showFormDialog({UserModel? user}) {
    final isEdit = user != null;
    if (!isEdit) controller.clearForm();

    Get.bottomSheet(
      Container(
        margin: EdgeInsets.only(top: Get.statusBarHeight + 10), // Ensure it starts below status bar
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isEdit ? 'Edit User' : 'Tambah User',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Get.back(),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildLabel('Nik :'),
                    _buildInput(controller.nikController),
                    const SizedBox(height: 16),
                    _buildLabel('Nama :'),
                    _buildInput(controller.namaController, hint: isEdit ? null : 'Silahkan mengisi nama User ...'),
                    const SizedBox(height: 16),
                    _buildLabel('Level_id :'),
                    Obx(() {
                      // Safety check: Ensure current selectedLevel exists in levelOptions
                      bool exists = controller.levelOptions.any((opt) => opt['id'] == controller.selectedLevel.value);
                      if (!exists) {
                        // If value 0 or not found, default to a valid ID (e.g., 5) to prevent crash
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          controller.selectedLevel.value = 5;
                        });
                      }
                      
                      return _buildDropdown<int>(
                        value: exists ? controller.selectedLevel.value : 5,
                        items: controller.levelOptions.map((opt) {
                          return DropdownMenuItem<int>(
                            value: opt['id'],
                            child: Text(opt['name'], style: GoogleFonts.poppins(fontSize: 14)),
                          );
                        }).toList(),
                        onChanged: (val) => controller.selectedLevel.value = val!,
                      );
                    }),
                    const SizedBox(height: 16),
                    _buildLabel('Email :'),
                    _buildInput(controller.emailController, hint: 'user@gmail.com'),
                    const SizedBox(height: 16),
                    _buildLabel(isEdit ? 'Password (Kosongkan jika tidak ganti) :' : 'Password :'),
                    _buildInput(controller.passwordController, obscure: true, hint: '********'),
                    const SizedBox(height: 16),
                    _buildLabel('Status_aktif :'),
                    Obx(() => _buildDropdown<int>(
                          value: controller.selectedStatus.value,
                          items: controller.statusOptions.map((opt) {
                            return DropdownMenuItem<int>(
                              value: opt['id'],
                              child: Text(opt['name'], style: GoogleFonts.poppins(fontSize: 14)),
                            );
                          }).toList(),
                          onChanged: (val) => controller.selectedStatus.value = val!,
                        )),
                    const SizedBox(height: 16),
                    _buildLabel('Hp :'),
                    _buildInput(controller.hpController, hint: '000'),
                    const SizedBox(height: 16),
                    _buildLabel('Ktp :'),
                    _buildInput(controller.ktpController),
                    const SizedBox(height: 32),
                    Row(
                      children: [
                        Expanded(
                          child: TextButton(
                            onPressed: () => Get.back(),
                            child: Text(
                              'Batal',
                              style: GoogleFonts.poppins(color: Colors.grey[600], fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          flex: 2,
                          child: Obx(() => ElevatedButton(
                            onPressed: controller.isFormLoading.value 
                                ? null 
                                : () => isEdit ? controller.editUser(user!.id!) : controller.addUser(),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1E3A8A), // Base App Color
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            child: controller.isFormLoading.value
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                  )
                                : Text(
                                    'SIMPAN',
                                    style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16),
                                  ),
                          )),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
      ignoreSafeArea: false,
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.grey[800]),
      ),
    );
  }

  Widget _buildInput(TextEditingController ctrl, {bool obscure = false, String? hint}) {
    return TextField(
      controller: ctrl,
      obscureText: obscure,
      style: GoogleFonts.poppins(fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.poppins(fontSize: 13, color: Colors.grey[400]),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        fillColor: const Color(0xFFEDF2F7),
        filled: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _buildDropdown<T>({required T value, required List<DropdownMenuItem<T>> items, required ValueChanged<T?> onChanged}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }
}
