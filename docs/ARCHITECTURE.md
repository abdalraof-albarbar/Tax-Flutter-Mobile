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
| `services/visit_service.dart` | زيارات المفتش: القائمة (كل الصفحات)، زيارة وحدة، تغيير الحالة |
| `services/report_service.dart` | المحضر: قراءة، إنشاء، المخالفات، رفع وتحميل الصور والمستندات |
| `services/location_service.dart` | GPS الهاتف: الإذن، الخدمة، قراءة موقع جديد |
| `controllers/auth_controller.dart` | حالة الدخول: يستعيد، يدخل، يخرج، وينهي الجلسة عند 401 |
| `controllers/session.dart` | اللي تشاركه الشاشات بعد الدخول (الخدمات والـ controllers) |
| `controllers/visits_controller.dart` | قائمة الزيارات وأرقام الرئيسية |
| `controllers/visit_controller.dart` | زيارة وحدة ومحضرها: بدء المعاينة، المخالفات، المرفقات، إنهاء الزيارة |
| `controllers/location_controller.dart` | جاهزية الموقع وشروط قبول القراءة (الدقة، العمر، الموقع الوهمي) |
| `view/app.dart` | يختار الشاشة حسب الحالة |
| `view/main_shell.dart` | الشريط السفلي: الرئيسية، المهام، المحاضر، حسابي |
| `view/theme.dart` | نظام التصميم: يصدّر الملفات الثلاثة التالية |
| `view/theme/tokens.dart` | الألوان بدرجات الأزرق (`AppColors`)، المسافات 4–40 (`AppSpacing`)، الزوايا، الظلال، مدد الحركة (تُلغى عند تقليل الحركة)، نقاط التجاوب |
| `view/theme/typography.dart` | سلّم الخطوط (`AppTypography`) بخط Noto Sans Arabic |
| `view/theme/app_theme.dart` | ثيم Material 3 المبني من القيم السابقة |
| `view/widgets/` | قطع مشتركة: بطاقات، شارة الحالة، حالات التحميل والخطأ، الخريطة |
| `view/widgets/layout.dart` | عرض المحتوى على الأجهزة اللوحية، شريط الإجراء السفلي، انتقال ناعم بين الحالات |
| `view/widgets/visit_hero.dart` | البطاقة الزرقاء للزيارة: المهمة التالية في الرئيسية وأعلى تفاصيل المهمة |
| `view/widgets/info_list.dart` | صفوف "الاسم والقيمة" في الحساب والتفاصيل والمحضر |
| `view/widgets/workflow_steps.dart` | خطوات الزيارة: بدء المعاينة ← تعبئة المحضر ← إنهاء الزيارة |

## سير العمل (كل خطوة route موجود في `routes/flutter.php`)

```mermaid
flowchart TD
  A[المهام: GET /visits] --> B[تفاصيل: GET /visits/id]
  B -->|بدء المعاينة: GPS| C[POST /visits/id/report]
  C --> D[المخالفات: PUT .../report/violations]
  C --> E[صور ومستندات: POST .../report/photos و documents]
  D --> F[إنهاء الزيارة: PATCH /visits/id status=مكتملة]
  E --> F
```
