import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../../routes/app_pages.dart';

class HomeController extends GetxController {
  final storage = GetStorage();
  
  var selectedIndex = 0.obs;
  var userName = 'User'.obs;
  var userEmail = ''.obs;
  var userLevel = 0.obs;

  @override
  void onInit() {
    super.onInit();
    _loadUserProfile();
  }

  void _loadUserProfile() {
    final user = storage.read('user');
    if (user != null) {
      userName.value = user['nama'] ?? 'User';
      userEmail.value = user['email'] ?? '';
      userLevel.value = user['level_id'] ?? 0;
    }
  }

  void changeIndex(int index) {
    selectedIndex.value = index;
  }

  void logout() {
    storage.remove('token');
    storage.remove('user');
    Get.offAllNamed(Routes.LOGIN);
  }
}
