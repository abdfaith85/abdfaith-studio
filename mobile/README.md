# تطبيق استوديو عبد فيث للجوال — Abdfaith Studio Mobile

> تطبيق Flutter واحد يبني **Android و iOS** معًا، لنفس استوديو الويب — نفس القوالب العشرة، نفس الطابور، نفس الوضع التجريبي.

---

## 🇸🇦 العربية

### ما هذا؟

نسخة الجوال من **استوديو عبد فيث**: من الفكرة إلى صورة أو فيديو قصير جاهز، في تطبيق عربي أولًا (RTL) بأربع شاشات:

| الشاشة | ما فيها |
|---|---|
| **الرئيسية** | معرض القوالب العشرة + الرصيد + حالة الوضع التجريبي |
| **إنشاء** | الوصف + اختيار القالب + نوع النتيجة (صورة/فيديو) + النسبة + المدة + شريط تقدّم + معاينة + «أعد صياغة هذا الفيديو» |
| **مكتبتي** | النتائج والطابور والسجل (الأحدث أولًا) مع زر إعادة الصياغة |
| **الإعدادات** | عنوان خادم الاستوديو + مفتاح المزوّد (يُحفظ في التخزين الآمن فقط) |

### كيف يعمل؟

التطبيق **لا يولّد محليًا** ولا يحتوي أي مفتاح. هو واجهة جوال تتحدث إلى **خادم استوديو الويب نفسه** عبر نفس نقاط النهاية (`GET /api/templates`، `POST /api/generate`، `GET /api/jobs/:id`، `GET /api/queue`، `POST /api/remake/:id`، `GET /api/credits`) — انظر `../ARCHITECTURE.md`.

- **بدون خادم / بدون مفتاح:** يعمل في **الوضع التجريبي (Demo Mode)** — قوالب مضمّنة، تقدّم حقيقي، ومعاينة نصية، دون أي تكلفة. تمامًا كما في الويب.
- **مع خادم + مفتاح:** شغّل خادم الويب مع مفتاح مزوّد، وأدخل عنوان الخادم في الإعدادات، وستصلك نتائج حقيقية.

### المتطلبات

- **Flutter SDK 3.22+** (ومعه Dart 3.4+) — من [flutter.dev](https://flutter.dev/docs/get-started/install).
- **Android:** Android Studio + Android SDK + جهاز أو محاكي. ملف `android/local.properties` يُنشئه `flutter doctor` / Android Studio (لا يُرفق مع المشروع).
- **iOS:** **macOS + Xcode فقط** (لا يُبنى iOS على Windows/Linux) + حساب Apple Developer للنشر على جهاز حقيقي أو App Store. CocoaPods يُثبَّت عبر `sudo gem install cocoapods` أو Homebrew.
- **خادم الاستوديو:** Node.js 18+ في مجلد المشروع الأب (`npm install && npm start`).

### التشغيل والتطوير

```bash
# 1. شغّل خادم الويب أولًا (في نافذة طرفية منفصلة، من جذر المشروع)
cd .. && npm install && npm start
# الخادم على http://localhost:3000

# 2. من هنا (mobile/)
flutter pub get
flutter doctor        # تأكد أن Android و/أو iOS جاهزان

# 3. شغّل على جهاز متصل أو محاكي
flutter run
# أو حدد الجهاز: flutter run -d <device-id>   (اعرض الأجهزة بـ flutter devices)
```

**مهم — عنوان الخادم من هاتف حقيقي:** `localhost` على الهاتف يعني الهاتف نفسه، لا حاسوبك. أدخل في الإعدادات عنوان IP لحاسوبك على نفس شبكة Wi-Fi، مثل `http://192.168.1.5:3000`، وتأكد أن جدار الحماية يسمح بالمنفذ 3000. (في المحاكي: Android يستخدم `http://10.0.2.2:3000` للوصول إلى حاسوبك.)

### بناء Android

```bash
# APK للتجربة والتثبيت المباشر
flutter build apk --release
# الملف: build/app/outputs/flutter-apk/app-release.apk

# أو حزمة متجر Google Play
flutter build appbundle --release
# الملف: build/app/outputs/bundle/release/app-release.aab
```

أو من **Android Studio**: افتح مجلد `android/`، واختر Build ← Generate Signed Bundle / APK.

**توقيع الإصدار:** لا يوجد مفتاح توقيع في هذا المشروع أبدًا. أنشئ مفتاحك الخاص (`keytool -genkey ...`) واحفظه خارج المشروع، ثم اربطه في `android/key.properties` (ملف غير مرفق، وهو في `.gitignore`).

**اتصال http محلي (cleartext):** إصدار Android 9+ يمنع `http` غير المشفر افتراضيًا. للتجربة مع خادم محلي أضف `android:usesCleartextTraffic="true"` إلى `<application>` في `android/app/src/main/AndroidManifest.xml` في نسخة التطوير فقط، أو استخدم `https` للإنتاج.

### بناء iOS (يحتاج macOS + Xcode)

```bash
flutter build ios --release
# ثم افتح ios/Runner.xcworkspace في Xcode واختر جهازك ووقّع بـ Team الخاص بك.
```

أو من **Xcode مباشرة**: افتح `ios/Runner.xcworkspace` (وليس `.xcodeproj`)، اختر الـ Team في Signing & Capabilities، ثم Product ← Archive للنشر.

ملاحظات iOS:

- معرّف الحزمة: `com.abdfaith.studio` — غيّره في Xcode إن كان محجوزًا لحسابك.
- `NSAllowsLocalNetworking` في `Info.plist` يسمح بالاتصال بخادم محلي أثناء التطوير؛ للإنتاج استخدم `https`.
- الأيقونات الحالية صور مؤقتة بلون واحد — استبدلها بتصميم نهائي قبل النشر على App Store.

### هيكل مجلد mobile/

```
mobile/
├── pubspec.yaml                  # الاعتماديات: http + flutter_secure_storage
├── lib/
│   ├── main.dart                 # التطبيق: عربي RTL + شريط تنقل سفلي بأربع شاشات
│   ├── models/
│   │   ├── template.dart         # القالب + القوالب العشرة المضمّنة (احتياط دون اتصال)
│   │   └── job.dart              # المهمة (الحالة/التقدّم/النتيجة) — يطابق الخادم
│   ├── services/
│   │   ├── api_client.dart       # نفس نقاط /api + الوضع التجريبي المحلي
│   │   └── settings_service.dart # عنوان الخادم + المفتاح في التخزين الآمن
│   └── screens/
│       ├── home_screen.dart      # معرض القوالب + الرصيد
│       ├── create_screen.dart    # الوصف + القالب + إنشاء + تقدّم + معاينة
│       ├── library_screen.dart   # النتائج والطابور والسجل
│       └── settings_screen.dart  # الخادم + المفتاح
├── android/                      # إعدادات Android (Manifest + Gradle + MainActivity.kt)
└── ios/                          # إعدادات iOS (Info.plist + AppDelegate.swift + Xcode)
```

### الأمان

- **لا يوجد أي مفتاح API في الكود.** المفتاح يدخله المستخدم في الإعدادات ويُحفظ في التخزين الآمن (Keychain على iOS، Keystore على Android)، ويُرسل إلى خادم الاستوديو الخاص بالمستخدم فقط.
- كل الكود والواجهة أصلية — لا كود منسوخ ولا علامات تجارية لأي مشروع آخر.

### حدود الإصدار v0.1.0

- النتائج تعيش في ذاكرة الخادم (تُمسح بإعادة تشغيله)، كما في الويب.
- لا حفظ محلي دائم للنتائج في التطبيق بعد — السجل يُقرأ من `GET /api/queue`.
- لا إشعارات عند اكتمال مهمة — التطبيق يستطلع حالة المهمة أثناء فتح شاشة الإنشاء.
- لم يُجمَّع أو يُختبَر هنا — انظر «الحالة» أدناه.

### الحالة

لم يُبنَ هذا التطبيق على الجهاز الذي أُنشئ فيه (لا Flutter SDK ولا Xcode فيه). قبل النشر شغّل `flutter analyze` ثم `flutter build apk` و`flutter build ios` على جهاز التطوير.

---

## 🇬🇧 English

### What is this?

The mobile version of **Abdfaith Studio**: a single Flutter app that builds **both Android and iOS**, for the same web studio — same 10 templates, same queue, same Demo Mode.

Four screens: **Home** (10-template gallery + credits), **Create** (prompt + template + kind/aspect/duration + progress + preview + Remake), **Library** (results, queue, history), **Settings** (studio server URL + provider key in secure storage).

### How it works

The app does **not** generate locally and contains **no key**. It is a mobile frontend for the **same web-studio server**, using the same endpoints (`GET /api/templates`, `POST /api/generate`, `GET /api/jobs/:id`, `GET /api/queue`, `POST /api/remake/:id`, `GET /api/credits`) — see `../ARCHITECTURE.md`.

- **No server / no key:** **Demo Mode** — bundled templates, real progress, text preview, no cost. Same as the web.
- **Server + key:** run the web server with a provider key, enter the server URL in Settings, and get real results.

### Requirements

- **Flutter SDK 3.22+** (Dart 3.4+) — [flutter.dev](https://flutter.dev/docs/get-started/install).
- **Android:** Android Studio + Android SDK + a device or emulator.
- **iOS:** **macOS + Xcode only** (iOS cannot be built on Windows/Linux) + an Apple Developer account for a real device or the App Store. CocoaPods via `sudo gem install cocoapods` or Homebrew.
- **Studio server:** Node.js 18+ in the parent folder (`npm install && npm start`).

### Run

```bash
# 1. Start the web server first (separate terminal, project root)
cd .. && npm install && npm start   # http://localhost:3000

# 2. From here (mobile/)
flutter pub get
flutter doctor

# 3. Run on a connected device or emulator
flutter run
```

**From a real phone**, `localhost` means the phone itself. In Settings enter your computer's LAN IP, e.g. `http://192.168.1.5:3000`. (Android emulator: use `http://10.0.2.2:3000`.)

### Build Android

```bash
flutter build apk --release        # build/app/outputs/flutter-apk/app-release.apk
flutter build appbundle --release  # build/app/outputs/bundle/release/app-release.aab
```

Or in **Android Studio**: open `android/`, Build → Generate Signed Bundle / APK. No signing key is included — create your own and keep it out of the repo (`android/key.properties`, gitignored). Android 9+ blocks cleartext `http` by default; for local dev add `android:usesCleartextTraffic="true"` to `<application>` in the manifest, or use `https` in production.

### Build iOS (macOS + Xcode only)

```bash
flutter build ios --release
# Then open ios/Runner.xcworkspace in Xcode, pick your Team, Product → Archive.
```

Notes: bundle ID is `com.abdfaith.studio` (change it in Xcode if needed); `NSAllowsLocalNetworking` in `Info.plist` allows local-server access during development — use `https` in production; the bundled app icons are solid-colour placeholders — replace them before App Store submission.

### Security

No API key is in the code. The user enters the key in Settings; it is stored only in secure storage (Keychain on iOS, Keystore on Android) and sent only to the user's own studio server. All code and UI are original.

### License

MIT — see `../LICENSE`. Copyright © 2026 Abd Faith (abdfaith85).
