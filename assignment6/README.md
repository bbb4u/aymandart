# تطبيق إدارة الأقسام - Flutter Clean Architecture + GetX + Dio

تطبيق Flutter مبني بالمعمارية النظيفة (Clean Architecture) متصل بالـ API الحية (`http://testapi13.runasp.net`) باستخدام `Dio` و `Interceptors` و `GetStorage` و `GetX`.

## البنية المعمارية للمشروع

```text
lib/
├── main.dart
├── core/
│   ├── constants/        # ثوابت المسارات ومفاتيح التخزين
│   ├── errors/           # ApiErrorHandler و ProblemDetails و ApiException
│   ├── middleware/       # AuthGuardMiddleware و GuestGuardMiddleware
│   ├── network/          # DioClient و AuthInterceptor
│   ├── routes/           # AppRoutes و AppPages
│   ├── storage/          # TokenStorageService عبر GetStorage
│   └── theme/            # تصميم Material 3
└── features/
    ├── auth/             # Login & Register (Domain / Data / Presentation)
    └── categories/       # Categories CRUD (Domain / Data / Presentation)
```

## المزايا المنفذة

1. **التخزين والشبكة (`core/`)**:
   - `TokenStorageService`: حفظ واسترجاع ومسح `accessToken` و `refreshToken` و `userEmail` عبر `GetStorage`.
   - `DioClient`: إعداد `BaseOptions` و `LogInterceptor` و `AuthInterceptor`.
   - `AuthInterceptor`: حقن `Authorization: Bearer <token>` تلقائياً في `onRequest`، ومعالجة `401` في `onError` عبر تجديد التوكن (`/refresh`) مع تزامن الطلبات المتعددة وإعادة المحاولة، أو مسح الجلسة وإعادة التوجيه إلى `/login`.
   - `ApiErrorHandler`: تفكيك `DioException` و `ProblemDetails` / `HttpValidationProblemDetails`.

2. **المصادقة والتوجيه**:
   - شاشة `/register` وشاشة `/login` مع `AuthRepository` و `AuthController`.
   - حماية `/categories` عبر `AuthGuardMiddleware` لتنفيذ Auto-Login عند وجود التوكن أو التوجيه إلى `/login`.

3. **عمليات CRUD للأقسام (`/api/Categories`)**:
   - عرض (`GET /api/Categories`)
   - إضافة (`POST /api/Categories`)
   - تعديل (`PUT /api/Categories/{id}`)
   - حذف (`DELETE /api/Categories/{id}`)

4. **واجهة تفاعلية بـ `Obx`**:
   - تغطي حالات التحميل والخطأ والفراغ مع `Pull-to-Refresh`.

## تشغيل المشروع على جهازك

1. افتح الطرفية داخل مجلد المشروع وأنشئ ملفات المنصات ثم ثبّت الحزم:
   ```bash
   flutter create .
   flutter pub get
   ```
2. **ملاحظة مهمة لأندرويد (HTTP)**: لأن الخادم يستخدم `http://testapi13.runasp.net`، أضف السمة التالية داخل `<application ...>` في ملف `android/app/src/main/AndroidManifest.xml`:
   ```xml
   android:usesCleartextTraffic="true"
   ```
3. شغّل التطبيق والاختبارات:
   ```bash
   flutter analyze
   flutter test
   flutter run
   ```
