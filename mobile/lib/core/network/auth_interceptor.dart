import 'package:dio/dio.dart';
import '../constants/api_constants.dart';
import '../storage/secure_storage.dart';

class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._dio, this._storage);

  final Dio _dio;
  final TokenStorage _storage;

  @override
  Future<void> onRequest(
      RequestOptions options, RequestInterceptorHandler handler) async {
    final token = await _storage.accessToken;
    if (token != null) options.headers['Authorization'] = 'Bearer $token';
    handler.next(options);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    const skip = ['/auth/login', '/auth/register', '/auth/refresh'];
    final isAuthCall = skip.contains(err.requestOptions.path); 
    if (err.response?.statusCode != 401 || isAuthCall) {
      return handler.next(err);
    }

    final refresh = await _storage.refreshToken;
    if (refresh == null) return handler.next(err);

    try {
      final res = await Dio(BaseOptions(baseUrl: ApiConstants.baseUrl))
          .post('/auth/refresh', data: {'refreshToken': refresh});
      await _storage.save(res.data['accessToken'], res.data['refreshToken']);

      final opts = err.requestOptions;
      opts.headers['Authorization'] = 'Bearer ${res.data['accessToken']}';
      handler.resolve(await _dio.fetch(opts));
    } catch (_) {
      await _storage.clear();
      handler.next(err);
    }
  }
}