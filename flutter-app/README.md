# أوتو ماركت — Auto Market 🚗

تطبيق بيع وشراء سيارات جديدة ومستعملة (Android + iOS) بـ Flutter.

- **Clean Architecture حسب الميزات** · Riverpod · go_router · Supabase (Auth/Postgres/Storage/Realtime) · Firebase Messaging · freezed
- عربي RTL + إنجليزي · وضع فاتح وداكن · Material 3 (كحلي داكن + برتقالي) · خط Cairo
- **رسم هيكل تفاعلي**: كل قطعة أصلي / رشّ / معجون / مبدّل مع نسبة نظافة الهيكل
- فلترة كاملة، حفظ بحث مع تنبيه، مفضلة، مقارنة حتى 3 سيارات، محادثة داخلية، بيع على 4 خطوات مع مسودة وضغط صور (حتى 15)، إبلاغ وحظر، لوحة مدير

## 1) الإعدادات (مكان واحد)

كلّ ما يخص الهوية والدولة والعملات في ملف واحد:
`lib/core/config/app_config.dart`
- `appNameAr/appNameEn` — اسم التطبيق
- `countryCode / localCurrencyCode / usdToLocalRate` — الدولة والعملتان (افتراضي: SAR + USD بسعر 3.75)

## 2) قاعدة البيانات (Supabase)

1. أنشئ مشروعاً في [supabase.com](https://supabase.com)
2. الصق `supabase/schema.sql` في SQL Editor وشغّله (جداول + RLS + فهارس + بيانات أولية: 20 ماركة وأشهر الموديلات)
3. فعّل Auth: Email + Phone (SMS) من Dashboard → Authentication
4. اجعل نفسك مديراً: `update profiles set role='admin' where id = '<auth.uid>'` — الصلاحية من السيرفر فقط عبر RLS

## 3) التشغيل

```bash
flutter pub get
dart run build_runner build   # توليد freezed/json
flutter run \
  --dart-define=SUPABASE_URL=https://<project>.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=<anon-key>
```

بدون المفاتيح يعمل التطبيق بوضع تجريبي (بيانات وهمية) لمعاينة الواجهات.

## 4) الإشعارات (Firebase)

```bash
dart pub global activate flutterfire_cli
flutterfire configure   # يولّد firebase_options.dart وملفات المنصات
```
ثم فعّل `initFirebaseMessaging()` عند الإقلاع وأرسل التنبيهات من Supabase Edge Functions (saved_searches matching + رسائل جديدة).

## 5) الاختبارات والتحليل

```bash
flutter analyze
flutter test
```

## 6) النشر

- ⚠️ **إلزامي — علم dedup**: نسخة Flutter المستخدمة في البناء تُنتج snapshot
  بـ `no-dedup_instructions` افتراضيًا، ومحرك الإنتاج يرفضه فيقتل التطبيق فور
  الفتح (`Flag dedup_instructions is false in snapshot...`). ابنِ دائمًا بهذا العلم:
  ```bash
  flutter build apk --release --split-per-abi \
    --target-platform android-arm64,android-x64 \
    --extra-gen-snapshot-options=--dedup_instructions
  ```
  وتأكد من البصمة داخل الحزمة قبل التسليم:
  ```bash
  unzip -p <apk> lib/arm64-v8a/libapp.so | strings | grep SnapshotBuildId -A1
  # يجب أن تظهر: dedup_instructions  (وليس no-dedup_instructions)
  ```
- **Android**: `flutter build appbundle` ثم الرفع إلى Play Console (يحتاج حساب مطوّر + توقيع release)
- **iOS**: `flutter build ios` ثم Xcode → App Store Connect (يحتاج Apple Developer)

## البنية

```
lib/
  main.dart
  core/ config · theme · router · providers · supabase · widgets · utils
  features/
    home · search · car_details · sell · favorites · chat · profile · admin · cars (models)
supabase/schema.sql   ← كل الجداول + RLS + indexes + seed
test/app_test.dart    ← Unit tests (formatters, body-parts, model round-trip)
```

## الأمان

- RLS على كل جدول · المدير من `profiles.role` في السيرفر فقط
- لا مفاتيح سرية في التطبيق (anon key عام ومحمي بـ RLS)
- صور الإعلانات في Storage بمجلدات لكل مستخدم · حد 15 صورة + ضغط قبل الرفع
