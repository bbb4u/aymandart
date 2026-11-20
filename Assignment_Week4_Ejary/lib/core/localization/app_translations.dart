import 'package:get/get.dart';
import 'languages/ar_sa.dart';
import 'languages/en_us.dart';

/// AppTranslations integrates Arabic and English dictionaries into GetX.
class AppTranslations extends Translations {
  @override
  Map<String, Map<String, String>> get keys => {
        'ar_SA': arSA,
        'en_US': enUS,
      };
}
