# MOBILE.md — تطبيق الجوال (Android + iOS) — Abdfaith Studio Mobile

تطبيق Flutter واحد في `mobile/` يبني **Android و iOS** معًا، لنفس استوديو الويب — دون تعديل أي ملف ويب موجود.

> تفاصيل التطبيق الكاملة في `mobile/README.md` (عربي أولًا ثم إنجليزي).

---

## 🇸🇦 العربية

### ما الذي يضيفه تطبيق الجوال؟

نفس تجربة الويب على الهاتف، تطبيقًا أصليًا بأربع شاشات:

| الشاشة | المحتوى |
|---|---|
| الرئيسية (`lib/screens/home_screen.dart`) | معرض القوالب العشرة + الرصيد + حالة الوضع التجريبي |
| إنشاء (`lib/screens/create_screen.dart`) | الوصف + اختيار القالب + صورة/فيديو + النسبة + المدة + تقدّم + معاينة + «أعد صياغة هذا الفيديو» |
| مكتبتي (`lib/screens/library_screen.dart`) | النتائج والطابور والسجل (الأحدث أولًا) + إعادة الصياغة |
| الإعدادات (`lib/screens/settings_screen.dart`) | عنوان خادم الاستوديو + مفتاح المزوّد في التخزين الآمن |

### المتطلبات

- **Flutter SDK 3.22+** (Dart 3.4+) — [flutter.dev](https://flutter.dev/docs/get-started/install).
- **Android:** Android Studio + Android SDK + جهاز أو محاكي.
- **iOS:** **macOS + Xcode فقط** — لا يُبنى iOS على Windows أو Linux. ويحتاج CocoaPods وحساب Apple Developer للنشر على جهاز حقيقي أو App Store.
- **خادم الاستوديو:** Node.js 18+ — شغّله من جذر المشروع: `npm install && npm start` (على `http://localhost:3000`).

### التشغيل

```bash
# 1. شغّل الخادم أولًا (نافذة منفصلة، من جذر المشروع)
npm install && npm start

# 2. من mobile/
cd mobile
flutter pub get
flutter doctor
flutter run
```

**عنوان الخادم من هاتف حقيقي:** `localhost` على الهاتف يعني الهاتف نفسه. أدخل في الإعدادات عنوان IP لحاسوبك على نفس الشبكة، مثل `http://192.168.1.5:3000`. في محاكي Android استخدم `http://10.0.2.2:3000`.

### بناء Android

```bash
cd mobile
flutter build apk --release        # build/app/outputs/flutter-apk/app-release.apk
flutter build appbundle --release  # حزمة Google Play: build/app/outputs/bundle/release/app-release.aab
```

أو من Android Studio: افتح `mobile/android/` ← Build ← Generate Signed Bundle / APK. لا يوجد مفتاح توقيع في المشروع — أنشئ مفتاحك الخاص واحفظه خارج المشروع (`android/key.properties`).

### بناء iOS (macOS + Xcode فقط)

```bash
cd mobile
flutter build ios --release
# ثم افتح ios/Runner.xcworkspace في Xcode، اختر الـ Team، ثم Product ← Archive.
```

معرّف الحزمة: `com.abdfaith.studio` (غيّره في Xcode إن لزم).

### التكافؤ مع استوديو الويب (Feature parity)

| الميزة | الويب | الجوال |
|---|---|---|
| القوالب | 10 قوالب في `data/templates.json` | نفس القوالب العشرة — من `GET /api/templates`، ومضمّنة احتياطًا دون اتصال |
| الوصف ← المعاينة | شاشة واحدة | شاشة «إنشاء»: وصف + قالب + تقدّم + معاينة |
| إعادة الصياغة (Remake) | زر في المعاينة | زر في المعاينة وفي «مكتبتي» — `POST /api/remake/:id` |
| الطابور والسجل | قائمة الطابور | شاشة «مكتبتي» — `GET /api/queue` |
| الرصيد | عرض الرصيد | عرض الرصيد في «الرئيسية» — `GET /api/credits` |
| الوضع التجريبي | محاكاة دون مفتاح | محاكاة محلية دون خادم/مفتاح — تقدّم حقيقي + معاينة نصية |
| أنواع النتائج | صورة (1 رصيد) / فيديو قصير (5 رصيد) | نفس التكلفة والنوع والنسبة والمدة |
| حدود الوصف | 10–500 حرف | نفس الحدود (تحقق في التطبيق + في الخادم) |

التطبيق لا يولّد محليًا: هو واجهة تتحدث إلى خادم الاستوديو نفسه عبر نقاط `/api` نفسها (انظر `ARCHITECTURE.md`).

### عربي أولًا و RTL

- لغة التطبيق الافتراضية **العربية** (`Locale('ar')` في `lib/main.dart`) مع `Directionality` باتجاه RTL كامل وشريط تنقل سفلي بأربع شاشات.
- أسماء القوالب وأوصافها والرسائل بالعربية أولًا، مع الإنجليزية بين قوسين حيث تفيد.
- حقول الإدخال العربية باتجاه RTL؛ حقول العناوين والمفاتيح باتجاه LTR.
- `CFBundleDevelopmentRegion` في iOS مضبوط على `ar`، واسم التطبيق «استوديو عبد فيث».

### الوضع التجريبي (Demo Mode)

- **بدون خادم أو بدون مفتاح:** التطبيق يعمل بالوضع التجريبي — القوالب المضمّنة، تقدّم يتدرج حتى «جاهز»، ومعاينة نصية موسومة بوضوح بأنها تجريبية، دون أي تكلفة.
- **مع خادم + مفتاح:** أدخل عنوان الخادم في الإعدادات، وسيتصل التطبيق بالخادم الذي بدوره يتصل بالمزوّد (المفتاح في `.env` على الخادم). المفتاح الذي يُدخل في إعدادات التطبيق يُحفظ في التخزين الآمن للهاتف فقط (Keychain على iOS، Keystore على Android) ويُرسل إلى خادمك أنت فقط — **لا يوجد أي مفتاح مكتوب في الكود**.

### هيكل مجلد mobile/

```
mobile/
├── pubspec.yaml                  # http + flutter_secure_storage
├── lib/
│   ├── main.dart                 # عربي RTL + تنقّل بأربع شاشات
│   ├── models/template.dart      # القالب + القوالب العشرة المضمّنة
│   ├── models/job.dart           # المهمة (يطابق كائن الخادم)
│   ├── services/api_client.dart  # نقاط /api + الوضع التجريبي المحلي
│   ├── services/settings_service.dart  # الخادم + المفتاح في التخزين الآمن
│   └── screens/                  # home / create / library / settings
├── android/                      # Manifest + Gradle + MainActivity.kt + أيقونات
├── ios/                          # Info.plist + AppDelegate.swift + Xcode + Podfile
└── README.md                     # دليل التطبيق الكامل
```

### حدود الإصدار

- النتائج في ذاكرة الخادم (تُمسح بإعادة تشغيله)، كما في الويب.
- لا حفظ محلي دائم للنتائج بعد؛ السجل يُقرأ من الخادم.
- لا إشعارات عند اكتمال مهمة — الاستطلاع يجري أثناء فتح شاشة الإنشاء.
- الأيقونات صور مؤقتة بلون واحد — استبدلها بتصميم نهائي قبل النشر.
- لم يُجمَّع التطبيق هنا: الجهاز الذي أُنشئ فيه بلا Flutter SDK ولا Xcode — شغّل `flutter analyze` ثم `flutter build apk` و`flutter build ios` على جهاز التطوير قبل النشر.

---

## 🇬🇧 English

A single Flutter app in `mobile/` builds **both Android and iOS** for the same web studio — no existing web file was modified.

- **Requirements:** Flutter SDK 3.22+; Android Studio + SDK for Android; **macOS + Xcode only** for iOS (plus CocoaPods and an Apple Developer account for devices / App Store); Node.js 18+ for the studio server (`npm install && npm start`).
- **Run:** `cd mobile && flutter pub get && flutter run` (server first). From a real phone, enter your computer's LAN IP in Settings (e.g. `http://192.168.1.5:3000`); Android emulator uses `http://10.0.2.2:3000`.
- **Build Android:** `flutter build apk --release` or `flutter build appbundle --release` (or Android Studio → Generate Signed Bundle / APK). No signing key is included.
- **Build iOS:** `flutter build ios --release`, then open `ios/Runner.xcworkspace` in Xcode, pick your Team, Product → Archive. Bundle ID: `com.abdfaith.studio`.
- **Feature parity:** the same 10 templates (from `GET /api/templates`, bundled offline fallback), prompt → preview flow, Remake (`POST /api/remake/:id`), queue/history (`GET /api/queue`), credits (`GET /api/credits`), Demo Mode with no key, image (1 credit) / short video (5 credits), 10–500 character prompts — all through the same `/api` endpoints (see `ARCHITECTURE.md`).
- **Arabic-first RTL:** default locale `ar`, full RTL layout, Arabic template names and messages first; server URL / key fields are LTR.
- **Demo Mode & security:** works offline in Demo Mode (bundled templates, real progress, labelled text preview, no cost). No API key is hard-coded; the user-entered key lives only in secure storage (Keychain / Keystore) and is sent only to the user's own server.
- **Limits:** results live in server memory (as on the web); no permanent on-device result storage yet; no completion notifications (polling while the Create screen is open); app icons are solid-colour placeholders; the app was **not compiled here** (no Flutter SDK / Xcode on the authoring machine) — run `flutter analyze`, `flutter build apk`, and `flutter build ios` on a dev machine before release.
