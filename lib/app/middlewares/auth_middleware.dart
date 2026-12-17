import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../routes/app_routes.dart';
import '../services/auth_service.dart';

/// MIDDLEWARE: Memeriksa sesi login Supabase sebelum membuka halaman terproteksi.
class AuthMiddleware extends GetMiddleware {
  @override
  int? get priority => 1;

  @override
  RouteSettings? redirect(String? route) {
    final authService = Get.isRegistered<AuthService>()
        ? Get.find<AuthService>()
        : AuthService();

    if (!authService.isLoggedIn) {
      return const RouteSettings(name: AppRoutes.login);
    }
    return null;
  }
}
