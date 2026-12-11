# تطبيق إدارة الأقسام - Offline-First Clean Architecture

تطبيق Flutter مبني بالمعمارية النظيفة (Clean Architecture) متصل بالـ API الحية (`http://testapi13.runasp.net`)، مطوّر بمعمارية **Offline-First** متكاملة مع التخزين المحلي المزدوج (Drift SQLite و Hive NoSQL) ومراقبة الشبكة والمزامنة التلقائية.

## البنية المعمارية للمشروع

```text
lib/
├── main.dart                 # يحتوي مفتاح التبديل const bool useHiveStorage = false;
├── core/
│   ├── constants/            # ثوابت المسارات ومفاتيح التخزين
│   ├── database/             # AppDatabase (Drift SQLite)
│   ├── errors/               # ApiErrorHandler و ProblemDetails و ApiException
│   ├── middleware/           # AuthGuardMiddleware و GuestGuardMiddleware
│   ├── network/              # DioClient و AuthInterceptor و NetworkService
│   ├── routes/               # AppRoutes و AppPages
│   ├── storage/              # TokenStorageService عبر GetStorage
│   ├── theme/                # تصميم Material 3
│   └── widgets/              # GlobalConnectionBanner عبر GetMaterialApp.builder
└── features/
    ├── auth/                 # Login & Register (Domain / Data / Presentation)
    └── categories/           # Offline-First CRUD + Sync Engine + Dual Storage
```

## مزايا الأسبوع السابع المنفذة

1. **التخزين المحلي المزدوج (Dual Local Storage)**:
   - واجهة مجردة [`CategoryLocalSource`](lib/features/categories/data/datasources/category_local_source.dart).
   - تنفيذ SQLite عبر [`AppDatabase`](lib/core/database/app_database.dart) و [`DriftCategoryLocalSource`](lib/features/categories/data/datasources/drift_category_local_source.dart).
   - تنفيذ NoSQL عبر [`HiveCategoryLocalSource`](lib/features/categories/data/datasources/hive_category_local_source.dart).
   - التبديل بين المحركين من سطر واحد في `lib/main.dart`:
     ```dart
     const bool useHiveStorage = false; // false = Drift (SQLite), true = Hive (NoSQL)
     ```

2. **محرك المزامنة (Offline-First Sync Engine)**:
   - حالات [`SyncStatus`](lib/features/categories/domain/entities/sync_status.dart): `synced`، `pendingCreate`، `pendingUpdate`، `pendingDelete`.
   - الحفظ محلياً أولاً في جميع عمليات الإضافة والتعديل والحذف مع **Rollback** تلقائي عند أخطاء `4xx`.
   - دالة [`sync()`](lib/features/categories/data/repositories/category_repository_impl.dart) ثنائية المراحل:
     1. **Push Pending**: رفع الإضافات والتعديلات والحذوفات المعلّقة.
     2. **Pull & Merge**: جلب بيانات الخادم ودمجها مع الحفاظ على أي عناصر لم تُزامن بعد.

3. **مراقبة الشبكة والبنر العالمي**:
   - [`NetworkService`](lib/core/network/network_service.dart): يدمج `connectivity_plus` مع فحص `HTTP HEAD` حقيقي لرابط الخادم.
   - [`GlobalConnectionBanner`](lib/core/widgets/global_connection_banner.dart): يظهر في أعلى كل شاشات التطبيق عبر `GetMaterialApp.builder`.
   - المزامنة التلقائية عبر `ever(_network.isOnline, ...)` فور عودة الاتصال.

4. **واجهة المزامنة والحذف المزدوج**:
   - شارات حالة ملوّنة (أخضر: متزامن، أصفر: بانتظار الإضافة، أزرق: بانتظار التعديل).
   - شريط إحصائيات [`SyncStatsBar`](lib/features/categories/presentation/widgets/sync_stats_bar.dart) يعرض المحرك النشط وأعداد الحالات وزر المزامنة اليدوية.
   - نافذة الحذف المزدوج [`DeleteCategoryDialog`](lib/features/categories/presentation/widgets/delete_category_dialog.dart): **إزالة من الهاتف فقط** مقابل **حذف نهائي**.

## خطوات التشغيل على جهازك

1. افتح الطرفية داخل مجلد المشروع وأنشئ ملفات المنصات ثم ثبّت الحزم وولّد ملف Drift:
   ```bash
   flutter create .
   flutter pub get
   dart run build_runner build --delete-conflicting-outputs
   ```
2. **ملاحظة مهمة لأندرويد (HTTP)**: أضف `android:usesCleartextTraffic="true"` داخل `<application ...>` في `android/app/src/main/AndroidManifest.xml` للسماح بالاتصال مع `http://testapi13.runasp.net`.
3. شغّل التحليل والاختبارات والتطبيق:
   ```bash
   flutter analyze
   flutter test
   flutter run
   ```
