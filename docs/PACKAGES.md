# الحزم

| الحزمة | الإصدار | ليش |
|---|---|---|
| `http` | ^1.6.0 | طلبات السيرفر ورفع الملفات (multipart) |
| `flutter_secure_storage` | ^10.3.4 | حفظ التوكن مشفّر (Android Keystore) |
| `material_ui` | ^1.14.0 | ودجات Material 3 والعربي و RTL |
| `geolocator` | ^14.2.0 | موقع المفتش (GPS) والخريطة أو طريق المحل مفتوح بس، مش تتبع في الخلفية |
| `flutter_map` + `latlong2` | ^8.4.0 / ^0.10.1 | الخريطة وخط الطريق، بخرائط Mapbox (توكن عام `pk.*`). الطريق نفسه من Mapbox Directions API بـ `http` |
| `image_picker` | ^1.2.4 | صور الأدلة من الكاميرا أو المعرض |
| `file_picker` | ^13.6.3 | مستندات PDF أو صور للمحضر |
| `flutter_lints` (dev) | ^5.0.0 | فحص الكود |

الخط: IBM Plex Sans Arabic (`assets/fonts`، رخصة OFL). ملف لكل وزن (400 و500 و600 و700)، وفيه حروف إنجليزية كمان، ويخدم بدون إنترنت.

ليش `flutter_map` ومش Mapbox SDK الرسمي؟ الرسمي native وإعداده وبناؤه أثقل.
`flutter_map` مكتوب بـ Dart بس، ويعرض نفس خرائط Mapbox بالتوكن العام.
