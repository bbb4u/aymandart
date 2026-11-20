import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../services/storage_service.dart';

/// LocalizationService manages language switching and locale persistence.
class LocalizationService {
  LocalizationService._();

  static const Locale defaultLocale = Locale('ar', 'SA');
  static const Locale fallbackLocale = Locale('ar', 'SA');

  static final List<Locale> supportedLocales = [
    const Locale('ar', 'SA'),
    const Locale('en', 'US'),
  ];

  static Locale get currentLocale {
    final storage = Get.find<StorageService>();
    final savedCode = storage.getLanguageCode();
    if (savedCode == 'en') {
      return const Locale('en', 'US');
    }
    return const Locale('ar', 'SA');
  }

  static bool get isArabic => currentLocale.languageCode == 'ar';

  static Future<void> changeLocale(String languageCode) async {
    final newLocale = languageCode == 'en'
        ? const Locale('en', 'US')
        : const Locale('ar', 'SA');
    await Get.find<StorageService>().saveLanguageCode(languageCode);
    Get.updateLocale(newLocale);
  }
}
