import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'core/network/auth_interceptor.dart';
import 'core/network/dio_client.dart';
import 'core/network/network_service.dart';
import 'core/storage/token_storage_service.dart';
import 'data/local/category_local_source.dart';
import 'data/local/drift/app_database.dart';
import 'data/local/drift/drift_category_source.dart';
import 'data/local/hive/hive_category_source.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/category_repository.dart';
import 'presentation/controllers/auth_controller.dart';
import 'presentation/controllers/category_controller.dart';
import 'presentation/middleware/auth_guard_middleware.dart';
import 'presentation/views/categories_view.dart';
import 'presentation/views/login_view.dart';
import 'presentation/views/register_view.dart';
import 'presentation/widgets/global_connection_banner.dart';

/// بدّل بين المحركين بسطر واحد: false = Drift (SQLite)، true = Hive (NoSQL)
const bool useHiveStorage = false;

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

  final network = await Get.putAsync(
      () => NetworkService(DioClient.baseUrl).init(),
      permanent: true);

  final CategoryLocalSource local =
      useHiveStorage ? HiveCategorySource() : DriftCategorySource(AppDatabase());
  await local.init();

  Get.put(AuthController(AuthRepository(dio, storage)), permanent: true);
  Get.put(CategoryController(CategoryRepository(dio, local), network),
      permanent: true);

  runApp(MyApp(initial: storage.hasToken ? '/categories' : '/login'));
}

class MyApp extends StatelessWidget {
  final String initial;
  const MyApp({super.key, required this.initial});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Assignment 7',
      debugShowCheckedModeBanner: false,
      initialRoute: initial,
      builder: (context, child) =>
          GlobalConnectionBanner(child: child ?? const SizedBox()),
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
