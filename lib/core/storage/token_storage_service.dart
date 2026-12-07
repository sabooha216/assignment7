import 'package:get_storage/get_storage.dart';

class TokenStorageService {
  final GetStorage _box = GetStorage();

  static const _accessKey = 'accessToken';
  static const _refreshKey = 'refreshToken';
  static const _emailKey = 'userEmail';

  String? get accessToken => _box.read<String>(_accessKey);
  String? get refreshToken => _box.read<String>(_refreshKey);
  String? get userEmail => _box.read<String>(_emailKey);

  bool get hasToken => (accessToken ?? '').isNotEmpty;

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
    String? email,
  }) async {
    await _box.write(_accessKey, accessToken);
    await _box.write(_refreshKey, refreshToken);
    if (email != null) await _box.write(_emailKey, email);
  }

  Future<void> clear() async {
    await _box.remove(_accessKey);
    await _box.remove(_refreshKey);
    await _box.remove(_emailKey);
  }
}
