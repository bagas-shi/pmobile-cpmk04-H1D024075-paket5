import 'package:get/get.dart';
import '../bindings/auth_binding.dart';
import '../bindings/kesehatan_binding.dart';
import '../middlewares/auth_middleware.dart';
import '../views/kesehatan_detail_view.dart';
import '../views/kesehatan_form_view.dart';
import '../views/kesehatan_list_view.dart';
import '../views/kesehatan_ringkasan_view.dart';
import '../views/login_view.dart';
import '../views/register_view.dart';
import 'app_routes.dart';

/// Konfigurasi GetPage beserta Binding dan AuthMiddleware.
class AppPages {
  static final pages = <GetPage>[
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginView(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.register,
      page: () => const RegisterView(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.home,
      page: () => const KesehatanListView(),
      binding: KesehatanBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: AppRoutes.form,
      page: () => const KesehatanFormView(),
      binding: KesehatanBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: AppRoutes.detail,
      page: () => const KesehatanDetailView(),
      binding: KesehatanBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: AppRoutes.ringkasan,
      page: () => const KesehatanRingkasanView(),
      binding: KesehatanBinding(),
      middlewares: [AuthMiddleware()],
    ),
  ];
}
