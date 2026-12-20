import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart';

class NetworkService extends GetxService {
  final String serverUrl;
  NetworkService(this.serverUrl);

  final isOnline = true.obs;
  final _connectivity = Connectivity();
  StreamSubscription? _sub;
  final _dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 5),
    receiveTimeout: const Duration(seconds: 5),
  ));

  Future<NetworkService> init() async {
    await check();
    _sub = _connectivity.onConnectivityChanged.listen((_) => check());
    return this;
  }

  /// فحص حقيقي: الاتصال بالشبكة + HTTP HEAD للسيرفر
  Future<bool> check() async {
    final result = await _connectivity.checkConnectivity();
    final hasNetwork = !result.contains(ConnectivityResult.none);
    if (!hasNetwork) {
      isOnline.value = false;
      return false;
    }
    try {
      await _dio.head(serverUrl,
          options: Options(validateStatus: (_) => true));
      isOnline.value = true;
    } catch (_) {
      isOnline.value = false;
    }
    return isOnline.value;
  }

  @override
  void onClose() {
    _sub?.cancel();
    super.onClose();
  }
}
