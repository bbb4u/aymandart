import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../network/network_service.dart';

/// Global connection status banner injected via `GetMaterialApp.builder`.
class GlobalConnectionBanner extends StatelessWidget {
  const GlobalConnectionBanner({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final network = Get.find<NetworkService>();

    return Obx(() {
      final isOnline = network.isOnline.value;
      final justRestored = network.justRestored.value;
      final isChecking = network.isChecking.value;
      final showBanner = !isOnline || justRestored;

      return Column(
        children: [
          AnimatedSize(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            child: showBanner
                ? Material(
                    color: isOnline
                        ? Colors.green.shade700
                        : Colors.red.shade700,
                    child: SafeArea(
                      bottom: false,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              isOnline
                                  ? Icons.wifi_rounded
                                  : Icons.wifi_off_rounded,
                              color: Colors.white,
                              size: 18,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                isOnline
                                    ? 'تمت استعادة الاتصال بالخادم — جارٍ مزامنة التغييرات...'
                                    : 'وضع عدم الاتصال: التغييرات تُحفظ محلياً وستُزامن تلقائياً.',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            if (!isOnline)
                              TextButton(
                                onPressed:
                                    isChecking ? null : network.checkConnection,
                                style: TextButton.styleFrom(
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  minimumSize: Size.zero,
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: isChecking
                                    ? const SizedBox(
                                        width: 14,
                                        height: 14,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : const Text('فحص'),
                              ),
                          ],
                        ),
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          Expanded(
            child: MediaQuery.removePadding(
              context: context,
              removeTop: showBanner,
              child: child,
            ),
          ),
        ],
      );
    });
  }
}
