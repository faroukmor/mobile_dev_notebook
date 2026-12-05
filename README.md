# smartnote

**smartnote** هو تطبيق تدوين ملاحظات متعدد المنصات مبني باستخدام **Flutter**.
يمكنك إنشاء، تعديل، تصنيف، إضافة للمفضلة، البحث، وحذف الملاحظات محلياً في قاعدة بيانات SQLite.

واجهة التطبيق بلغة **الفرنسية**. يعمل على **أندرويد، iOS، ويندوز، لينكس، macOS، والويب**.

---

## 📱 لقطات شاشة للتطبيق

أضف لقطات شاشة للتطبيق أدناه:

| الشاشة الرئيسية | شاشة التحرير |
|-------------|---------------|
| ![Home](screenshots/home.png) | ![Editor](screenshots/editor.png) |

> استبدل `screenshots/home.png` و `screenshots/editor.png` بملفات الصور الفعلية الخاصة بك.

---

## ✨ المميزات

- ✍️ إنشاء ملاحظات جديدة مع عنوان ومحتوى
- ✏️ تعديل الملاحظات الموجودة وحذفها مع تأكيد
- ⭐ إضافة الملاحظات للمفضلة وعرضها في تبويب خاص (**Favoris**)
- 📂 تصنيف الملاحظات حسب فئات (Personnel، Études، Travail، Idées، أو بدون فئة)
- ➕ إضافة فئات جديدة من خلال واجهة المستخدم
- 🗑️ حذف الفئات مع بقاء الملاحظات بدون فئة
- 🔍 بحث مباشر عن طريق العنوان
- 🏷️ تصفية الملاحظات حسب الفئة باستخدام ChoiceChip
- 📊 عرض الملاحظات في وضع القائمة أو الشبكة (List/Grid)
- 💾 حفظ تفضيل العرض محلياً باستخدام `shared_preferences`
- 🌙 دعم الثيمات: نظامي، فاتح، غامق (مع ذاكرة تخزين محلية)
- 💬 جلب اقتباس عشوائي من واجهة برمجة تطبيقات خارجية باستخدام `http`
- 💾 قاعدة بيانات محلية SQLite (`notes.db`) مع `sqflite`
- 🖥️ دعم متعدد المنصات: أندرويد، iOS، ويندوز، لينكس، macOS، ويب
- 🎨 تصميم Material Design 3 مع ألوان مخصصة

---

## 📦依赖 (التبعيات)

متطلبات SDK:
- **Dart SDK**: `>=3.13.5 <4.0.0`
- **Flutter SDK**: `>=3.44.0`

### تثبيت جميع المكتبات بأمر واحد (PowerShell)

```powershell
flutter pub add sqflite sqflite_common sqflite_common_ffi sqflite_common_ffi_web path shared_preferences http
```

المكتبات الأساسية المستخدمة:
- `sqflite` — قاعدة بيانات SQLite
- `sqflite_common`, `sqflite_common_ffi`, `sqflite_common_ffi_web` — SQLite لسطح المكتب والويب
- `path` — مسارات الملفات
- `shared_preferences` — حفظ تفضيلات التطبيق محلياً
- `http` — عميل HTTP لجلب الاقتباسات العشوائية

---

## 📦 الاستImports المستخدمة في الكود المصدري

```dart
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common/sqflite.dart' show databaseFactory;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart'
    show databaseFactoryFfiWeb;
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'database/db.dart';
import 'database/init/db_init.dart';
import 'theme_settings.dart';
import 'editor_page.dart';
import 'note.dart';
```

---

## 🚀 الأوامر للتشغيل

```bash
# 1. استنساخ المشروع
git clone https://github.com/faroukmor/mobile_dev_notebook.git
cd mobile_dev_notebook

# 2. تثبيت التبعيات
flutter pub get

# 3. تشغيل التطبيق
flutter run

# 4. تشغيل على منصة محددة
flutter run -d android
flutter run -d ios
flutter run -d windows
flutter run -d linux
flutter run -d macos
flutter run -d web-server --web-port=8080

# 5. تحليل، اختبار، وتنسيق الكود
flutter analyze
flutter test
flutter format lib/ test/
```

---

## 🗄️ قاعدة البيانات

يستخدم التطبيق قاعدة بيانات SQLite محلية (`notes.db`) مع مكتبة `sqflite`.
يتم تهيئة قاعدة البيانات حسب المنصة:
- `lib/database/init/db_init_io.dart` — ويندوز، لينكس، macOS
- `lib/database/init/db_init_web.dart` — الويب
- `lib/database/init/db_init.dart` — يصدر المحسن المناسب حسب المنصة

يقوم `main.dart` باستدعاء `initDb()` قبل `runApp()`، بحيث تكون قاعدة البيانات جاهزة قبل عرض أي شاشة.

عند الإطلاق الأول، يتم إنشاء جداول `categories` و `notes` وإضافة الفئات الافتراضية الأربعة:
1. Personnel (شخصي)
2. Études (دراسات)
3. Travail (عمل)
4. Idées (أفكار)

---

## ▶️ طريقة الاستخدام

- اضغط على **+** لإنشاء ملاحظة جديدة
- اضغط على أي ملاحظة لتعديلها؛ اضغط ⭐ لإضافتها للمفضلة أو 🗑️ لحذفها
- ابحث حسب العنوان في شريط البحث الأعلى
- صفي حسب الفئات باستخدام الأزرار التفاعلية (Toutes، Personnel، Études، Travail، Idées)
- انتقل إلى تبويب **Favoris** في الشريط السفلي لعرض المفضلة
- اضغط على أيقونة الشبكة/القائمة لتغيير طريقة العرض
-غير الثيم من خلال قائمة الثيمات في الشريط العلوي (system / light / dark)
- أضف اقتباساً عشوائياً للملاحظة من زر "Citation" في شاشة التحرير

---

## 🧪 الاختبار والتحليل

```bash
flutter analyze
flutter test
```

---

بنيت بحب باستخدام [Flutter](https://flutter.dev/).
