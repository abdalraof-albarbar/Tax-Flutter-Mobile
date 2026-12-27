# التقسيمة

```
lib/
  main.dart        يجمّع الأشياء مع بعضها ويشغّل التطبيق
  view/            الشاشات بس (ما فيهاش HTTP)
  controllers/     الـ business logic: شن يصير لما تضغط (ChangeNotifier)
  services/        الكلام مع العالم الخارجي: السيرفر وتخزين التوكن
  models/          شكل البيانات (User)
```

```mermaid
flowchart LR
  V[view] -->|ينادي| C[controllers]
  C -->|ينادي| S[services]
  S -->|HTTP| API[(Tax-backend)]
  S -->|secure storage| T[(token)]
  S -->|يبني| M[models]
  C -->|notifyListeners| V
```

القاعدة: كل طبقة تنادي اللي تحتها بس. الشاشة ما تعرفش شنو هو HTTP.

| الملف | دوره |
|---|---|
| `services/api_config.dart` | يقرا `API_BASE_URL` ويتأكد إنه صح |
| `services/api_client.dart` | يبعث الطلب ويقرا JSON ويحوّل الأخطاء لرسائل |
| `services/auth_service.dart` | `login` و`me` و`logout` |
| `services/token_storage.dart` | حفظ التوكن مشفّر على الجهاز |
| `services/visit_service.dart` | زيارات المفتش: القائمة (كل الصفحات)، زيارة وحدة، بدء الزيارة |
| `services/report_service.dart` | المحضر: قراءة، إنشاء، رفع وتحميل الصور والمستندات |
| `services/directions_service.dart` | الطريق للمحل من Mapbox Directions API |
| `services/location_service.dart` | GPS الهاتف: الإذن، الخدمة، قراءة موقع أو متابعته، وشروط قبول القراءة (`GpsFix.problem`) |
| `controllers/auth_controller.dart` | حالة الدخول: يستعيد، يدخل، يخرج، وينهي الجلسة عند 401 |
| `controllers/session.dart` | اللي تشاركه الشاشات بعد الدخول (الخدمات والـ controllers) |
| `controllers/visits_controller.dart` | قائمة الزيارات وأرقام الرئيسية |
| `controllers/visit_controller.dart` | زيارة وحدة ومحضرها: البدء، إنشاء المحضر، المرفقات |
| `controllers/route_controller.dart` | الطريق للمحل: موقع المفتش، المسافة، ومتى يظهر زر البدء |
| `controllers/location_controller.dart` | جاهزية الموقع (الإذن وخدمة GPS) |
| `models/geo.dart` | حساب المسافة بين نقطتين، وبين نقطة وخط الطريق |
| `view/app.dart` | يختار الشاشة حسب الحالة |
| `view/main_shell.dart` | الشريط السفلي: الرئيسية، المهام، المحاضر، حسابي |
| `view/theme.dart` | نظام التصميم: يصدّر الملفات الثلاثة التالية |
| `view/theme/tokens.dart` | الألوان بدرجات الأزرق (`AppColors`)، المسافات 4–40 (`AppSpacing`)، الزوايا، الظلال، مدد الحركة (تُلغى عند تقليل الحركة)، نقاط التجاوب |
| `view/theme/typography.dart` | سلّم الخطوط (`AppTypography`) بخط Noto Sans Arabic |
| `view/theme/app_theme.dart` | ثيم Material 3 المبني من القيم السابقة |
| `view/widgets/` | قطع مشتركة: بطاقات، شارة الحالة، حالات التحميل والخطأ، الخريطة |
| `view/widgets/layout.dart` | عرض المحتوى على الأجهزة اللوحية، شريط الإجراء السفلي، انتقال ناعم بين الحالات |
| `view/widgets/visit_hero.dart` | البطاقة الزرقاء للزيارة أعلى تفاصيل المهمة |
| `view/widgets/info_list.dart` | صفوف "الاسم والقيمة" في الحساب والتفاصيل والمحضر |
| `view/widgets/workflow_steps.dart` | خطوات الزيارة: بدء الزيارة ← تعبئة المحضر ← المراجعة |

## سير العمل (كل خطوة route موجود في `routes/flutter.php`)

```mermaid
flowchart TD
  A[المهام: GET /visits] --> B[تفاصيل: GET /visits/id]
  B -->|الذهاب إلى المحل| R[الخريطة: طريق Mapbox وموقع المفتش]
  R -->|50 م أو أقل: ابدأ الزيارة| S[POST /visits/id/start]
  S --> C[POST /visits/id/report]
  C --> E[صور ومستندات: POST .../report/photos و documents]
```

## الطريق إلى المحل
- `RouteController` يتابع الـ GPS والشاشة ظاهرة بس. لما تتسكر أو التطبيق يمشي للخلفية يوقف وينسى آخر موقع، ولما يرجع يقرا من جديد.
- القراءة الضعيفة أو القديمة أو الوهمية ما ينطلبش بيها طريق.
- المسافة لزر البدء **مباشرة** (نقطة لنقطة)، مش طول الشارع: المفتش ممكن يكون قدام المحل والطريق بالسيارة 300 م.
- الطريق ينطلب من Mapbox مرة وحدة، ويتعاود بس لو المفتش بعد عن الخط أكثر من 60 م، لأن الطلبات محسوبة. بعد أي خطأ المفتش يضغط "إعادة".
- الملاحة زي تطبيقات التوصيل: `NavigationMap` تتبع المفتش وتلف مع اتجاهه، و`TurnBanner` تعرض اللفة الجاية، و`RoutePanel` الوقت والمسافة الباقية ووقت الوصول. لو المفتش حرك الخريطة بيده توقف المتابعة لين يضغط "متابعة موقعي".
- `placeOnPath` تحسب كم مشى المفتش من الطريق، ومنها اللفة الجاية والباقي.
- الشاشة ما تطفاش والطريق مفتوح (`ScreenService` و`MainActivity.kt`)، لأن طفي الشاشة يوقف الـ GPS.
- من رد الزيارة: `business.latitude` و`business.longitude` و`start_radius_meters` (المسافة المسموحة للبدء). **السيرفر مازال ما يبعثهمش.** لو ناقص واحد منهم الشاشة تقولها، والسيرفر بس هو اللي يفحص المسافة.
- فحص التطبيق راحة للمفتش بس. الفحص الحقيقي في السيرفر داخل `start` (`ST_DWithin`).
