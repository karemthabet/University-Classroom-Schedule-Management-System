# إعداد الخطوط العربية - Arabic Fonts Setup

## المشكلة - Problem

النص العربي في ملفات PDF لم يكن يظهر بشكل صحيح لأنه لم يكن هناك خط عربي مناسب مدمج في المشروع.

Arabic text in PDF files was not displaying correctly because there was no proper Arabic font embedded in the project.

## الحل - Solution

تم تحديث الكود لاستخدام خط "Cairo" العربي. لإكمال الإعداد، تحتاج إلى إضافة ملفات الخطوط.

The code has been updated to use the "Cairo" Arabic font. To complete the setup, you need to add the font files.

## خطوات الإعداد - Setup Steps

### 1. تحميل الخطوط - Download Fonts

قم بتحميل خطوط Cairo و Poppins من المصادر التالية:

**Option A: من Google Fonts (الموصى به)**

- تحميل Cairo: https://fonts.google.com/download?family=Cairo
- تحميل Poppins: https://fonts.google.com/download?family=Poppins

**Option B: استخدام أداة سطر الأوامر**

```bash
# أنت بحاجة إلى أداة لتحميل الخطوط من Google Fonts
# أو قم بتنزيل الخطوط يدويًا من الموقع أعلاه
```

### 2. استخراج ملفات الخطوط - Extract Font Files

من داخل مجلد Fonts الذي حممته:

```
Cairo/ (or similar)
├── Cairo-Regular.ttf
├── Cairo-Bold.ttf
├── Cairo-SemiBold.ttf
└── ...

Poppins/ (or similar)
├── Poppins-Regular.ttf
├── Poppins-Bold.ttf
└── ...
```

### 3. نسخ الخطوط - Copy Font Files

انسخ ملفات الخطوط إلى مجلد `assets/fonts/` في المشروع:

```
university_hall_system/
└── assets/
    └── fonts/
        ├── Cairo-Regular.ttf
        ├── Cairo-Bold.ttf
        ├── Cairo-SemiBold.ttf
        ├── Poppins-Regular.ttf
        └── Poppins-Bold.ttf
```

### 4. التحقق من pubspec.yaml

تأكد من أن ملف `pubspec.yaml` يحتوي على القسم التالي:

```yaml
flutter:
  fonts:
    - family: Cairo
      fonts:
        - asset: assets/fonts/Cairo-Regular.ttf
        - asset: assets/fonts/Cairo-Bold.ttf
          weight: 700
        - asset: assets/fonts/Cairo-SemiBold.ttf
          weight: 600
    - family: Poppins
      fonts:
        - asset: assets/fonts/Poppins-Regular.ttf
        - asset: assets/fonts/Poppins-Bold.ttf
          weight: 700
```

### 5. تشغيل المشروع - Run the Project

```bash
flutter pub get
flutter run
```

## الملفات التي تم تحديثها - Updated Files

1. **lib/core/helper/pdf_helper.dart**
   - تم إضافة دالة `_loadArabicFont()` لتحميل خط Cairo
   - تم تحديث كل نصوص PDF العربية لاستخدام الخط المحمل
   - إضافة fallback للخطوط البديلة

2. **pubspec.yaml**
   - تم تفعيل قسم الخطوط (fonts section)
   - إضافة Cairo و Poppins كخطوط مدعومة

3. **assets/fonts/** (مجلد جديد)
   - مجلد للخطوط - ضع ملفات الخطوط هنا

## الميزات - Features

✅ دعم كامل للنصوص العربية في PDFs
✅ الاتجاه الصحيح للنصوص (RTL - Right-to-Left)
✅ تخزين مؤقت للخطوط (Font Caching) لتحسين الأداء
✅ fallback للخطوط البديلة في حالة الخطأ

## استكشاف الأخطاء - Troubleshooting

### إذا لم تظهر الخطوط بشكل صحيح:

1. تأكد من وجود ملفات الخطوط في `assets/fonts/`
2. قم بتشغيل `flutter clean` و `flutter pub get`
3. أعد تشغيل التطبيق: `flutter run`

### إذا حصلت على خطأ عند توليد PDF:

```
Error loading Cairo font...
```

هذا يعني أن ملفات الخطوط غير موجودة. تأكد من اتباع الخطوات أعلاه.

## مراجع - References

- Google Fonts: https://fonts.google.com
- PDF Package: https://pub.dev/packages/pdf
- Flutter Fonts: https://flutter.dev/to/use-fonts
