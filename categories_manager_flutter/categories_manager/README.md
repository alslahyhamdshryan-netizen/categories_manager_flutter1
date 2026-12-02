# Categories Manager — Flutter Clean Architecture


## المتطلبات
- Flutter 3.22 أو أحدث (Dart 3.3+)
- اتصال بالإنترنت والوصول إلى API

## التشغيل
```bash
flutter pub get
flutter run \
  --dart-define=API_BASE_URL=https://testapi13.runasp.net \
  --dart-define=REGISTER_PATH=/api/Auth/register \
  --dart-define=LOGIN_PATH=/api/Auth/login \
  --dart-define=REFRESH_PATH=/api/Auth/refresh \
  --dart-define=CATEGORIES_PATH=/api/Categories
```

يمكن تعديل المسارات في `lib/main.dart` أو تمريرها عبر `--dart-define` حسب Swagger الخاص بالخادم.

## هيكل المشروع
```text
lib/
  core/
    errors/api_error_handler.dart
    network/dio_client.dart
    network/auth_interceptor.dart
    storage/token_storage_service.dart
  data/
    models/category_model.dart
    repositories/auth_repository.dart
    repositories/category_repository.dart
  domain/entities/category.dart
  presentation/
    auth/auth_controller.dart
    auth/auth_pages.dart
    categories/category_controller.dart
    categories/categories_page.dart
  routes/app_routes.dart
  main.dart
```

## نقاط API المهمة — يلزم مطابقتها مع Swagger
لم أتمكن من الوصول إلى الخادم من بيئة إنشاء المشروع، لذلك لا أستطيع تأكيد مخطط API الحي أو الادعاء بأن الطلبات اختُبرت عليه. وضعت المسارات الافتراضية التالية لتكون سهلة التعديل:

| الوظيفة | الافتراضي |
|---|---|
| Register | `POST /api/Auth/register` |
| Login | `POST /api/Auth/login` |
| Refresh | `POST /api/Auth/refresh` |
| Categories list/create | `GET/POST /api/Categories` |
| Category update/delete | `PUT/DELETE /api/Categories/{id}` |

### شكل الطلبات الافتراضي
- Register/Login: `{ "email": "...", "password": "..." }`
- Create/Update category: `{ "name": "..." }` (التحديث يرسل `id` أيضاً)
- Refresh: `{ "refreshToken": "..." }`

تتعرف استجابة تسجيل الدخول على أسماء الرموز الشائعة: `accessToken` أو `access_token` أو `token`، و`refreshToken` أو `refresh_token`. كما تتعامل قائمة الأقسام مع مصفوفة مباشرة أو غلاف `data` أو `items` أو `categories`، وحقول الاسم `name` أو `categoryName`.

**مهم:** إذا كان API الأسبوع الخامس يستخدم مسارات أو أسماء حقول مختلفة، غيّر القيم أعلاه ومفاتيح الطلب/الاستجابة في `AuthRepository` و`AuthInterceptor` و`CategoryRepository` لتطابق Swagger حرفياً. آلية Refresh تعتمد أن الخادم يقبل refresh token ويرجع access token جديداً؛ إن لم يوفر الخادم Refresh endpoint، اجعل `REFRESH_PATH` غير مستخدم واحذف مسار التجديد من `AuthInterceptor` أو نفّذ تسجيل خروج عند 401.

## ملاحظات تنفيذية
- `TokenStorageService` يحفظ accessToken وrefreshToken وuserEmail في GetStorage.
- `AuthInterceptor` يضيف Bearer token تلقائياً ويحاول تجديده مرة واحدة عند 401، ثم يعيد الطلب الأصلي.
- `ApiErrorHandler` يفكك أخطاء Dio وProblemDetails وأخطاء التحقق.
- `AuthGuardMiddleware` يمنع دخول صفحة الأقسام عند عدم وجود access token. وجود الرمز يحقق Auto-Login محلياً.
- `CategoryController` يوفر حالات التحميل والخطأ والفراغ والتحديث بالسحب للأسفل.

## اختبار البناء
نفّذ `flutter analyze` ثم `flutter run`. لم يتم تشغيل Flutter SDK أو اختبار اتصال API في بيئة إعداد هذا الأرشيف؛ لذلك يلزم تنفيذ التحقق على جهاز مثبت عليه Flutter ومطابقة Swagger قبل التسليم النهائي.
