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
      backgroundColor: const Color(0xFFF4F7FE),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 16),
            _buildTableCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Master Data User',
          style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF1F2937)),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            const Icon(Icons.home, size: 14, color: Colors.grey),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right, size: 14, color: Colors.grey),
            const SizedBox(width: 4),
            Text('Tables User', style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey)),
          ],
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: () => _showFormDialog(),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF337AB7),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          ),
          child: const Text('Tambah'),
        ),
      ],
    );
  }

  Widget _buildTableCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              'Master Data User',
              style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[700]),
            ),
          ),
          const Divider(height: 1),
          Obx(() {
            if (controller.isLoading.value) {
              return const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator()));
            }
            if (controller.users.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const Text('Tidak ada data'),
                      const SizedBox(height: 8),
                      TextButton(onPressed: () => controller.fetchUsers(), child: const Text('Refresh'))
                    ],
                  ),
                ),
              );
            }
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowHeight: 40,
                dataRowHeight: 50,
                headingTextStyle: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black87),
                dataTextStyle: GoogleFonts.poppins(fontSize: 12, color: Colors.black87),
                columns: const [
                  DataColumn(label: Text('No')),
                  DataColumn(label: Text('Nik')),
                  DataColumn(label: Text('Nama')),
                  DataColumn(label: Text('Level_id')),
                  DataColumn(label: Text('Email')),
                  DataColumn(label: Text('Status_aktif')),
                  DataColumn(label: Text('Hp')),
                  DataColumn(label: Text('Ktp')),
                  DataColumn(label: Text('Aksi')),
                ],
                rows: List.generate(controller.users.length, (index) {
                  final user = controller.users[index];
                  return DataRow(cells: [
                    DataCell(Text('${index + 1}')),
                    DataCell(Text(user.nik ?? '')),
                    DataCell(Text(user.nama ?? '')),
                    DataCell(Text(controller.getLevelName(user.levelId))),
                    DataCell(Text(user.email ?? '')),
                    DataCell(Text(controller.getStatusName(user.statusAktif))),
                    DataCell(Text(user.hp ?? '')),
                    DataCell(Text('Lihat', style: TextStyle(color: Colors.blue[700]))),
                    DataCell(Row(
                      children: [
                        _buildActionIcon(Icons.edit, Colors.grey[200]!, Colors.black87, () {
                          controller.setFormForEdit(user);
                          _showFormDialog(user: user);
                        }),
                        const SizedBox(width: 4),
                        _buildActionIcon(Icons.close, Colors.red[50]!, Colors.red, () {
                          controller.deleteUser(user.id!);
                        }),
                      ],
                    )),
                  ]);
                }),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildActionIcon(IconData icon, Color bg, Color iconColor, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Icon(icon, size: 14, color: iconColor),
      ),
    );
  }

  void _showFormDialog({UserModel? user}) {
    final isEdit = user != null;
    if (!isEdit) controller.clearForm();

    Get.dialog(
      Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        child: Container(
          width: 500,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDialogHeader(isEdit ? 'Edit' : 'Tambah User'),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildFieldLabel('Nik :'),
                      _buildTextField(controller.nikController),
                      const SizedBox(height: 12),
                      _buildFieldLabel('Nama :'),
                      _buildTextField(controller.namaController, hint: isEdit ? null : 'Silahkan mengisi nama User ...'),
                      const SizedBox(height: 12),
                      _buildFieldLabel('Level_id :'),
                      Obx(() => _buildDropdownField<int>(
                        value: controller.selectedLevel.value,
                        items: controller.levelOptions.map((opt) {
                          return DropdownMenuItem<int>(
                            value: opt['id'],
                            child: Text(opt['name'], style: const TextStyle(fontSize: 13)),
                          );
                        }).toList(),
                        onChanged: (val) => controller.selectedLevel.value = val!,
                      )),
                      const SizedBox(height: 12),
                      _buildFieldLabel('Email :'),
                      _buildTextField(controller.emailController, hint: 'Contoh: user@gmail.com'),
                      const SizedBox(height: 12),
                      _buildFieldLabel(isEdit ? 'Password (Kosongkan jika tidak ganti) :' : 'Password :'),
                      _buildTextField(controller.passwordController, obscure: true, hint: '........'),
                      const SizedBox(height: 12),
                      _buildFieldLabel('Status_aktif :'),
                      Obx(() => _buildDropdownField<int>(
                        value: controller.selectedStatus.value,
                        items: controller.statusOptions.map((opt) {
                          return DropdownMenuItem<int>(
                            value: opt['id'],
                            child: Text(opt['name'], style: const TextStyle(fontSize: 13)),
                          );
                        }).toList(),
                        onChanged: (val) => controller.selectedStatus.value = val!,
                      )),
                      const SizedBox(height: 12),
                      _buildFieldLabel('Hp :'),
                      _buildTextField(controller.hpController),
                      const SizedBox(height: 12),
                      _buildFieldLabel('Ktp :'),
                      _buildTextField(controller.ktpController),
                    ],
                  ),
                ),
              ),
              _buildDialogFooter(isEdit, user),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDialogHeader(String title) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: GoogleFonts.poppins(fontSize: 16, color: Colors.grey[700])),
          IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            icon: const Icon(Icons.close, size: 18, color: Colors.grey),
            onPressed: () => Get.back(),
          ),
        ],
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(label, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black87)),
    );
  }

  Widget _buildTextField(TextEditingController ctrl, {bool obscure = false, String? hint}) {
    return TextField(
      controller: ctrl,
      obscureText: obscure,
      style: const TextStyle(fontSize: 13),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey[400], fontSize: 13),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: BorderSide(color: Colors.grey[300]!)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: BorderSide(color: Colors.grey[300]!)),
        isDense: true,
      ),
    );
  }

  Widget _buildDropdownField<T>({required T value, required List<DropdownMenuItem<T>> items, required ValueChanged<T?> onChanged}) {
    return DropdownButtonFormField<T>(
      value: value,
      items: items,
      onChanged: onChanged,
      style: const TextStyle(fontSize: 13, color: Colors.black87),
      decoration: InputDecoration(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: BorderSide(color: Colors.grey[300]!)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: BorderSide(color: Colors.grey[300]!)),
        isDense: true,
      ),
    );
  }

  Widget _buildDialogFooter(bool isEdit, UserModel? user) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        border: Border(top: BorderSide(color: Colors.grey[200]!)),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(4)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          ElevatedButton(
            onPressed: () => Get.back(),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEEEEEE),
              foregroundColor: Colors.black87,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
            ),
            child: const Text('Close'),
          ),
          const SizedBox(width: 10),
          ElevatedButton(
            onPressed: () => isEdit ? controller.editUser(user!.id!) : controller.addUser(),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF337AB7),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
            ),
            child: const Text('Save changes'),
          ),
        ],
      ),
    );
  }
}
