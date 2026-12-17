import 'package:get/get.dart';
import '../controllers/auth_controller.dart';
import '../controllers/kesehatan_controller.dart';
import '../services/auth_service.dart';
import '../services/kesehatan_service.dart';

/// BINDING: Dependency Injection untuk fitur Pencatat Kesehatan Harian.
class KesehatanBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<AuthService>()) {
      Get.lazyPut<AuthService>(() => AuthService(), fenix: true);
    }
    if (!Get.isRegistered<AuthController>()) {
      Get.lazyPut<AuthController>(
        () => AuthController(Get.find<AuthService>()),
        fenix: true,
      );
    }
    Get.lazyPut<KesehatanService>(() => KesehatanService());
    Get.lazyPut<KesehatanController>(
      () => KesehatanController(Get.find<KesehatanService>()),
    );
  }
}
