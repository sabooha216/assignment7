import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'core/network/auth_interceptor.dart';
import 'core/network/dio_client.dart';
import 'core/storage/token_storage_service.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/category_repository.dart';
import 'presentation/controllers/auth_controller.dart';
import 'presentation/controllers/category_controller.dart';
import 'presentation/middleware/auth_guard_middleware.dart';
import 'presentation/views/categories_view.dart';
import 'presentation/views/login_view.dart';
import 'presentation/views/register_view.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();

  final storage = Get.put(TokenStorageService(), permanent: true);
  final dio = DioClient().dio;
  dio.interceptors.add(AuthInterceptor(
    storage: storage,
    dio: dio,
    onLogout: () => Get.offAllNamed('/login'),
  ));
  Get.put<Dio>(dio, permanent: true);

  final authRepo = AuthRepository(dio, storage);
  Get.put(AuthController(authRepo), permanent: true);
  Get.put(CategoryController(CategoryRepository(dio)), permanent: true);

  runApp(MyApp(initial: storage.hasToken ? '/categories' : '/login'));
}

class MyApp extends StatelessWidget {
  final String initial;
  const MyApp({super.key, required this.initial});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Assignment 6',
      debugShowCheckedModeBanner: false,
      initialRoute: initial,
      getPages: [
        GetPage(name: '/login', page: () => LoginView()),
        GetPage(name: '/register', page: () => RegisterView()),
        GetPage(
          name: '/categories',
          page: () => const CategoriesView(),
          middlewares: [AuthGuardMiddleware()],
        ),
      ],
    );
  }
}