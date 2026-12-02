import 'package:dio/dio.dart';
import '../storage/token_storage_service.dart';
import 'auth_interceptor.dart';

class DioClient {
  DioClient({required String baseUrl, required TokenStorageService storage, required String refreshPath}) {
    dio = Dio(BaseOptions(baseUrl: baseUrl, connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 20), sendTimeout: const Duration(seconds: 20),
      headers: {'Accept': 'application/json', 'Content-Type': 'application/json'}));
    dio.interceptors.addAll([
      AuthInterceptor(dio: dio, storage: storage, refreshPath: refreshPath),
      LogInterceptor(requestBody: true, responseBody: true, requestHeader: false),
    ]);
  }
  late final Dio dio;
}
