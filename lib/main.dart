import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app/routes/app_pages.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Check session
  final prefs = await SharedPreferences.getInstance();
  final token = prefs.getString('token');
  
  // Set initial route based on session
  String initialRoute = token != null ? Routes.HOME : AppPages.INITIAL;

  runApp(
    GetMaterialApp(
      title: "Logistik App",
      debugShowCheckedModeBanner: false,
      initialRoute: initialRoute,
      getPages: AppPages.routes,
      theme: ThemeData(
        useMaterial3: true,
        primaryColor: const Color(0xFF1E3A8A),
      ),
    ),
  );
}
