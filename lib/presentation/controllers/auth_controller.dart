import 'package:get/get.dart';
import '../../core/network/api_error_handler.dart';
import '../../data/repositories/auth_repository.dart';

class AuthController extends GetxController {
  final AuthRepository repo;
  AuthController(this.repo);

  final isLoading = false.obs;
  final error = RxnString();

  Future<void> login(String email, String password) async {
    isLoading.value = true;
    error.value = null;
    try {
      await repo.login(email, password);
      Get.offAllNamed('/categories');
    } catch (e) {
      error.value = ApiErrorHandler.parse(e);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> register(String email, String password) async {
    isLoading.value = true;
    error.value = null;
    try {
      await repo.register(email, password);
      Get.snackbar('تم', 'تم إنشاء الحساب، سجّل الدخول');
      Get.offNamed('/login');
    } catch (e) {
      error.value = ApiErrorHandler.parse(e);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    await repo.logout();
    Get.offAllNamed('/login');
  }
}