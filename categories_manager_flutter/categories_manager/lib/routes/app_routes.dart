import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../core/storage/token_storage_service.dart';
import '../presentation/auth/auth_controller.dart';
import '../presentation/auth/auth_pages.dart';
import '../presentation/categories/category_controller.dart';
import '../presentation/categories/categories_page.dart';

class AppRoutes {
  static const login = '/login';
  static const register = '/register';
  static const categories = '/categories';
}
class AuthGuardMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    final storage = Get.find<TokenStorageService>();
    return storage.hasToken ? null : const RouteSettings(name: AppRoutes.login);
  }
}
class AppPages {
  static final pages = [
    GetPage(name: AppRoutes.login, page: () => const LoginPage()),
    GetPage(name: AppRoutes.register, page: () => const RegisterPage()),
    GetPage(name: AppRoutes.categories, page: () => const CategoriesPage(), middlewares: [AuthGuardMiddleware()]),
  ];
}
