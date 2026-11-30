# استوديو عبد فيث — Abdfaith Studio

> من الفكرة إلى صورة أو فيديو قصير جاهز، في شاشة واحدة — بدون عقد، وبدون بطاقة رسوميات، وبدون تعلّم أسابيع.

> From an idea to a finished image or short video, on one screen — no node graphs, no GPU, no weeks of learning.

---

## 🇸🇦 العربية

### ما هذا المشروع؟

**Abdfaith Studio** هو استوديو ويب بسيط وسهل للمبتدئين لإنشاء الصور والفيديوهات القصيرة بالذكاء الاصطناعي.

تكتب وصفًا واحدًا، تختار قالبًا جاهزًا، وتضغط «إنشاء» — فيحصل على معاينة جاهزة للمشاركة. لا توجد شاشات إعداد معقّدة، ولا رسوم بيانية للعقد (Node Graph)، ولا حاجة لجهاز قوي.

### لماذا هو أفضل للمبتدئين؟

| المشكلة الشائعة | الحل في Abdfaith Studio |
|---|---|
| أدوات احترافية تحتاج 40–60 ساعة تعلّم | قالب جاهز + وصف واحد = نتيجة في دقائق |
| تحتاج بطاقة رسوميات (GPU) قوية | المعالجة تتم في السحابة عبر مزوّد خارجي |
| لا تعمل جيدًا على الهاتف | تصميم Mobile-first — الهاتف أولًا |
| تبدأ من صفحة فارغة | معرض قوالب منسّق: ترويج منتج، مقطع اجتماعي، دراما قصيرة… |
| لا تعرف ماذا تكتب في الوصف | كل قالب يأتي بوصف جاهز قابل للتعديل |
| أعجبك فيديو وتريد نسخة مشابهة | زر «أعد صياغة هذا الفيديو» (Remake) يعيد توليده بوصف جديد |

> هذا المشروع **لا يبني نموذج ذكاء اصطناعي**، ولا ينسخ أي أداة موجودة. هو واجهة أصلية تُغلّف نماذج ومزوّدين مفتوحين خلف قوالب بسيطة.

### المزايا

- **شاشة واحدة:** الوصف ← القالب ← المعاينة. لا تنقّل بين صفحات.
- **معرض قوالب:** 10 قوالب أصلية على الأقل — ترويج منتج، مقطع اجتماعي، دراما قصيرة، طعام، عقارات، قصة أطفال، اقتباس تحفيزي، سفر، أزياء، دعوة فعالية.
- **تدفق الوصف ← المعاينة:** اكتب وصفك، شاهد تقدّم المهمة، واحصل على معاينة.
- **أعد صياغة هذا الفيديو (Remake):** خذ أي نتيجة سابقة، عدّل وصفها أو أسلوبها، وأعد توليدها بنقرة واحدة.
- **طابور بسيط (Queue):** مهامك مرتبة حسب الأولوية، مع حالة واضحة: بانتظار / قيد المعالجة / جاهز / فشل.
- **رصيد GPU السحابي (مفهوم مدفوع):** كل توليد يكلف رصيدًا. الخطة المجانية تمنح رصيدًا يوميًا، والخطط المدفوعة تمنح المزيد — **بدون أي كود دفع حقيقي في هذا الإصدار**، فقط نموذج الرصيد والحدود.
- **Mobile-first:** يعمل على الهاتف كما على الحاسوب، بأزرار كبيرة ونص واضح.
- **عربي أولًا:** الواجهة والقوالب بالعربية مع دعم الإنجليزية.

### البدء السريع

**المتطلبات:** Node.js 18+ فقط. لا حاجة لـ GPU.

```bash
# 1. انسخ الإعدادات
cp .env.example .env
# ضع مفتاح المزوّد في .env (اختياري — يعمل الوضع التجريبي بدونه)

# 2. ثبّت الاعتماديات
npm install

# 3. شغّل الخادم
npm start

# 4. افتح المتصفح
# http://localhost:3000
```

بدون مفتاح مزوّد، يعمل التطبيق في **الوضع التجريبي (Demo Mode)**: يُنشئ مهمة وهمية بتقدّم حقيقي ومعاينة نصية، لتجربة التدفق كاملًا دون أي تكلفة.

مع مفتاح مزوّد، عدّل `PROVIDER_BASE_URL` و`PROVIDER_MODEL_IMAGE` / `PROVIDER_MODEL_VIDEO` في `.env`، وسيتصل الخادم بالمزوّد بدلًا من الوضع التجريبي.

### كيف يعمل؟

```
المستخدم يكتب وصفًا + يختار قالبًا
        ↓
الواجهة (index.html + src/app.js) ترسل المهمة
        ↓
الخادم (server/index.js) يضعها في الطابور
        ↓
عامل الطابور يستدعي مزوّد النماذج عبر API (بمفتاح من .env)
        ↓
النتيجة تظهر في المعاينة، ويمكن «إعادة صياغتها»
```

انظر `ARCHITECTURE.md` للتفاصيل.

### هيكل المشروع

```
abdfaith-studio/
├── index.html            # الشاشة الواحدة
├── styles.css            # التصميم (Mobile-first)
├── src/
│   ├── app.js            # منطق الواجهة والطابور والمعاينة
│   ├── templates.js      # تحميل القوالب وعرضها
│   └── api.js            # استدعاءات API + الوضع التجريبي
├── data/
│   └── templates.json    # 10 قوالب أصلية
├── server/
│   └── index.js          # خادم Express + طابور + استدعاء المزوّد
├── package.json
├── .env.example
├── .gitignore
├── ARCHITECTURE.md
└── LICENSE
```

### خارطة الطريق

- **v0.1 (هذا الإصدار):** هيكل قابل للتشغيل، 10 قوالب، طابور في الذاكرة، وضع تجريبي، مفهوم الرصيد.
- **v0.2:** ربط مزوّد حقيقي واحد (صور أولًا)، حفظ النتائج، معرض «أعمالي».
- **v0.3:** توليد فيديو قصير فعلي، قوالب موسمية، مشاركة مباشرة.
- **v1.0:** حسابات مستخدمين، رصيد حقيقي، دفع اختياري عبر مزوّد دفع، تطبيق جوال (PWA).

### الرخصة

MIT — انظر ملف `LICENSE`. حقوق النشر © 2026 Abd Faith (abdfaith85).

---

## 🇬🇧 English

### What is this?

**Abdfaith Studio** is a beginner-friendly web studio for creating AI images and short videos.

Write one prompt, pick a ready-made template, press **Create** — and get a share-ready preview. No complex setup screens, no node graphs, no powerful computer required.

### Why is it better for beginners?

| The usual problem | The Abdfaith Studio answer |
|---|---|
| Pro tools need 40–60 hours to learn | A ready template + one prompt = a result in minutes |
| Needs a powerful GPU | Processing runs in the cloud via an external provider |
| Doesn't work well on a phone | Mobile-first design — phone first |
| You start from a blank page | A curated template gallery: product promo, social clip, short drama… |
| You don't know what to write | Every template ships with an editable starter prompt |
| You liked a video and want a similar one | **Remake this video** regenerates it with a new prompt or style |

> This project **does not build an AI model** and does not copy any existing tool. It is an original interface that wraps open models / providers behind simple templates.

### Features

- **One screen:** Prompt → Template → Preview. No page-hopping.
- **Template gallery:** 10+ original templates — product promo, social clip, short drama, food, real estate, kids' story, motivational quote, travel, fashion, event invite.
- **Prompt → preview flow:** Write your prompt, watch the job progress, get a preview.
- **Remake this video:** Take any past result, edit its prompt or style, regenerate in one click.
- **Simple queue:** Your jobs in order, with a clear status: queued / processing / ready / failed.
- **Cloud GPU credits (paid-tier concept):** Every generation costs credits. The free plan gives a daily allowance; paid plans give more — **no real payment code in this release**, only the credit model and limits.
- **Mobile-first:** Works on a phone as well as on a desktop, with large buttons and clear text.
- **Arabic-first:** UI and templates in Arabic, with English support.

### Quick start

**Requirements:** Node.js 18+ only. No GPU needed.

```bash
# 1. Copy the settings
cp .env.example .env
# Put your provider key in .env (optional — demo mode works without it)

# 2. Install dependencies
npm install

# 3. Start the server
npm start

# 4. Open your browser
# http://localhost:3000
```

Without a provider key, the app runs in **Demo Mode**: it creates a simulated job with real progress and a text preview, so you can try the whole flow at no cost.

With a provider key, set `PROVIDER_BASE_URL` and `PROVIDER_MODEL_IMAGE` / `PROVIDER_MODEL_VIDEO` in `.env` and the server will call the provider instead of demo mode.

### How it works

```
User writes a prompt + picks a template
        ↓
Frontend (index.html + src/app.js) submits the job
        ↓
Server (server/index.js) puts it in the queue
        ↓
Queue worker calls the model provider API (key from .env)
        ↓
Result appears in the preview, and can be remade
```

See `ARCHITECTURE.md` for details.

### Roadmap

- **v0.1 (this release):** Runnable skeleton, 10 templates, in-memory queue, demo mode, credit concept.
- **v0.2:** One real provider (images first), saved results, "My work" gallery.
- **v0.3:** Real short-video generation, seasonal templates, direct sharing.
- **v1.0:** User accounts, real credits, optional payment via a payment provider, mobile app (PWA).

### License

MIT — see `LICENSE`. Copyright © 2026 Abd Faith (abdfaith85).
