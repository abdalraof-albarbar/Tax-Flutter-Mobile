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
| `controllers/auth_controller.dart` | حالة الدخول: يستعيد، يدخل، يخرج |
| `view/app.dart` | يختار الشاشة حسب الحالة |

صفحة جديدة بعدين (مثلاً الزيارات) = `models/visit.dart` و`services/visit_service.dart` و`controllers/visit_controller.dart` و`view/visits_screen.dart`.
