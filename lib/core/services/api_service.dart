import 'package:dio/dio.dart';
import 'package:fixpay_app/core/constants/api_constants.dart';
import 'package:fixpay_app/core/services/storage_service.dart';

class ApiService {
  late final Dio _dio;
  final StorageService _storage;

  ApiService(this._storage) {
    _dio = Dio(BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {
        'Content-Type': 'application/json',
      },
    ));

    // JWT interceptor
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await _storage.getToken();
        if (token != null) {
          options.headers['Authorization'] = 'bearer $token';
        }
        handler.next(options);
      },
      onError: (error, handler) {
        if (error.response?.statusCode == 401) {
          // Token expired — could trigger logout
          _storage.clearAll();
        }
        handler.next(error);
      },
    ));
  }

  // GET
  Future<Response> get(String path, {Map<String, dynamic>? queryParams}) {
    return _dio.get(path, queryParameters: queryParams);
  }

  // POST
  Future<Response> post(String path, {dynamic data}) {
    return _dio.post(path, data: data);
  }

  // PATCH
  Future<Response> patch(String path, {dynamic data}) {
    return _dio.patch(path, data: data);
  }

  // DELETE
  Future<Response> delete(String path) {
    return _dio.delete(path);
  }

  // Multipart upload (for images)
  Future<Response> uploadFile(String path, String filePath,
      {String fieldName = 'image', Map<String, dynamic>? extraFields}) async {
    final formData = FormData.fromMap({
      fieldName: await MultipartFile.fromFile(filePath),
      if (extraFields != null) ...extraFields,
    });
    return _dio.post(path, data: formData);
  }

  // Multipart upload with multiple files
  Future<Response> uploadFiles(
      String path, Map<String, String> filePaths) async {
    final map = <String, dynamic>{};
    for (final entry in filePaths.entries) {
      map[entry.key] = await MultipartFile.fromFile(entry.value);
    }
    final formData = FormData.fromMap(map);
    return _dio.post(path, data: formData);
  }
}
