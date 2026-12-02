import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'core/network/dio_client.dart';
import 'core/storage/token_storage_service.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/category_repository.dart';
import 'presentation/auth/auth_controller.dart';
import 'presentation/categories/category_controller.dart';
import 'routes/app_routes.dart';

const apiBaseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: 'https://testapi13.runasp.net');
const registerPath = String.fromEnvironment('REGISTER_PATH', defaultValue: '/api/Auth/register');
const loginPath = String.fromEnvironment('LOGIN_PATH', defaultValue: '/api/Auth/login');
const refreshPath = String.fromEnvironment('REFRESH_PATH', defaultValue: '/api/Auth/refresh');
const categoriesPath = String.fromEnvironment('CATEGORIES_PATH', defaultValue: '/api/Categories');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
  final storage = TokenStorageService(GetStorage());
  final client = DioClient(baseUrl: apiBaseUrl, storage: storage, refreshPath: refreshPath);
  Get.put<TokenStorageService>(storage, permanent: true);
  Get.put<AuthRepository>(AuthRepository(client.dio, storage, registerPath: registerPath, loginPath: loginPath), permanent: true);
  Get.put<CategoryRepository>(CategoryRepository(client.dio, categoriesPath), permanent: true);
  Get.put<AuthController>(AuthController(Get.find<AuthRepository>(), storage), permanent: true);
  Get.put<CategoryController>(CategoryController(Get.find<CategoryRepository>()), permanent: true);
  runApp(const CategoriesManagerApp());
}

class CategoriesManagerApp extends StatelessWidget {
  const CategoriesManagerApp({super.key});
  @override Widget build(BuildContext context) => GetMaterialApp(
    title: 'إدارة الأقسام', debugShowCheckedModeBanner: false, initialRoute: storage.hasToken ? AppRoutes.categories : AppRoutes.login,
    getPages: AppPages.pages, theme: ThemeData(useMaterial3: true, colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff3457D5)),
      scaffoldBackgroundColor: const Color(0xffF6F7FB), appBarTheme: const AppBarTheme(centerTitle: true, backgroundColor: Color(0xffF6F7FB)),
      inputDecorationTheme: InputDecorationTheme(border: OutlineInputBorder(borderRadius: BorderRadius.circular(14))),
      cardTheme: CardThemeData(color: Colors.white, elevation: 1, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)))),
    locale: const Locale('ar'), fallbackLocale: const Locale('en'),
    builder: (context, child) => Directionality(textDirection: TextDirection.rtl, child: child ?? const SizedBox.shrink()),
  );
}
