import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../routes/app_routes.dart';
import '../services/auth_service.dart';
import '../services/supabase_error_helper.dart';

/// CONTROLLER: Mengelola autentikasi (Register, Login, Logout) dan validasi form auth.
class AuthController extends GetxController {
  final AuthService _authService;

  AuthController(this._authService);

  final isLoading = false.obs;
  final obscurePassword = true.obs;
  final obscureConfirm = true.obs;

  final loginFormKey = GlobalKey<FormState>();
  final registerFormKey = GlobalKey<FormState>();

  final emailC = TextEditingController();
  final passwordC = TextEditingController();
  final confirmPasswordC = TextEditingController();

  String get userEmail => _authService.currentUser?.email ?? '';

  String? validateEmail(String? v) {
    if (v == null || v.trim().isEmpty) return 'Email wajib diisi';
    if (!GetUtils.isEmail(v.trim())) return 'Format email tidak valid';
    return null;
  }

  String? validatePassword(String? v) {
    if (v == null || v.isEmpty) return 'Password wajib diisi';
    if (v.length < 6) return 'Password minimal 6 karakter';
    return null;
  }

  String? validateConfirmPassword(String? v) {
    if (v == null || v.isEmpty) return 'Konfirmasi password wajib diisi';
    if (v != passwordC.text) return 'Konfirmasi password tidak cocok';
    return null;
  }

  Future<void> login() async {
    if (!loginFormKey.currentState!.validate()) return;

    isLoading.value = true;
    try {
      await _authService.login(
        email: emailC.text.trim(),
        password: passwordC.text,
      );
      emailC.clear();
      passwordC.clear();
      Get.offAllNamed(AppRoutes.home);
      Get.snackbar(
        'Berhasil',
        'Selamat datang kembali!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade700,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Login Gagal',
        SupabaseErrorHelper.parse(e),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> register() async {
    if (!registerFormKey.currentState!.validate()) return;

    isLoading.value = true;
    try {
      final res = await _authService.register(
        email: emailC.text.trim(),
        password: passwordC.text,
      );

      emailC.clear();
      passwordC.clear();
      confirmPasswordC.clear();

      if (res.session != null) {
        Get.offAllNamed(AppRoutes.home);
        Get.snackbar(
          'Registrasi Berhasil',
          'Akun berhasil dibuat dan langsung masuk.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.shade700,
          colorText: Colors.white,
        );
      } else {
        Get.offNamed(AppRoutes.login);
        Get.snackbar(
          'Registrasi Berhasil',
          'Silakan cek email untuk konfirmasi, lalu login.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.shade700,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Registrasi Gagal',
        SupabaseErrorHelper.parse(e),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    final confirm = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Konfirmasi Logout'),
        content: const Text('Apakah Anda yakin ingin keluar dari akun ini?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Get.back(result: true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await _authService.logout();
      Get.offAllNamed(AppRoutes.login);
      Get.snackbar(
        'Logout',
        'Anda telah keluar dari akun.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Gagal Logout',
        SupabaseErrorHelper.parse(e),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
      );
    }
  }

  @override
  void onClose() {
    emailC.dispose();
    passwordC.dispose();
    confirmPasswordC.dispose();
    super.onClose();
  }
}
