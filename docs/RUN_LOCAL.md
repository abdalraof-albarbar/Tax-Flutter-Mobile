# تشغيل التطبيق (خادم منظومة الضرائب)

هذا المشروع لا يحتوي على عنوان خادم افتراضي داخل الكود (حسب قواعد المشروع).  
لتشغيله محليًا استخدم إعداد VS Code الجاهز أو الأمر التالي:

```powershell
cd C:\Users\HP\Tax-Flutter-Mobile
C:\Users\HP\flutter\bin\flutter.bat run --dart-define=API_BASE_URL=https://database.libyancode.com
```

ملاحظات:
- العنوان المستخدم هو عنوان API للسيرفر: `https://database.libyancode.com`
- التطبيق يعتمد على بيانات السيرفر/قاعدة البيانات فقط (لا بيانات وهمية).
