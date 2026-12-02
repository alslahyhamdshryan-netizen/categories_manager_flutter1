import 'package:get/get.dart';
import '../../core/errors/api_error_handler.dart';
import '../../core/storage/token_storage_service.dart';
import '../../data/repositories/auth_repository.dart';
import '../../routes/app_routes.dart';

class AuthController extends GetxController {
  AuthController(this._repo, this._storage);
  final AuthRepository _repo;
  final TokenStorageService _storage;
  final loading = false.obs;
  final error = ''.obs;

  Future<void> login(String email, String password) async {
    loading.value = true; error.value = '';
    try { await _repo.login(email, password); Get.offAllNamed(AppRoutes.categories); }
    catch (e) { error.value = ApiErrorHandler.message(e); }
    finally { loading.value = false; }
  }
  Future<void> register(String email, String password) async {
    loading.value = true; error.value = '';
    try { await _repo.register(email, password); await login(email, password); }
    catch (e) { error.value = ApiErrorHandler.message(e); loading.value = false; }
  }
  Future<void> logout() async { await _repo.logout(); Get.offAllNamed(AppRoutes.login); }
  bool get isAuthenticated => _storage.hasToken;
}
