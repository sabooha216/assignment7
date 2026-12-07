import 'package:dio/dio.dart';
import '../../core/storage/token_storage_service.dart';

class AuthRepository {
  final Dio dio;
  final TokenStorageService storage;

  AuthRepository(this.dio, this.storage);

  Future<void> register(String email, String password) async {
    await dio.post('/register', data: {'email': email, 'password': password});
  }

  Future<void> login(String email, String password) async {
    final res = await dio.post('/login',
        data: {'email': email, 'password': password});
    await storage.saveTokens(
      accessToken: res.data['accessToken'],
      refreshToken: res.data['refreshToken'],
      email: email,
    );
  }

  Future<void> logout() => storage.clear();
}