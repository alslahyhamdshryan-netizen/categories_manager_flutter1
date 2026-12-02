import 'package:dio/dio.dart';
import '../storage/token_storage_service.dart';

class AuthInterceptor extends QueuedInterceptorsWrapper {
  AuthInterceptor({required Dio dio, required TokenStorageService storage, required String refreshPath})
      : _dio = dio, _storage = storage, _refreshPath = refreshPath;
  final Dio _dio;
  final TokenStorageService _storage;
  final String _refreshPath;
  bool _refreshing = false;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = _storage.accessToken;
    if (token != null && token.isNotEmpty && options.extra['skipAuth'] != true) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final request = err.requestOptions;
    if (err.response?.statusCode != 401 || request.extra['retried'] == true ||
        request.extra['skipAuth'] == true || _refreshing) {
      handler.next(err);
      return;
    }
    final refresh = _storage.refreshToken;
    if (refresh == null || refresh.isEmpty) {
      await _storage.clear();
      handler.next(err);
      return;
    }
    _refreshing = true;
    try {
      final response = await _dio.post(_refreshPath,
          data: {'refreshToken': refresh}, options: Options(extra: {'skipAuth': true, 'skipRefresh': true}));
      final data = response.data is Map ? response.data as Map : <dynamic, dynamic>{};
      final access = (data['accessToken'] ?? data['access_token'] ?? data['token'])?.toString();
      final nextRefresh = (data['refreshToken'] ?? data['refresh_token'])?.toString();
      if (access == null || access.isEmpty) throw StateError('Refresh response has no access token');
      await _storage.save(accessToken: access, refreshToken: nextRefresh);
      request.headers['Authorization'] = 'Bearer $access';
      request.extra['retried'] = true;
      final replay = await _dio.fetch(request);
      handler.resolve(replay);
    } catch (_) {
      await _storage.clear();
      handler.next(err);
    } finally {
      _refreshing = false;
    }
  }
}
