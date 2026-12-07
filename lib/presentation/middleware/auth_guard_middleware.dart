import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/storage/token_storage_service.dart';

class AuthGuardMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    final hasToken = Get.find<TokenStorageService>().hasToken;
    return hasToken ? null : const RouteSettings(name: '/login');
  }
}