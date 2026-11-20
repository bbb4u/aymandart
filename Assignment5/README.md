# مشروع واجب الأسبوع الخامس: ASP.NET Core 8 Web API
## نظام إدارة الطلاب المتكامل مع مصادقة JWT والاستضافة السحابية

مشروع **ASP.NET Core 8 Web API** متكامل بنسبة 100% بدون أي كود Flutter، مبني وفق أفضل الممارسات الهندسية (Clean Architecture & RESTful API Best Practices) لتلبية كافة متطلبات واجب الأسبوع الخامس بدقة عالية.

---

## 📑 الفهرس
1. [المتطلبات المنجزة في المشروع](#-المتطلبات-المنجزة-في-المشروع)
2. [هيكل المشروع ومكوناته](#-هيكل-المشروع-ومكوناته)
3. [نقاط النهاية (API Endpoints) والتوثيق](#-نقاط-النهاية-api-endpoints-والتوثيق)
4. [خطوات تجربة واختبار النظام عبر Swagger UI](#-خطوات-تجربة-واختبار-النظام-عبر-swagger-ui)
5. [دليل الاستضافة السحابية المجانية (Online Cloud Hosting)](#-دليل-الاستضافة-السحابية-المجانية-online-cloud-hosting)
   - [الخيار الأول: MonsterASP.NET (الأسهل والأسرع)](#-الخيار-الأول-monsteraspnet-الأسهل-والأسرع)
   - [الخيار الثاني: Render.com (عبر Docker و GitHub)](#-الخيار-الثاني-rendercom-عبر-docker-و-github)
   - [الخيار الثالث: RunASP.NET أو Somee.com](#-الخيار-الثالث-runaspnet-أو-someecom)
6. [التشغيل المحلي وتثبيت بيئة التطوير](#-التشغيل-المحلي-وتثبيت-بيئة-التطوير)

---

## 🎯 المتطلبات المنجزة في المشروع

### 1. نظام المصادقة (Authentication API):
- ✅ **التسجيل (`POST /api/auth/register`)**:
  - استقبال بيانات `RegisterRequestDto` (اسم المستخدم، البريد، كلمة المرور، الدور).
  - فحص مسبق لعدم تكرار البريد الإلكتروني مع إرجاع رمز الخطأ **`409 Conflict`** في حال التكرار.
  - تجزئة آمنة لكلمة المرور باستخدام **BCrypt** (`BCrypt.Net-Next`).
  - إرجاع **`201 Created`** مع توليد رمز JWT وبيانات المستخدم.
- ✅ **تسجيل الدخول (`POST /api/auth/login`)**:
  - فحص البريد الإلكتروني ومطابقة كلمة المرور المجزأة.
  - إرجاع **`401 Unauthorized`** في حال عدم تطابق البيانات.
  - إرجاع **`200 OK`** مع رمز JWT موقّع، تاريخ ووقت انتهاء الصلاحية (`expiration`)، وبيانات المستخدم.
- ✅ **نقطة نهاية محمية (`GET /api/auth/me`)**:
  - محمية بسمة `[Authorize]`.
  - تقرأ الـ Claims الخاصة بالمستخدم الحالي (`Id`, `Username`, `Email`, `Role`) مباشرة من التوكن وترجع كائن التشكيل.

### 2. عمليات CRUD الكاملة للطلاب (Student CRUD):
- ✅ **`GET /api/students`**:
  - جلب قائمة الطلاب.
  - دعم البحث المتقدم (`search`) في الاسم والبريد الإلكتروني.
  - دعم الفلترة حسب القسم (`department`).
  - دعم تقسيم الصفحات (`page`, `pageSize`) وإرجاع إجمالي عدد السجلات والصفحات.
- ✅ **`GET /api/students/{id}`**:
  - جلب تفاصيل طالب واحد.
  - إرجاع **`200 OK`** في حال وجوده، أو **`404 Not Found`** عند عدم وجوده.
- ✅ **`POST /api/students`**:
  - إضافة طالب جديد عبر `CreateStudentDto` مع التحقق من صحة المدخلات.
  - فحص عدم تكرار البريد الإلكتروني وإرجاع **`409 Conflict`**.
  - إرجاع **`201 Created`** متضمناً كائن الطالب وترويسة **`Location`** تشير إلى الرابط المباشر للطالب الجديد.
- ✅ **`PUT /api/students/{id}`**:
  - تعديل بيانات الطالب عبر `UpdateStudentDto`.
  - فحص الوجود (**`404 Not Found`**) وفحص عدم تكرار البريد الجديد مع طالب آخر (**`409 Conflict`**).
  - إرجاع **`200 OK`** مع بيانات الطالب المعدلة.
- ✅ **`DELETE /api/students/{id}`**:
  - حذف سجل الطالب.
  - إرجاع **`404 Not Found`** إن لم يكن موجوداً، أو **`204 No Content`** عند نجاح الحذف.

### 3. الحماية والتوثيق (Security & Swagger):
- ✅ تفعيل سمة الحماية **`[Authorize]`** على نقاط النهاية الحساسة.
- ✅ ضبط إعدادات Swagger وإضافة مخطط أمان **Bearer JWT**.
- ✅ تفعيل زر القفل الأخضر **`Authorize 🔓`** في واجهة Swagger UI لاختبار الطلبات المحمية مباشرة بوضع التوكن.
- ✅ ضبط واجهة Swagger لتعمل في مسار الجذر المباشر (`/`) سواء في بيئة التطوير أو الإنتاج (Production).

### 4. قاعدة البيانات (Database):
- ✅ استخدام **Entity Framework Core** مع **SQLite** (`Data Source=student_management.db`).
- ✅ تهيئة وإنشاء قاعدة البيانات تلقائياً عند أول تشغيل للمشروع (`EnsureCreated`).
- ✅ تضمين بيانات أولية تجريبية (Seeding Data):
  - حساب مسؤول افتراضي: البريد `admin@example.com` وكلمة المرور `Admin@123456`.
  - 3 طلاب مسجلين مسبقاً لاختبار جلب البيانات والبحث فور التشغيل.

---

## 📂 هيكل المشروع ومكوناته

```text
StudentManagementApi/
├── Controllers/
│   ├── AuthController.cs          # نقاط نهاية المصادقة (register, login, me)
│   └── StudentsController.cs      # عمليات CRUD للطلاب مع البحث والفلترة والترقيم
├── Data/
│   └── ApplicationDbContext.cs    # إعدادات EF Core والجداول والبيانات الأولية
├── DTOs/
│   ├── AuthDtos.cs                # كائنات نقل البيانات للمصادقة والتسجيل
│   └── StudentDtos.cs             # كائنات إدخال وإخراج وتصفح بيانات الطلاب
├── Models/
│   ├── User.cs                    # كائن المستخدم
│   └── Student.cs                 # كائن الطالب
├── Services/
│   ├── IPasswordHasherService.cs  # واجهة وتطبيق تشفير كلمات المرور (BCrypt)
│   └── ITokenService.cs           # واجهة وتطبيق توليد وتوقيع رموز JWT
├── appsettings.json               # إعدادات الاتصال ومفتاح التشفير JWT
├── Program.cs                     # نقطة الانطلاق وإعداد الخدمات والـ Pipeline
├── Dockerfile                     # ملف بناء الحاوية للنشر على Render
├── render.yaml                    # ملف الإعداد التلقائي لـ Render
├── StudentManagementApi.csproj    # تبعيات وحزم المشروع (.NET 8)
└── README.md                      # هذا الدليل التوثيقي
```

---

## 📡 نقاط النهاية (API Endpoints) والتوثيق

### 🔐 1. Auth Endpoints:
| الطريقة (Method) | المسار (Path) | الحماية | الوصف والردود |
| :--- | :--- | :--- | :--- |
| `POST` | `/api/auth/register` | عام | تسجيل حساب جديد (`201 Created` / `409 Conflict`) |
| `POST` | `/api/auth/login` | عام | تسجيل الدخول واستلام التوكن (`200 OK` / `401 Unauthorized`) |
| `GET` | `/api/auth/me` | `[Authorize]` | قراءة الـ Claims الخاصة بالمستخدم الحالي (`200 OK`) |

### 🎓 2. Students Endpoints:
| الطريقة (Method) | المسار (Path) | الحماية | الوصف والردود |
| :--- | :--- | :--- | :--- |
| `GET` | `/api/students` | `[Authorize]` | جلب الطلاب مع `search`, `department`, `page`, `pageSize` |
| `GET` | `/api/students/{id}` | `[Authorize]` | تفاصيل طالب معين (`200 OK` / `404 Not Found`) |
| `POST` | `/api/students` | `[Authorize]` | إضافة طالب (`201 Created` مع `Location` / `409 Conflict`) |
| `PUT` | `/api/students/{id}` | `[Authorize]` | تعديل طالب (`200 OK` / `404 Not Found` / `409 Conflict`) |
| `DELETE` | `/api/students/{id}` | `[Authorize]` | حذف طالب (`204 No Content` / `404 Not Found`) |

---

## 🧪 خطوات تجربة واختبار النظام عبر Swagger UI

1. افتح رابط المشروع المباشر في المتصفح (مثلاً: `https://your-app.onrender.com/` أو محلياً `http://localhost:5000/`).
2. ستفتح واجهة **Swagger UI** التفاعلية مباشرة في الصفحة الرئيسية.
3. **تسجيل الدخول**:
   - افتح نقطة `POST /api/auth/login`.
   - انقر على **Try it out** واستخدم البيانات الافتراضية:
     ```json
     {
       "email": "admin@example.com",
       "password": "Admin@123456"
     }
     ```
   - اضغط **Execute**.
   - انسخ قيمة الـ `token` الظاهرة في الاستجابة (بدون علامات الاقتباس).
4. **تفعيل المصادقة في Swagger**:
   - اصعد إلى أعلى الصفحة وانقر على زر **Authorize 🔓** (زر القفل الأخضر).
   - في خانة `Value`، اكتب: `Bearer YOUR_COPIED_TOKEN` (أو الصق التوكن مباشرة).
   - انقر على **Authorize** ثم **Close**. سيتحول القفل إلى مغلق 🔒.
5. **اختبار نقطة `/api/auth/me`**:
   - توجه إلى `GET /api/auth/me` واضغط **Try it out** ثم **Execute**.
   - ستظهر استجابة `200 OK` محتوية على بيانات حسابك والـ Claims المقروءة مباشرة من التوكن.
6. **اختبار عمليات الطلاب (Students CRUD)**:
   - `GET /api/students`: اضغط Execute لاستعراض الطلاب الثلاثة المضافين مبدئياً، أو جرب كتابة اسم في خانة `search` لتجربة البحث، أو `department` للتصفية.
   - `POST /api/students`: جرب إضافة طالب جديد وتأكد من ظهور رمز `201 Created` وظهور رابط السجل الجديد في الـ `Headers (Location)`.
   - `PUT /api/students/{id}`: عدل أحد الحقول واختبر الرد `200 OK`.
   - `DELETE /api/students/{id}`: احذف سجلاً واختبر الرد `204 No Content`.

---

## ☁️ دليل الاستضافة السحابية المجانية (Online Cloud Hosting)

اختر إحدى المنصات التالية لنشر الـ API والحصول على رابط حي لتقديمه في الواجب:

---

### 🚀 الخيار الأول: MonsterASP.NET (الأسهل والأسرع لـ ASP.NET Core)
منصة مجانية ممتازة مخصصة لتطبيقات ASP.NET Core:
1. توجه إلى [MonsterASP.NET](https://www.monsterasp.net) وسجل حساباً مجانياً.
2. أنشئ موقعاً جديداً (Free Web Site) واختر إصدار **.NET 8.0**.
3. قم بنشر مشروعك عبر ميزة **Web Deploy** أو تجهيز ملف مضغوط (Zip) لمجلد الـ Publish:
   - قم بتنفيذ الأمر التالي في مجلد المشروع لإنشاء مجلد النشر:
     ```bash
     dotnet publish -c Release -o ./publish
     ```
   - اضغط محتويات مجلد `publish` في ملف `publish.zip`.
   - من لوحة تحكم MonsterASP.NET، ادخل إلى **File Manager** ثم ارفع الملف وافتحه داخل مجلد `site/wwwroot`.
4. انسخ الرابط الممنوح لك (مثلاً: `https://studentapi.monsterasp.net/`)، وسيعمل رابط Swagger مباشرة!

---

### 🐳 الخيار الثاني: Render.com (مجاني بالكامل عبر Docker و GitHub)
Render توفر استضافة سحابية مجانية تدعم تشغيل حاويات Docker مباشرة، وتم تجهيز ملف `Dockerfile` في المشروع خصيصاً لها:
1. ارفع مجلد المشروع `StudentManagementApi` إلى مستودع عام على حسابك في **GitHub** (Public Repository).
2. ادخل إلى موقع [Render.com](https://render.com) وسجل دخولك بحساب GitHub.
3. انقر على **New +** ثم اختر **Web Service**.
4. اختر المستودع الخاص بك من القائمة (Connect Repository).
5. في صفحة الإعدادات:
   - **Name**: `student-management-api`
   - **Runtime**: اختر **Docker** (سيتعرف Render على `Dockerfile` تلقائياً).
   - **Instance Type**: اختر **Free**.
6. انقر على **Deploy Web Service**.
7. بعد اكتمال البناء (خلال 2-3 دقائق)، سيعطيك Render رابطاً حياً يبدأ بـ `https://...onrender.com`.
8. افتح الرابط في المتصفح، وستجد واجهة Swagger UI جاهزة وتعمل أونلاين ومتاحة لأي مقيّم!

---

### 🌐 الخيار الثالث: RunASP.NET أو Somee.com
1. قم بإنشاء حساب في [RunASP.NET](https://runasp.net) أو [Somee.com](https://somee.com).
2. أنشئ Package مجاني واختر نظام ASP.NET Core 8.
3. ارفع محتويات مجلد `publish` عبر **FTP** أو عبر **File Manager**.
4. ستحصل على رابط حي ومباشر للموقع يعمل على مدار الساعة.

---

## 💻 التشغيل المحلي وتثبيت بيئة التطوير

في حال رغبت بتشغيل المشروع وتعديله على جهازك المحلي:
1. **تثبيت .NET 8 SDK**:
   - قم بتحميل .NET 8 SDK (LTS) الرسمي من مايكروسوفت:
     [Download .NET 8.0 SDK (x64) for Windows](https://dotnet.microsoft.com/en-us/download/dotnet/8.0)
2. **تشغيل المشروع**:
   - افتح موجه الأوامر (PowerShell أو Terminal) داخل مجلد المشروع:
     ```bash
     cd C:\Users\Ayman\.gemini\antigravity\scratch\StudentManagementApi
     ```
   - شغل الأمر:
     ```bash
     dotnet run
     ```
   - افتح الرابط المعروض في الطرفية (عادة `http://localhost:5000` أو `https://localhost:7001`) وستفتح واجهة Swagger مباشرة.
