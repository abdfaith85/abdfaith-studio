/// نموذج القالب — يطابق حقول `data/templates.json` في استوديو الويب.
/// Template model — mirrors the fields in `data/templates.json`.
class StudioTemplate {
  final String id;
  final String nameAr;
  final String nameEn;
  final String descriptionAr;
  final String descriptionEn;
  final String category;
  final String kind; // 'image' أو 'video'
  final String aspect; // مثل '1:1' أو '9:16'
  final int durationSeconds; // 0 للصور
  final String style;
  final int credits;

  const StudioTemplate({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.descriptionAr,
    required this.descriptionEn,
    required this.category,
    required this.kind,
    required this.aspect,
    required this.durationSeconds,
    required this.style,
    required this.credits,
  });

  factory StudioTemplate.fromJson(Map<String, dynamic> json) {
    return StudioTemplate(
      id: json['id'] as String? ?? '',
      nameAr: json['nameAr'] as String? ?? '',
      nameEn: json['nameEn'] as String? ?? '',
      descriptionAr: json['descriptionAr'] as String? ?? '',
      descriptionEn: json['descriptionEn'] as String? ?? '',
      category: json['category'] as String? ?? '',
      kind: json['kind'] as String? ?? 'image',
      aspect: json['aspect'] as String? ?? '1:1',
      durationSeconds: (json['durationSeconds'] as num?)?.toInt() ?? 0,
      style: json['style'] as String? ?? '',
      credits: (json['credits'] as num?)?.toInt() ?? 1,
    );
  }

  bool get isVideo => kind == 'video';

  /// قالبان متساويان إن كان لهما نفس المعرّف — مهم لقائمة القوالب
  /// المنسدلة، حيث قد تأتي النسخة المختارة من الخادم والعناصر من
  /// القائمة المضمّنة (أو العكس).
  @override
  bool operator ==(Object other) =>
      other is StudioTemplate && other.id == id;

  @override
  int get hashCode => id.hashCode;

  /// الاسم المعروض أولًا بالعربية، مع الإنجليزية بين قوسين عند توفرها.
  String get displayName => nameEn.isEmpty ? nameAr : '$nameAr ($nameEn)';

  /// نفس القوالب العشرة في استوديو الويب — نسخة احتياطية محلية تُستخدم
  /// فقط عندما يتعذّر الوصول إلى الخادم (GET /api/templates).
  /// The same 10 templates as the web studio — local fallback only,
  /// used when the server cannot be reached.
  static const List<StudioTemplate> bundled = [
    StudioTemplate(
      id: 'product-promo', nameAr: 'ترويج منتج', nameEn: 'Product Promo',
      descriptionAr: 'صورة إعلان نظيفة لمنتجك على خلفية بسيطة مع إضاءة استوديو.',
      descriptionEn: 'A clean ad image of your product on a simple background with studio lighting.',
      category: 'marketing', kind: 'image', aspect: '1:1', durationSeconds: 0,
      style: 'studio product photo, soft light', credits: 1,
      // الوصف الجاهز الكامل يأتي من الخادم؛ هذه نسخة مختصرة للاستخدام دون اتصال.
    ),
    StudioTemplate(
      id: 'social-clip', nameAr: 'مقطع اجتماعي', nameEn: 'Social Clip',
      descriptionAr: 'فيديو عمودي قصير وجاهز للنشر، يبدأ بجملة تجذب الانتباه.',
      descriptionEn: 'A short vertical video, ready to post, opening with a hook line.',
      category: 'social', kind: 'video', aspect: '9:16', durationSeconds: 10,
      style: 'vertical, energetic, bright colours', credits: 5,
    ),
    StudioTemplate(
      id: 'short-drama', nameAr: 'دراما قصيرة', nameEn: 'Short Drama',
      descriptionAr: 'مشهد درامي قصير بشخصية واحدة ومفاجأة صغيرة في النهاية.',
      descriptionEn: 'A short drama scene with one character and a small twist at the end.',
      category: 'story', kind: 'video', aspect: '9:16', durationSeconds: 15,
      style: 'cinematic, warm light, shallow depth of field', credits: 5,
    ),
    StudioTemplate(
      id: 'food-reel', nameAr: 'وصفة وطعام', nameEn: 'Food Reel',
      descriptionAr: 'لقطة طعام شهية بحركة بطيئة وبخار يتصاعد — مثالية للوصفات.',
      descriptionEn: 'A delicious food shot in slow motion with rising steam — perfect for recipes.',
      category: 'food', kind: 'video', aspect: '9:16', durationSeconds: 10,
      style: 'food photography, steam, warm tones', credits: 5,
    ),
    StudioTemplate(
      id: 'real-estate-tour', nameAr: 'جولة عقارية', nameEn: 'Real Estate Tour',
      descriptionAr: 'جولة هادئة داخل شقة أو منزل مضيء، تُظهر المساحة والتصميم.',
      descriptionEn: 'A calm tour inside a bright flat or house, showing the space and design.',
      category: 'business', kind: 'video', aspect: '16:9', durationSeconds: 15,
      style: 'bright interior, smooth camera move', credits: 5,
    ),
    StudioTemplate(
      id: 'kids-story', nameAr: 'قصة أطفال', nameEn: 'Kids Story',
      descriptionAr: 'مشهد قصة أطفال ملوّن وودود، بشخصية ثابتة يمكن إعادة استخدامها.',
      descriptionEn: "A colourful, friendly kids' story scene with a character you can reuse.",
      category: 'story', kind: 'image', aspect: '16:9', durationSeconds: 0,
      style: "children's book illustration, soft colours", credits: 1,
    ),
    StudioTemplate(
      id: 'motivational-quote', nameAr: 'اقتباس تحفيزي', nameEn: 'Motivational Quote',
      descriptionAr: 'صورة عمودية هادئة بخلفية طبيعية ومساحة واضحة لنص الاقتباس.',
      descriptionEn: 'A calm vertical image with a nature background and clear space for quote text.',
      category: 'social', kind: 'image', aspect: '9:16', durationSeconds: 0,
      style: 'minimal, sunrise, calm', credits: 1,
    ),
    StudioTemplate(
      id: 'travel-teaser', nameAr: 'تشويقة سفر', nameEn: 'Travel Teaser',
      descriptionAr: 'لقطة سفر سينمائية قصيرة: مدينة أو طبيعة تتحرك فيها الكاميرا ببطء.',
      descriptionEn: 'A short cinematic travel shot: a city or landscape with a slow camera move.',
      category: 'travel', kind: 'video', aspect: '9:16', durationSeconds: 10,
      style: 'cinematic travel, golden hour', credits: 5,
    ),
    StudioTemplate(
      id: 'fashion-lookbook', nameAr: 'إطلالة أزياء', nameEn: 'Fashion Lookbook',
      descriptionAr: 'صورة أزياء أنيقة بإضاءة استوديو وخلفية محايدة تبرز الملابس.',
      descriptionEn: 'An elegant fashion photo with studio light and a neutral background that shows the outfit.',
      category: 'fashion', kind: 'image', aspect: '3:4', durationSeconds: 0,
      style: 'fashion editorial, neutral background', credits: 1,
    ),
    StudioTemplate(
      id: 'event-invite', nameAr: 'دعوة فعالية', nameEn: 'Event Invite',
      descriptionAr: 'بطاقة دعوة احتفالية بألوان دافئة ومساحة واضحة لاسم الفعالية وتاريخها.',
      descriptionEn: 'A festive invitation card in warm colours with clear space for the event name and date.',
      category: 'marketing', kind: 'image', aspect: '1:1', durationSeconds: 0,
      style: 'festive, warm, elegant', credits: 1,
    ),
  ];

  /// الوصف الجاهز (starter prompt) لكل قالب — يُملأ في صندوق الوصف عند
  /// اختيار القالب، تمامًا كما في `src/templates.js` في الويب.
  /// Starter prompts are fetched from the server when online; the short
  /// Arabic starters below are the offline fallback.
  static const Map<String, String> starterPromptsAr = {
    'product-promo': 'صورة إعلان لمنتج: كوب قهوة سيراميك أبيض على طاولة خشبية فاتحة، خلفية بيج هادئة، إضاءة استوديو ناعمة، مساحة فارغة أعلى الصورة للنص',
    'social-clip': 'مقطع عمودي قصير: شاب يبتسم وهو يفتح علبة منتج جديد في غرفة مضيئة، كاميرا ثابتة، ألوان زاهية، حركة طبيعية، يبدأ بلقطة قريبة على المنتج',
    'short-drama': 'مشهد درامي قصير: فتاة تجلس قرب نافذة في المساء تمسك رسالة قديمة، إضاءة دافئة خافتة، كاميرا تقترب ببطء، تعبير وجه يتغير من الحزن إلى الابتسامة',
    'food-reel': 'لقطة طعام: طبق معكرونة بالصلصة الحمراء يتصاعد منه البخار، لقطة علوية قريبة، حركة بطيئة، ألوان دافئة، خلفية مطبخ خشبية',
    'real-estate-tour': 'جولة عقارية: غرفة معيشة واسعة ومشرقة بنوافذ كبيرة وأثاث حديث بسيط، كاميرا تتحرك ببطء من الباب نحو النافذة، إضاءة نهارية طبيعية',
    'kids-story': 'رسم قصة أطفال: ولد صغير يرتدي قبعة رائد فضاء يقف أمام كوكب كبير ملوّن، نجوم مضيئة حوله، أسلوب رسم كتب أطفال ناعم وألوان دافئة',
    'motivational-quote': 'صورة تحفيزية: شروق شمس فوق جبال هادئة وضباب خفيف، ألوان ذهبية ناعمة، مساحة سماء واسعة فارغة في الأعلى لكتابة اقتباس',
    'travel-teaser': 'لقطة سفر: شاطئ هادئ وقت الغروب، أمواج تتحرك ببطء، كاميرا ترتفع قليلًا فوق الماء، ألوان ذهبية وبرتقالية، شعور بالهدوء والمغامرة',
    'fashion-lookbook': 'صورة أزياء: عارضة ترتدي معطفًا بيجًا أنيقًا تقف أمام خلفية رمادية محايدة، إضاءة استوديو ناعمة، وضعية طبيعية واثقة، تركيز على تفاصيل القماش',
    'event-invite': 'بطاقة دعوة: طاولة احتفال أنيقة بأضواء ذهبية وورود بيضاء، خلفية داكنة دافئة، مساحة فارغة في المنتصف لاسم الفعالية والتاريخ',
  };
}
