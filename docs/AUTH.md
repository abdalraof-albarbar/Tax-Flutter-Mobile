# تسجيل الدخول والخروج

| العملية | الطلب |
|---|---|
| دخول | `POST /api/flutter/login` |
| مين أنا | `GET /api/flutter/me` |
| خروج | `POST /api/flutter/logout` |

```mermaid
flowchart TD
  A[فتح التطبيق] --> B{فيه توكن محفوظ؟}
  B -- لا --> L[شاشة الدخول]
  B -- نعم --> M[GET /me]
  M -- 200 --> H[الرئيسية]
  M -- 401 / 403 --> D[مسح التوكن] --> L
  M -- شبكة / 500 --> R[التوكن يقعد + إعادة المحاولة]
  L -- دخول ناجح --> H
  H -- خروج 200 أو 401 --> D
  H -- خروج بدون شبكة --> H
```

- كلمة السر ما تنحفظش، والتوكن في `flutter_secure_storage`.
- رسائل السيرفر الإنجليزية تتحوّل لعربي في `auth_service.dart`.
- `must_change_password`: تظهر ملاحظة بس، لأن الباك إند ما فيهش رابط لتغيير كلمة السر.
- `http` مسموح في نسخة debug بس.

## ملاحظة على الباك إند
التطبيق يطلب `is_active` و`must_change_password` كـ `true/false`. على PostgreSQL يجوا هكا. على SQLite يجوا `1/0` والدخول يفشل برسالة "بيانات المستخدم غير صالحة". الحل في الباك إند، في `User`:

```php
protected $casts = ['password' => 'hashed', 'is_active' => 'boolean', 'must_change_password' => 'boolean'];
```

## التحقق (2026-12-06)
- `flutter analyze`: ما فيش مشاكل. `flutter test`: 21 اختبار نجح.
- كلاسات التطبيق جُربت مع Laravel محلي (SQLite يرجّع booleans زي PostgreSQL): رفض المشرف، الحساب الموقوف، كلمة سر غلط، دخول المفتش، استعادة الجلسة، الخروج، ورفض التوكن القديم.
- **ما اتجربش** على تليفون أو emulator، ولا مع سيرفر منشور.
