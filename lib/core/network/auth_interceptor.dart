import 'package:dio/dio.dart';
import '../storage/token_storage_service.dart';

class AuthInterceptor extends Interceptor {
  final TokenStorageService storage;
  final Dio dio;
  final void Function() onLogout;

  AuthInterceptor({
    required this.storage,
    required this.dio,
    required this.onLogout,
  });

  bool _isAuthPath(String path) =>
      path.contains('/login') ||
      path.contains('/register') ||
      path.contains('/refresh');

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = storage.accessToken;
    if (token != null && token.isNotEmpty && !_isAuthPath(options.path)) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
      DioException err, ErrorInterceptorHandler handler) async {
    final isUnauthorized = err.response?.statusCode == 401;
    final alreadyRetried = err.requestOptions.extra['retried'] == true;

    if (!isUnauthorized ||
        _isAuthPath(err.requestOptions.path) ||
        alreadyRetried) {
      return handler.next(err);
    }

    final refresh = storage.refreshToken;
    if (refresh == null || refresh.isEmpty) {
      await storage.clear();
      onLogout();
      return handler.next(err);
    }

    try {
      final plain = Dio(BaseOptions(baseUrl: dio.options.baseUrl));
      final res = await plain.post('/refresh', data: {'refreshToken': refresh});

      await storage.saveTokens(
        accessToken: res.data['accessToken'],
        refreshToken: res.data['refreshToken'],
      );

      final opts = err.requestOptions;
      opts.extra['retried'] = true;
      opts.headers['Authorization'] = 'Bearer ${storage.accessToken}';
      final retry = await dio.fetch(opts);
      return handler.resolve(retry);
    } catch (_) {
      await storage.clear();
      onLogout();
      return handler.next(err);
    }
  }
}