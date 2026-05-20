import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'services/storage_service.dart';
import 'services/notification_service.dart';
import 'services/api_service.dart';
import 'initial_binding.dart';
import 'views/login_screen.dart';
import 'views/register_screen.dart';
import 'views/dashboard_screen.dart';
import 'views/product_detail_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Get.putAsync(() => StorageService().init());
  await Get.putAsync(() => NotificationService().init());
  await Get.putAsync(() => ApiService().init());

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final StorageService storage = Get.find<StorageService>();
    final bool bypassLogin = storage.isLoggedIn;

    return GetMaterialApp(
      title: 'waroengss',
      debugShowCheckedModeBanner: false,
      initialRoute: bypassLogin ? '/dashboard' : '/login',
      initialBinding: InitialBinding(),
      getPages: [
        GetPage(
          name: '/login',
          page: () => const LoginScreen(),
          transition: Transition.fadeIn,
        ),
        GetPage(
          name: '/register',
          page: () => const RegisterScreen(),
          transition: Transition.fadeIn,
        ),
        GetPage(
          name: '/dashboard',
          page: () => const DashboardScreen(),
          transition: Transition.rightToLeftWithFade,
        ),
        GetPage(
          name: '/detail',
          page: () => const ProductDetailScreen(),
          transition: Transition.cupertino,
        ),
      ],
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
    );
  }
}
