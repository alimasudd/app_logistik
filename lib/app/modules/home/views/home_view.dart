import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/home_controller.dart';
import '../../user/views/user_view.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FE),
      appBar: AppBar(
        title: Obx(() {
          String title = 'Logistik App';
          switch (controller.selectedIndex.value) {
            case 0: title = 'Dashboard'; break;
            case 1: title = 'Ganti Password'; break;
            case 2: title = 'Karyawan'; break;
            case 3: title = 'Shipper'; break;
            case 4: title = 'Consignee'; break;
            case 5: title = 'Manajemen User'; break;
            case 6: title = 'Jenis Order'; break;
            case 7: title = 'Sub Order'; break;
            case 8: title = 'Condition'; break;
            case 9: title = 'Kategori Kas'; break;
            case 10: title = 'Rekening'; break;
            case 11: title = 'Tanda Tangan'; break;
            case 12: title = 'Cap'; break;
            case 13: title = 'Tambah Order'; break;
            case 14: title = 'Semua Order'; break;
            case 15: title = 'Jatuh Tempo'; break;
            case 16: title = 'Periode'; break;
            case 17: title = 'List Order'; break;
            case 20: title = 'Kas Masuk'; break;
            case 21: title = 'Kas Keluar'; break;
            case 22: title = 'Kas Mutasi'; break;
            case 23: title = 'Kas Keluar - Bulan'; break;
            case 24: title = 'Beban Umum'; break;
            case 25: title = 'Piutang Pribadi'; break;
            case 26: title = 'Piutang Shipper'; break;
            case 27: title = 'Piutang Lunas'; break;
            case 28: title = 'Laporan Profit'; break;
            case 29: title = 'Laporan Masuk'; break;
            case 30: title = 'Laporan Piutang'; break;
            case 19: title = 'Pengaturan'; break;
          }
          return Text(
            title,
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          );
        }),
        backgroundColor: const Color(0xFF1E3A8A),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded),
            onPressed: () {},
          ),
          const SizedBox(width: 8),
        ],
      ),
      drawer: _buildSidebar(),
      body: Obx(() {
        switch (controller.selectedIndex.value) {
          case 0:
            return _buildDashboardContent();
          case 5:
            return const UserView();
          default:
            return _buildPlaceholder(controller.selectedIndex.value);
        }
      }),
    );
  }

  Widget _buildSidebar() {
    return Drawer(
      backgroundColor: const Color(0xFF1F2937), // Dark Sidebar
      child: Column(
        children: [
          _buildSidebarHeader(),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              'MAIN NAVIGATION',
              style: TextStyle(color: Colors.grey, fontSize: 11, fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _buildSidebarItem(0, Icons.speed_rounded, 'Dashboard', trailing: _buildHomeBadge()),
                _buildExpansionTile(
                  icon: Icons.book_rounded,
                  title: 'Pengguna',
                  items: [
                    _buildSubItem(1, 'Ganti Password'),
                    _buildSubItem(2, 'Karyawan'),
                    _buildSubItem(3, 'Shipper'),
                    _buildSubItem(4, 'Consignee'),
                    _buildSubItem(5, 'Semua'),
                  ],
                ),
                _buildExpansionTile(
                  icon: Icons.storage_rounded,
                  title: 'Master Data',
                  items: [
                    _buildSubItem(6, 'Jenis Order'),
                    _buildSubItem(7, 'Sub Order'),
                    _buildSubItem(8, 'Condition'),
                    _buildSubItem(9, 'Kategori Kas'),
                    _buildSubItem(10, 'Rekening'),
                    _buildSubItem(11, 'Tanda Tangan'),
                    _buildSubItem(12, 'Cap'),
                  ],
                ),
                _buildExpansionTile(
                  icon: Icons.assignment_rounded,
                  title: 'Order',
                  items: [
                    _buildSubItem(13, 'Tambah'),
                    _buildSubItem(14, 'Semua'),
                    _buildSubItem(15, 'Jatuh Tempo'),
                    _buildSubItem(16, 'Periode'),
                    _buildSubItem(17, 'List Order'),
                  ],
                ),
                _buildExpansionTile(
                  icon: Icons.payments_outlined,
                  title: 'Keuangan',
                  items: [
                    _buildNestedExpansionTile(
                      icon: Icons.donut_large_rounded,
                      title: 'Arus Kas',
                      items: [
                        _buildSubItem(20, 'Kas Masuk', leftPadding: 64),
                        _buildSubItem(21, 'Kas Keluar', leftPadding: 64),
                        _buildSubItem(22, 'Kas Mutasi', leftPadding: 64),
                        _buildSubItem(23, 'Kas Keluar - Bulan', leftPadding: 64),
                      ],
                    ),
                    _buildNestedExpansionTile(
                      icon: Icons.description_outlined,
                      title: 'Beban Usaha',
                      items: [
                        _buildSubItem(24, 'Beban Umum', leftPadding: 64),
                      ],
                    ),
                    _buildNestedExpansionTile(
                      icon: Icons.attach_money_rounded,
                      title: 'Piutang',
                      items: [
                        _buildSubItem(25, 'Pribadi', leftPadding: 64),
                        _buildSubItem(26, 'Shipper', leftPadding: 64),
                        _buildSubItem(27, 'Lunas', leftPadding: 64),
                      ],
                    ),
                    _buildNestedExpansionTile(
                      icon: Icons.payments_outlined,
                      title: 'Laporan',
                      items: [
                        _buildSubItem(28, 'Profit', leftPadding: 64),
                        _buildSubItem(29, 'Masuk', leftPadding: 64),
                        _buildSubItem(30, 'Piutang', leftPadding: 64),
                      ],
                    ),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Text(
                    'PENGATURAN',
                    style: TextStyle(color: Colors.grey, fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
                _buildSidebarItem(19, Icons.settings_rounded, 'Pengaturan'),
                ListTile(
                  leading: const Icon(Icons.logout_rounded, color: Colors.redAccent),
                  title: Text(
                    'Log Out',
                    style: GoogleFonts.poppins(color: Colors.redAccent, fontSize: 14),
                  ),
                  onTap: () => controller.logout(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebarHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 60, 16, 20),
      color: const Color(0xFF111827),
      child: Row(
        children: [
          CircleAvatar(
            radius: 25,
            backgroundColor: Colors.white24,
            child: Icon(
              controller.userLevel.value == 1 ? Icons.admin_panel_settings : Icons.person,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Obx(() => Text(
                  controller.userName.value,
                  style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                  overflow: TextOverflow.ellipsis,
                )),
                Obx(() => Text(
                  controller.userEmail.value,
                  style: GoogleFonts.poppins(color: Colors.grey, fontSize: 11),
                  overflow: TextOverflow.ellipsis,
                )),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebarItem(int index, IconData icon, String title, {Widget? trailing}) {
    return Obx(() {
      final isSelected = controller.selectedIndex.value == index;
      return ListTile(
        leading: Icon(icon, color: isSelected ? Colors.white : Colors.grey[400], size: 22),
        title: Text(
          title,
          style: GoogleFonts.poppins(
            color: isSelected ? Colors.white : Colors.grey[300],
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
        trailing: trailing,
        tileColor: isSelected ? Colors.white.withOpacity(0.05) : null,
        onTap: () {
          controller.changeIndex(index);
          Get.back();
        },
      );
    });
  }

  Widget _buildHomeBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFF0284C7),
        borderRadius: BorderRadius.circular(4),
      ),
      child: const Text('home', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildExpansionTile({required IconData icon, required String title, required List<Widget> items, Color? titleColor}) {
    return Theme(
      data: ThemeData(dividerColor: Colors.transparent),
      child: ExpansionTile(
        leading: Icon(icon, color: Colors.grey[400], size: 22),
        title: Text(
          title,
          style: GoogleFonts.poppins(color: titleColor ?? Colors.grey[300], fontSize: 14),
        ),
        iconColor: Colors.white,
        collapsedIconColor: Colors.grey,
        children: items,
      ),
    );
  }

  Widget _buildNestedExpansionTile({required IconData icon, required String title, required List<Widget> items}) {
    return Theme(
      data: ThemeData(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.only(left: 16, right: 16),
        leading: Icon(icon, color: Colors.grey[400], size: 20),
        title: Text(
          title,
          style: GoogleFonts.poppins(color: Colors.grey[400], fontSize: 13),
        ),
        trailing: Icon(Icons.chevron_left_rounded, size: 16, color: Colors.grey[600]), // Custom trailing as per image
        iconColor: Colors.white,
        collapsedIconColor: Colors.grey,
        children: items,
      ),
    );
  }

  Widget _buildSubItem(int index, String title, {double leftPadding = 48}) {
    return Obx(() {
      final isSelected = controller.selectedIndex.value == index;
      return ListTile(
        contentPadding: EdgeInsets.only(left: leftPadding),
        leading: Icon(
          Icons.radio_button_unchecked_rounded,
          size: 14,
          color: isSelected ? const Color(0xFF0284C7) : Colors.grey[600],
        ),
        title: Text(
          title,
          style: GoogleFonts.poppins(
            color: isSelected ? Colors.white : Colors.grey[400],
            fontSize: 13,
          ),
        ),
        onTap: () {
          controller.changeIndex(index);
          Get.back();
        },
      );
    });
  }

  Widget _buildDashboardContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Dashboard',
                    style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold, color: const Color(0xFF1F2937)),
                  ),
                  Text(
                    'Control panel',
                    style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
              Row(
                children: [
                  const Icon(Icons.home, size: 14, color: Colors.grey),
                  const SizedBox(width: 4),
                  const Icon(Icons.chevron_right, size: 14, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text('Dashboard', style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          
          // Row 1
          _buildStatsRow([
            _buildStatCard(
              title: 'Pengeluaran Bulan Ini',
              content: 'Harian : Rp. 0,-\nBulanan : Rp. 0,-\nKeluar Kantor',
              color: const Color(0xFF00C0EF),
              icon: Icons.shopping_basket_outlined,
            ),
            _buildStatCard(
              title: 'Pemasukan Bulan Ini',
              content: 'Harian : Rp. 0,-\nBulanan : Rp. 0,-\nMasuk Kantor',
              color: const Color(0xFF00A65A),
              icon: Icons.bar_chart_rounded,
            ),
            _buildStatCard(
              title: 'Jumlah Order Bulan Ini',
              content: 'Order Muatan : 0 Muatan\nOrder Bongkar : 0 Bongkaran\nJumlah Order : 0 Order',
              color: const Color(0xFFF39C12),
              icon: Icons.local_shipping_outlined,
            ),
            _buildStatCard(
              title: 'Total Piutang',
              content: 'Shipper : Rp. 10.750.000,-\nTotal : Rp. 14.200.000,-',
              color: const Color(0xFFDD4B39),
              icon: Icons.money_off_rounded,
            ),
          ]),
          
          const SizedBox(height: 16),
          
          // Row 2
          _buildStatsRow([
            _buildStatCard(
              title: 'Profit (Bulan Ini)',
              content: 'Rp. 0,-\nProfit (Bulan Ini)',
              color: const Color(0xFF222D32),
              icon: Icons.shopping_basket_outlined,
            ),
            _buildStatCard(
              title: 'Masuk Order Bulan Ini',
              content: 'Masuk : Rp. 0,-\nPemasukan Order',
              color: const Color(0xFF0073B7),
              icon: Icons.info_outline,
            ),
            _buildStatCard(
              title: 'Piutang Bulan Ini',
              content: 'Bulan Ini : Rp. 0,-\nPiutang Bulan Ini : Rp. 0,-',
              color: const Color(0xFF605CA8),
              icon: Icons.shopping_basket_outlined,
            ),
            _buildStatCard(
              title: 'Setoran',
              content: 'Rp. 0,-\nSetoran ${controller.userName.value}',
              color: const Color(0xFFF5F5F5),
              textColor: Colors.black87,
              icon: Icons.pie_chart_outline_rounded,
              isWhite: true,
            ),
          ]),
        ],
      ),
    );
  }

  Widget _buildStatsRow(List<Widget> cards) {
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth > 900) {
        return Row(
          children: cards.map((c) => Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: c))).toList(),
        );
      } else if (constraints.maxWidth > 600) {
        return Column(
          children: [
            Row(children: [Expanded(child: cards[0]), const SizedBox(width: 8), Expanded(child: cards[1])]),
            const SizedBox(height: 8),
            Row(children: [Expanded(child: cards[2]), const SizedBox(width: 8), Expanded(child: cards[3])]),
          ],
        );
      } else {
        return Column(
          children: cards.map((c) => Padding(padding: const EdgeInsets.only(bottom: 8), child: c)).toList(),
        );
      }
    });
  }

  Widget _buildStatCard({
    required String title,
    required String content,
    required Color color,
    required IconData icon,
    Color textColor = Colors.white,
    bool isWhite = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        content.split('\n')[0],
                        style: GoogleFonts.poppins(color: textColor, fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        content.substring(content.indexOf('\n') + 1),
                        style: GoogleFonts.poppins(color: textColor.withOpacity(0.8), fontSize: 11),
                      ),
                    ],
                  ),
                ),
                Icon(icon, size: 48, color: isWhite ? Colors.grey[300] : Colors.black12),
              ],
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 4),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.1),
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(4)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(color: textColor.withOpacity(0.9), fontSize: 10, fontWeight: FontWeight.w600),
                ),
                const SizedBox(width: 4),
                Icon(Icons.arrow_circle_right_outlined, size: 12, color: textColor.withOpacity(0.9)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholder(int index) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.engineering_rounded, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            'Halaman Menu $index',
            style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey),
          ),
          const SizedBox(height: 8),
          Text(
            'Sedang dalam pengembangan',
            style: GoogleFonts.poppins(color: Colors.grey[400]),
          ),
        ],
      ),
    );
  }
}
