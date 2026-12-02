import 'package:dio/dio.dart';
import '../../core/storage/token_storage_service.dart';

class AuthRepository {
  AuthRepository(this._dio, this._storage, {required this.registerPath, required this.loginPath});
  final Dio _dio;
  final TokenStorageService _storage;
  final String registerPath;
  final String loginPath;

  Future<void> register(String email, String password) async {
    await _dio.post(registerPath, data: {'email': email, 'password': password}, options: Options(extra: {'skipAuth': true}));
  }

  Future<void> login(String email, String password) async {
    final response = await _dio.post(loginPath, data: {'email': email, 'password': password}, options: Options(extra: {'skipAuth': true}));
    final data = response.data is Map ? response.data as Map : <dynamic, dynamic>{};
    final access = (data['accessToken'] ?? data['access_token'] ?? data['token'] ?? data['Token'])?.toString();
    final refresh = (data['refreshToken'] ?? data['refresh_token'] ?? data['RefreshToken'])?.toString();
    if (access == null || access.isEmpty) {
      throw StateError('لم يُرجع API رمز وصول. راجع صيغة استجابة تسجيل الدخول في README.');
    }
    await _storage.save(accessToken: access, refreshToken: refresh, userEmail: email);
  }
  Future<void> logout() => _storage.clear();
}
