import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/auth_controller.dart';

class LoginView extends StatelessWidget {
  LoginView({super.key});
  final email = TextEditingController();
  final password = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final c = Get.find<AuthController>();
    return Scaffold(
      appBar: AppBar(title: const Text('تسجيل الدخول')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          TextField(
              controller: email,
              decoration: const InputDecoration(labelText: 'البريد')),
          TextField(
              controller: password,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'كلمة المرور')),
          const SizedBox(height: 12),
          Obx(() => c.error.value == null
              ? const SizedBox()
              : Text(c.error.value!,
                  style: const TextStyle(color: Colors.red))),
          const SizedBox(height: 12),
          Obx(() => c.isLoading.value
              ? const CircularProgressIndicator()
              : ElevatedButton(
                  onPressed: () => c.login(email.text.trim(), password.text),
                  child: const Text('دخول'))),
          TextButton(
              onPressed: () => Get.toNamed('/register'),
              child: const Text('إنشاء حساب')),
        ]),
      ),
    );
  }
}