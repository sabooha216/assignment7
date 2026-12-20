import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/network/network_service.dart';

class GlobalConnectionBanner extends StatelessWidget {
  final Widget child;
  const GlobalConnectionBanner({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final network = Get.find<NetworkService>();
    return Column(
      children: [
        Obx(() => network.isOnline.value
            ? const SizedBox.shrink()
            : Material(
                color: Colors.red.shade700,
                child: SafeArea(
                  bottom: false,
                  child: const Padding(
                    padding: EdgeInsets.all(8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.wifi_off, color: Colors.white, size: 18),
                        SizedBox(width: 8),
                        Text('لا يوجد اتصال، التغييرات تُحفظ محليًا',
                            style: TextStyle(color: Colors.white)),
                      ],
                    ),
                  ),
                ),
              )),
        Expanded(child: child),
      ],
    );
  }
}
