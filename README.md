# تطبيق المفتش (Tax mobile)

تطبيق Flutter للمفتشين، عربي ومن اليمين لليسار، مربوط بـ [Tax-backend](https://github.com/abdalraof-albarbar/Tax-backend).
المرحلة الحالية تشمل تسجيل الدخول والخروج والصفحة الرئيسية وحساب المفتش. شاشتا المهام والمحاضر بانتظار الربط بالخادم.

## التشغيل
عنوان السيرفر **لازم** يتبعث وقت التشغيل (ما فيش قيمة افتراضية):

```powershell
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000
```

| وين تشغّل | العنوان |
|---|---|
| Android emulator، والباك إند على نفس الكمبيوتر | `http://10.0.2.2:8000` |
| تليفون حقيقي على نفس الشبكة | `http://<IP الكمبيوتر>:8000` (والباك إند `php artisan serve --host=0.0.0.0`) |
| سيرفر منشور | `https://...` (نسخة release ما تقبلش `http`) |

الحساب لازم يكون **مفتش** ومفعّل (يعمله الأدمن من `POST /api/react/registerInspector`).

## التحقق
```powershell
flutter analyze
flutter test
```

الشرح: [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) و[docs/AUTH.md](docs/AUTH.md).
