import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'app/pages/login_page.dart';
import 'app/pages/cuti_page.dart';
import 'app/services/auth_service.dart';
import 'routes/app_routes.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();

  final authService = Get.put(AuthService());
  await authService.loadAuthData();

  runApp(MyApp(initialRoute: authService.isLoggedIn ? AppRoutes.CUTI : AppRoutes.LOGIN));
}

class MyApp extends StatelessWidget {
  final String initialRoute;
  const MyApp({super.key, required this.initialRoute});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Aplikasi Cuti',
      debugShowCheckedModeBanner: false,
      initialRoute: initialRoute,
      getPages: [
        GetPage(name: AppRoutes.LOGIN, page: () => LoginPage()),
        GetPage(name: AppRoutes.CUTI, page: () => CutiPage()),
      ],
    );
  }
}
