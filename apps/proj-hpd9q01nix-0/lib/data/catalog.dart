import 'package:flutter/material.dart';

import '../models/models.dart';
import 'library_texts.dart';

final List<Book> kBooks = <Book>[
  Book(
    id: 'fath',
    fullText: kFullTexts['fath'] ?? '',
    title: 'فتح الأندلس',
    author: 'جُرجي زيدان',
    categoryId: 'historical',
    description:
        'رواية تاريخية مشوّقة تحكي قصة عبور طارق بن زياد إلى الأندلس وسقوط مملكة القوط، وتنسج حول الوقائع الكبرى حكاية حب وانتقام وولاء. نص كامل يجمع بين متعة السرد وأمانة التاريخ.',
    era: 'رواية تاريخية',
    coverColors: const <Color>[Color(0xFF0B3C5D), Color(0xFFD9A441), Color(0xFF071C2D)],
    icon: Icons.castle_rounded,
    tags: const <String>['الأندلس', 'طارق بن زياد', 'تاريخ'],
    hasAudio: true,
  ),
  Book(
    id: 'kalila',
    fullText: kFullTexts['kalila'] ?? '',
    title: 'كليلة ودِمنة',
    author: 'عبد الله بن المقفع',
    categoryId: 'adab',
    description:
        'حكايات على ألسنة الحيوان، يسوقها ابن المقفع بأسلوب عذب لتكون مرآة للسياسة والأخلاق وطبائع البشر. عمل خالد يجمع الحكمة إلى المتعة، ويصلح لكل زمان.',
    era: 'القرن الثاني الهجري',
    coverColors: const <Color>[Color(0xFF7B1E3A), Color(0xFFC97B2E), Color(0xFF2C0B16)],
    icon: Icons.auto_stories_rounded,
    tags: const <String>['حكمة', 'سياسة', 'حكايات'],
    hasAudio: true,
  ),
  Book(
    id: 'hayy',
    fullText: kFullTexts['hayy'] ?? '',
    title: 'حي بن يقظان',
    author: 'ابن طفيل',
    categoryId: 'philosophy',
    description:
        'ينشأ حي وحده في جزيرة نائية، فيتعلم من الطبيعة والأحياء كيف يفكر ويتأمل، ثم يلتقي بالإنسان والتقاليد. رحلة فلسفية بديعة في البحث عن الحقيقة.',
    era: 'القرن السادس الهجري',
    coverColors: const <Color>[Color(0xFF0F3D3E), Color(0xFF2A9D8F), Color(0xFF061B1C)],
    icon: Icons.self_improvement_rounded,
    tags: const <String>['فلسفة', 'تأمل', 'العقل'],
    hasAudio: true,
  ),
  Book(
    id: 'zaynab',
    fullText: kFullTexts['zaynab'] ?? '',
    title: 'زينب',
    author: 'محمد حسين هيكل',
    categoryId: 'novel',
    description:
        'رواية ريفية مؤثرة تصور حب زينب وحسن في مواجهة التقاليد والطبقات، وتفتح نافذة على الحياة المصرية مطلع القرن العشرين. من أوائل الروايات العربية الحديثة وأكثرها صدقًا.',
    era: '1914',
    coverColors: const <Color>[Color(0xFF1F4E3D), Color(0xFFA7C957), Color(0xFF0A2118)],
    icon: Icons.menu_book_rounded,
    tags: const <String>['روايات', 'الريف', 'حب'],
    hasAudio: true,
  ),
  Book(
    id: 'tawq',
    fullText: kFullTexts['tawq'] ?? '',
    title: 'طوق الحمامة',
    author: 'علي بن حزم الأندلسي',
    categoryId: 'adab',
    description:
        'رسالة أندلسية رفيعة في الحب وأحواله، يشرح فيها ابن حزم علامات الهوى وأنواعه ووصاياه، ويمزج بين التجربة الشخصية وحكايات الناس. نص كامل في أدب النفس والمشاعر.',
    era: 'القرن الخامس الهجري',
    coverColors: const <Color>[Color(0xFF5B1A3C), Color(0xFFD46A8C), Color(0xFF240B1B)],
    icon: Icons.favorite_rounded,
    tags: const <String>['حب', 'أدب', 'الأندلس'],
  ),
  Book(
    id: 'ghufran',
    fullText: kFullTexts['ghufran'] ?? '',
    title: 'رسالة الغفران',
    author: 'أبو العلاء المعري',
    categoryId: 'adab',
    description:
        'رحلة خيالية مدهشة إلى الجنة والنار، يلتقي فيها الراوي بالشعراء واللغويين ويحاورهم في الأدب والدين. عمل فريد يمزج السخرية بالخيال الخصب والفكر العميق.',
    era: 'القرن الخامس الهجري',
    coverColors: const <Color>[Color(0xFF1E2A78), Color(0xFF6C63FF), Color(0xFF0C1130)],
    icon: Icons.auto_awesome_rounded,
    tags: const <String>['خيال', 'أدب', 'رحلة'],
    hasAudio: true,
  ),
  Book(
    id: 'layali',
    fullText: kFullTexts['layali'] ?? '',
    title: 'ألف ليلة وليلة',
    author: 'تراث شعبي',
    categoryId: 'adab',
    description:
        'حكايات شهرزاد التي أسرت العالم، من الملك شهريار إلى علي بابا وعلاء الدين والسندباد. النسخة الكاملة كما قدمتها مؤسسة هنداوي، من التمهيد إلى خاتمة الليالي.',
    era: 'تراث عربي',
    coverColors: const <Color>[Color(0xFF6A1B00), Color(0xFFF2A541), Color(0xFF280A04)],
    icon: Icons.nights_stay_rounded,
    tags: const <String>['حكايات', 'خيال', 'شهرزاد'],
    hasAudio: true,
  ),
  Book(
    id: 'abarat',
    fullText: kFullTexts['abarat'] ?? '',
    title: 'العبرات',
    author: 'مصطفى لطفي المنفلوطي',
    categoryId: 'stories',
    description:
        'قصص قصيرة تفيض باللوعة والعطف على الضعفاء، من اليتيم إلى الحجاب والضحية وغرناطة. أسلوب المنفلوطي الشجي يجعل كل قصة مرآة للرحمة والجمال.',
    era: 'مطلع القرن العشرين',
    coverColors: const <Color>[Color(0xFF2C0735), Color(0xFF7B2CBF), Color(0xFF12021A)],
    icon: Icons.format_quote_rounded,
    tags: const <String>['قصص', 'تراجيديا', 'رحمة'],
  ),
  Book(
    id: 'nabi',
    fullText: kFullTexts['nabi'] ?? '',
    title: 'النبي',
    author: 'جبران خليل جبران',
    categoryId: 'philosophy',
    description:
        'المصطفى يودع مدينة أورفليس بعد اثني عشر عامًا، فيجيب أهلها عن أسئلتهم في الحب والزواج والعمل والفرح والألم. نص شعري فلسفي خالد تُرجم إلى عشرات اللغات.',
    era: '1923',
    coverColors: const <Color>[Color(0xFF3D2B1F), Color(0xFFD4A373), Color(0xFF160E09)],
    icon: Icons.wb_twilight_rounded,
    tags: const <String>['فلسفة', 'شعر', 'تأمل'],
    hasAudio: true,
  ),
  Book(
    id: 'aql',
    fullText: kFullTexts['aql'] ?? '',
    title: 'العقل الباطن',
    author: 'سلامة موسى',
    categoryId: 'psychology',
    description:
        'مدخل عربي مبسط إلى علم النفس الحديث: اللاوعي، الأحلام، العقد النفسية، ودور العقل الباطن في سلوكنا ومشاعرنا. بأسلوب سلس يقرّب الأفكار الكبرى من القارئ.',
    era: 'منتصف القرن العشرين',
    coverColors: const <Color>[Color(0xFF1F2A44), Color(0xFF6C8AE4), Color(0xFF0A1020)],
    icon: Icons.psychology_rounded,
    tags: const <String>['علم نفس', 'اللاوعي', 'الأحلام'],
    hasAudio: true,
  ),
  Book(
    id: 'charles',
    fullText: kFullTexts['charles'] ?? '',
    title: 'شارل وعبد الرحمن',
    author: 'جُرجي زيدان',
    categoryId: 'historical',
    description:
        'رواية عن بلوغ الفتوح العربية بلاد الفرنسيين، ووقائعها الكبرى بين شارل مارتل وعبد الرحمن الغافقي. سرد ممتع يحيي حقبة فارقة من التاريخ.',
    era: 'رواية تاريخية',
    coverColors: const <Color>[Color(0xFF143D2B), Color(0xFFC2A649), Color(0xFF071A12)],
    icon: Icons.public_rounded,
    tags: const <String>['فتوحات', 'فرنسا', 'تاريخ'],
  ),
  Book(
    id: 'mamluk',
    fullText: kFullTexts['mamluk'] ?? '',
    title: 'المملوك الشارد',
    author: 'جُرجي زيدان',
    categoryId: 'historical',
    description:
        'أحداث مصر وسوريا في النصف الأول من القرن التاسع عشر، بمشاركة محمد علي وإبراهيم باشا والأمير بشير الشهابي. رواية تاريخية غنية بالمؤامرات والبطولة.',
    era: 'رواية تاريخية',
    coverColors: const <Color>[Color(0xFF3A1C1C), Color(0xFFB5651D), Color(0xFF120707)],
    icon: Icons.shield_rounded,
    tags: const <String>['المماليك', 'مصر', 'تاريخ'],
  ),
  Book(
    id: 'adhra',
    fullText: kFullTexts['adhra'] ?? '',
    title: 'عذراء قريش',
    author: 'جُرجي زيدان',
    categoryId: 'historical',
    description:
        'قصة آمنة أو أسماء، الفتاة المسلمة التي تحمل تميمة مسيحية وشمًا صليبيًا، لتقودنا أحداثها إلى فتنة كبرى في صدر الإسلام. لغز مشوّق داخل رواية تاريخية.',
    era: 'رواية تاريخية',
    coverColors: const <Color>[Color(0xFF4A1942), Color(0xFFC06C84), Color(0xFF1B0A19)],
    icon: Icons.local_fire_department_rounded,
    tags: const <String>['قريش', 'فتنة', 'تاريخ'],
  ),
  Book(
    id: 'hajjaj',
    fullText: kFullTexts['hajjaj'] ?? '',
    title: 'الحجاج بن يوسف',
    author: 'جُرجي زيدان',
    categoryId: 'historical',
    description:
        'رواية عن أشهر الشخصيات إثارة للجدل في التاريخ الإسلامي: الحجاج بن يوسف الثقفي، بين دهائه السياسي وشدته، وحروبه في سبيل تثبيت الدولة الأموية.',
    era: 'رواية تاريخية',
    coverColors: const <Color>[Color(0xFF2B2D42), Color(0xFFB23A48), Color(0xFF10111C)],
    icon: Icons.gavel_rounded,
    tags: const <String>['الأمويون', 'سياسة', 'تاريخ'],
  ),
  Book(
    id: 'armanusa',
    fullText: kFullTexts['armanusa'] ?? '',
    title: 'أرمانوسة المصرية',
    author: 'جُرجي زيدان',
    categoryId: 'historical',
    description:
        'أرمانوسة ابنة المقوقس، حكاية ذكاء وجمال ووفاء تتقاطع مع فتح المسلمين لمصر. رواية تاريخية دافئة تصور صراع القلوب والولاءات في زمن التحول.',
    era: 'رواية تاريخية',
    coverColors: const <Color>[Color(0xFF3D2C1E), Color(0xFFE0A458), Color(0xFF1A1009)],
    icon: Icons.diamond_rounded,
    tags: const <String>['مصر', 'فتح', 'تاريخ'],
  ),
  Book(
    id: 'abbasa',
    fullText: kFullTexts['abbasa'] ?? '',
    title: 'العباسة أخت الرشيد',
    author: 'جُرجي زيدان',
    categoryId: 'historical',
    description:
        'قصة العباسة أخت هارون الرشيد ونكبة البرامكة، تجمع بين وقائع الدولة العباسية وخيوط الحب والمكيدة. رواية تاريخية آسرة عن بلاط الخلافة.',
    era: 'رواية تاريخية',
    coverColors: const <Color>[Color(0xFF1B3A4B), Color(0xFFE76F51), Color(0xFF0A1B25)],
    icon: Icons.account_balance_rounded,
    tags: const <String>['العباسيون', 'البرامكة', 'تاريخ'],
  ),
  Book(
    id: 'hadith',
    fullText: kFullTexts['hadith'] ?? '',
    title: 'حديث عيسى بن هشام',
    author: 'محمد المويلحي',
    categoryId: 'adab',
    description:
        'مقامات اجتماعية ساخرة على لسان عيسى بن هشام، يرصد فيها أخلاق الناس وعاداتهم في مصر الحديثة. نقد لاذع بأسلوب فكه ولغة موشاة بالطرائف.',
    era: 'مطلع القرن العشرين',
    coverColors: const <Color>[Color(0xFF4A2E2B), Color(0xFFD4A373), Color(0xFF1E100E)],
    icon: Icons.record_voice_over_rounded,
    tags: const <String>['مقامات', 'سخرية', 'مجتمع'],
  ),
  Book(
    id: 'magdolin',
    fullText: kFullTexts['magdolin'] ?? '',
    title: 'ماجدولين',
    author: 'مصطفى لطفي المنفلوطي',
    categoryId: 'novel',
    description:
        'رواية الحب والوفاء والخيانة: استيفن الذي يخلص لماجدولين، وماجدولين التي يغويها المال. مأساة رومانسية كتبها المنفلوطي بأسلوب شاعري مؤثر.',
    era: 'مطلع القرن العشرين',
    coverColors: const <Color>[Color(0xFF5A189A), Color(0xFFE0AAFF), Color(0xFF240046)],
    icon: Icons.volunteer_activism_rounded,
    tags: const <String>['روايات', 'حب', 'مأساة'],
  ),
  Book(
    id: 'fadila',
    fullText: kFullTexts['fadila'] ?? '',
    title: 'الفضيلة',
    author: 'مصطفى لطفي المنفلوطي',
    categoryId: 'novel',
    description:
        'قصة فرجيني وبول اللذين نشآ على القيم والأخلاق، ثم فرق بينهما القدر في موقف يختبر معنى الفضيلة. رواية مؤثرة عن التربية والحب والتضحية.',
    era: 'مطلع القرن العشرين',
    coverColors: const <Color>[Color(0xFF12355B), Color(0xFF4EA8DE), Color(0xFF071A2E)],
    icon: Icons.spa_rounded,
    tags: const <String>['روايات', 'أخلاق', 'تضحية'],
  ),
  Book(
    id: 'sabil',
    fullText: kFullTexts['sabil'] ?? '',
    title: 'في سبيل التاج',
    author: 'مصطفى لطفي المنفلوطي',
    categoryId: 'novel',
    description:
        'قسطنطين بين حب والده وحب وطنه، فيختار الطريق الأصعب دفاعًا عن شعبه وشرف أسرته. مأساة البطولة والوفاء التي تظل شاهدة على معنى الوطنية.',
    era: 'مطلع القرن العشرين',
    coverColors: const <Color>[Color(0xFF621708), Color(0xFFF48C06), Color(0xFF2B0903)],
    icon: Icons.military_tech_rounded,
    tags: const <String>['روايات', 'وطن', 'بطولة'],
  ),
  Book(
    id: 'arwah',
    fullText: kFullTexts['arwah'] ?? '',
    title: 'الأرواح المتمردة',
    author: 'جبران خليل جبران',
    categoryId: 'philosophy',
    description:
        'أربع قصص عن التمرد على العادات والسلطة: وردة الهاني، صراخ القبور، مضجع العروس، وخليل الكافر. نصوص مبكرة تكشف روح جبران الثائرة.',
    era: '1908',
    coverColors: const <Color>[Color(0xFF2B0F3A), Color(0xFFC77DFF), Color(0xFF14051D)],
    icon: Icons.bolt_rounded,
    tags: const <String>['فلسفة', 'تمرد', 'قصص'],
  ),
  Book(
    id: 'raml',
    fullText: kFullTexts['raml'] ?? '',
    title: 'رَمْلٌ وزَبَدٌ',
    author: 'جبران خليل جبران',
    categoryId: 'adab',
    description:
        'حفنة من الحكمة والخواطر والحكايات القصيرة، كتبها جبران بلغة شعرية مكثفة. نصوص صغيرة الحجم كبيرة المعنى، تُقرأ في جلسة وتُرافق طويلًا.',
    era: '1926',
    coverColors: const <Color>[Color(0xFF1D3B4F), Color(0xFF7CC6D9), Color(0xFF0B1A24)],
    icon: Icons.scatter_plot_rounded,
    tags: const <String>['حكمة', 'خواطر', 'شعر'],
  ),
  Book(
    id: 'satih',
    fullText: kFullTexts['satih'] ?? '',
    title: 'ليالي سطيح',
    author: 'محمد حافظ إبراهيم',
    categoryId: 'adab',
    description:
        'ابن النيل يحاور سطيح الكاهن في ليالٍ من النقد الاجتماعي والأدبي، بأسلوب المقامات ولغة شاعر النيل. صورة نابضة لمصر ومشكلات عصرها.',
    era: 'مطلع القرن العشرين',
    coverColors: const <Color>[Color(0xFF3F2A56), Color(0xFFE9B872), Color(0xFF1A0F25)],
    icon: Icons.nightlight_round,
    tags: const <String>['مقامات', 'مجتمع', 'أدب'],
  ),
  Book(
    id: 'badai',
    fullText: kFullTexts['badai'] ?? '',
    title: 'البدائع والطرائف',
    author: 'جبران خليل جبران',
    categoryId: 'adab',
    description:
        'مقالات في الجمال والنفس والحياة، ووقفات عند ابن سينا وابن الفارض والغزالي، ثم تأملات في مستقبل اللغة العربية. مختارات نثرية وشعرية تنطق بفلسفة جبران.',
    era: '1920s',
    coverColors: const <Color>[Color(0xFF4B1D3F), Color(0xFFF28482), Color(0xFF200B19)],
    icon: Icons.flare_rounded,
    tags: const <String>['مقالات', 'فلسفة', 'جمال'],
  ),
  Book(
    id: 'iqtisad',
    fullText: kFullTexts['iqtisad'] ?? '',
    title: 'الاقتصاد السياسي',
    author: 'ويليام ستانلي جيفونس',
    categoryId: 'economics',
    description:
        'مدخل كلاسيكي إلى علم الاقتصاد: كيف تتكوّن الثروة من العمل والطبيعة ورأس المال، وكيف توزع على الناس. شرح واضح لمبادئ الاقتصاد وأثره في رفاهية المجتمعات.',
    era: 'تراث اقتصادي',
    coverColors: const <Color>[Color(0xFF1E3B2F), Color(0xFFD4B483), Color(0xFF0B1B14)],
    icon: Icons.insights_rounded,
    tags: const <String>['اقتصاد', 'ثروة', 'مجتمع'],
  ),
];

final Map<String, Book> _booksById = <String, Book>{
  for (final book in kBooks) book.id: book,
};

Book? bookById(String id) => _booksById[id];

const List<String> kFeaturedBookIds = <String>[
  'fath',
  'kalila',
  'zaynab',
  'hayy',
  'tawq',
  'ghufran',
  'nabi',
  'layali',
  'aql',
];

const List<String> kShortReadIds = <String>['raml', 'nabi', 'hayy', 'sabil', 'abarat', 'arwah'];

final List<Book> kFeaturedBooks = <Book>[
  for (final id in kFeaturedBookIds)
    if (_booksById[id] != null) _booksById[id]!,
];

final List<Book> kShortReads = <Book>[
  for (final id in kShortReadIds)
    if (_booksById[id] != null) _booksById[id]!,
];

const String kHomeQuote =
    'اقرأ اليوم صفحة، وستفتح غدًا بابًا. خير ما يبدأ به المساء كتابٌ لا يستعجل نهايته.';
const String kHomeQuoteSource = 'من دفتر المكتبة';

const List<AudioWork> kAudiobooks = <AudioWork>[
  AudioWork(
    id: 'audio_kalila',
    kind: AudioKind.audiobook,
    bookId: 'kalila',
    title: 'كليلة ودِمنة',
    creator: 'عبد الله بن المقفع',
    description:
        'جلسات استماع كاملة لحكايات كليلة ودمنة، من الأسد والثور إلى الفحص عن أمر دمنة، بصوت هادئ يمنح الحكمة مساحتها.',
    icon: Icons.auto_stories_rounded,
    coverColors: <Color>[Color(0xFF7B1E3A), Color(0xFFC97B2E), Color(0xFF2C0B16)],
    chapters: <AudioChapter>[
      AudioChapter(title: 'مقدمة الكتاب', seconds: 28 * 60),
      AudioChapter(title: 'باب الأسد والثور', seconds: 41 * 60),
      AudioChapter(title: 'باب الفحص عن أمر دمنة', seconds: 37 * 60),
      AudioChapter(title: 'باب الحمامة المطوقة', seconds: 33 * 60),
      AudioChapter(title: 'باب البوم والغربان', seconds: 35 * 60),
      AudioChapter(title: 'باب القرد والغيلم', seconds: 30 * 60),
      AudioChapter(title: 'باب الناسك وابن عرس', seconds: 32 * 60),
      AudioChapter(title: 'باب الجرذ والسنور', seconds: 29 * 60),
      AudioChapter(title: 'باب الملك والطائر فنزة', seconds: 27 * 60),
      AudioChapter(title: 'باب الأسد والشغبر الناسك', seconds: 36 * 60),
    ],
  ),
  AudioWork(
    id: 'audio_fath',
    kind: AudioKind.audiobook,
    bookId: 'fath',
    title: 'فتح الأندلس',
    creator: 'جُرجي زيدان',
    description:
        'رحلة صوتية إلى الأندلس قبل الفتح وبعده: القوط وطليطلة، فلورندا والكونت يوليان، ثم عبور طارق بن زياد ومعركة وادي لكة.',
    icon: Icons.castle_rounded,
    coverColors: <Color>[Color(0xFF0B3C5D), Color(0xFFD9A441), Color(0xFF071C2D)],
    chapters: <AudioChapter>[
      AudioChapter(title: 'الأندلس والقوط وطليطلة', seconds: 38 * 60),
      AudioChapter(title: 'غرناطة ومأساة فلورندا', seconds: 42 * 60),
      AudioChapter(title: 'رودريك والعرش', seconds: 36 * 60),
      AudioChapter(title: 'الكونت يوليان والانتقام', seconds: 40 * 60),
      AudioChapter(title: 'طارق بن زياد يعبر المضيق', seconds: 44 * 60),
      AudioChapter(title: 'معركة وادي لكة', seconds: 39 * 60),
      AudioChapter(title: 'طليطلة تسقط', seconds: 41 * 60),
      AudioChapter(title: 'موسى بن نصير', seconds: 37 * 60),
      AudioChapter(title: 'أيام المجد', seconds: 35 * 60),
      AudioChapter(title: 'خاتمة الفتح', seconds: 30 * 60),
    ],
  ),
  AudioWork(
    id: 'audio_hayy',
    kind: AudioKind.audiobook,
    bookId: 'hayy',
    title: 'حي بن يقظان',
    creator: 'ابن طفيل',
    description:
        'ست جلسات تتبع ولادة حي في جزيرة نائية، واكتشافه للنار والروح، ثم عودته إلى الناس حاملًا خلاصة تأمله.',
    icon: Icons.self_improvement_rounded,
    coverColors: <Color>[Color(0xFF0F3D3E), Color(0xFF2A9D8F), Color(0xFF061B1C)],
    chapters: <AudioChapter>[
      AudioChapter(title: 'الجزيرة والولادة', seconds: 27 * 60),
      AudioChapter(title: 'الظبية والأم', seconds: 25 * 60),
      AudioChapter(title: 'اكتشاف النار', seconds: 28 * 60),
      AudioChapter(title: 'الروح والجسد', seconds: 31 * 60),
      AudioChapter(title: 'الأسرار والحكمة', seconds: 33 * 60),
      AudioChapter(title: 'العودة إلى الناس', seconds: 34 * 60),
    ],
  ),
  AudioWork(
    id: 'audio_nabi',
    kind: AudioKind.audiobook,
    bookId: 'nabi',
    title: 'النبي',
    creator: 'جبران خليل جبران',
    description:
        'المصطفى يجيب أهل أورفليس عن أسئلتهم في الحب والزواج والعمل والفرح، في خمس جلسات شعرية هادئة.',
    icon: Icons.wb_twilight_rounded,
    coverColors: <Color>[Color(0xFF3D2B1F), Color(0xFFD4A373), Color(0xFF160E09)],
    chapters: <AudioChapter>[
      AudioChapter(title: 'سفينة الوصول', seconds: 22 * 60),
      AudioChapter(title: 'الحب', seconds: 24 * 60),
      AudioChapter(title: 'الزواج', seconds: 23 * 60),
      AudioChapter(title: 'العمل والفرح', seconds: 25 * 60),
      AudioChapter(title: 'الموت والرحيل', seconds: 21 * 60),
    ],
  ),
  AudioWork(
    id: 'audio_layali',
    kind: AudioKind.audiobook,
    bookId: 'layali',
    title: 'ألف ليلة وليلة',
    creator: 'تراث شعبي',
    description:
        'ثماني ليالٍ من حكايات شهرزاد: الملك شهريار، التاجر والعفريت، الصياد، الحمال والثلاث بنات، ثم علي بابا وعلاء الدين.',
    icon: Icons.nights_stay_rounded,
    coverColors: <Color>[Color(0xFF6A1B00), Color(0xFFF2A541), Color(0xFF280A04)],
    chapters: <AudioChapter>[
      AudioChapter(title: 'الملك شهريار', seconds: 32 * 60),
      AudioChapter(title: 'التاجر والعفريت', seconds: 34 * 60),
      AudioChapter(title: 'الصياد والعفريت', seconds: 29 * 60),
      AudioChapter(title: 'الحمال والثلاث بنات', seconds: 36 * 60),
      AudioChapter(title: 'حكاية الصعلوك', seconds: 33 * 60),
      AudioChapter(title: 'علاء الدين والمصباح', seconds: 41 * 60),
      AudioChapter(title: 'علي بابا والأربعون لصًا', seconds: 37 * 60),
      AudioChapter(title: 'خاتمة الليالي', seconds: 25 * 60),
    ],
  ),
  AudioWork(
    id: 'audio_zaynab',
    kind: AudioKind.audiobook,
    bookId: 'zaynab',
    title: 'زينب',
    creator: 'محمد حسين هيكل',
    description:
        'عشر جلسات ترافق زينب وحسن في الريف المصري، بين الحب والتقاليد والفراق، في واحدة من أجمل الروايات العربية.',
    icon: Icons.menu_book_rounded,
    coverColors: <Color>[Color(0xFF1F4E3D), Color(0xFFA7C957), Color(0xFF0A2118)],
    chapters: <AudioChapter>[
      AudioChapter(title: 'الإهداء وبداية الحكاية', seconds: 39 * 60),
      AudioChapter(title: 'زينب وحسن', seconds: 42 * 60),
      AudioChapter(title: 'الخطبة', seconds: 38 * 60),
      AudioChapter(title: 'أحلام القرية', seconds: 40 * 60),
      AudioChapter(title: 'الفراق', seconds: 41 * 60),
      AudioChapter(title: 'رسائل', seconds: 36 * 60),
      AudioChapter(title: 'الزواج', seconds: 43 * 60),
      AudioChapter(title: 'المرض', seconds: 37 * 60),
      AudioChapter(title: 'الوداع', seconds: 40 * 60),
      AudioChapter(title: 'خاتمة', seconds: 29 * 60),
    ],
  ),
  AudioWork(
    id: 'audio_aql',
    kind: AudioKind.audiobook,
    bookId: 'aql',
    title: 'العقل الباطن',
    creator: 'سلامة موسى',
    description:
        'سبع جلسات مبسطة في علم النفس: اللاوعي عند فرويد ويونج، الأحلام، العقد النفسية، وكيف يوجه العقل الباطن حياتنا.',
    icon: Icons.psychology_rounded,
    coverColors: <Color>[Color(0xFF1F2A44), Color(0xFF6C8AE4), Color(0xFF0A1020)],
    chapters: <AudioChapter>[
      AudioChapter(title: 'ما هو العقل الباطن؟', seconds: 34 * 60),
      AudioChapter(title: 'فرويد واللاوعي', seconds: 37 * 60),
      AudioChapter(title: 'يونج والأدلر', seconds: 33 * 60),
      AudioChapter(title: 'الأحلام', seconds: 36 * 60),
      AudioChapter(title: 'العقد النفسية', seconds: 35 * 60),
      AudioChapter(title: 'الإرادة والاقتراح', seconds: 32 * 60),
      AudioChapter(title: 'تحرير الطاقة النفسية', seconds: 31 * 60),
    ],
  ),
];

const List<AudioWork> kPodcasts = <AudioWork>[
  AudioWork(
    id: 'pod_hikma',
    kind: AudioKind.podcast,
    title: 'بيت الحكمة',
    creator: 'إعداد وتقديم: فريق مكتبة الأدب العربي',
    description:
        'رحلة أسبوعية في أعمال خالدة من الأدب والفكر العربي، نفتح فيها كتابًا واحدًا ونقرأه معًا بعيون اليوم.',
    icon: Icons.account_balance_rounded,
    coverColors: <Color>[Color(0xFF123B4A), Color(0xFF2A9D8F), Color(0xFF071C24)],
    chapters: <AudioChapter>[
      AudioChapter(
        title: 'لماذا نقرأ كليلة ودمنة اليوم؟',
        seconds: 34 * 60,
        summary: 'عن الحكاية التي تخفي السياسة خلف ألسنة الحيوان.',
      ),
      AudioChapter(
        title: 'رسالة الغفران: رحلة إلى ما بعد الموت',
        seconds: 41 * 60,
        summary: 'قراءة في خيال المعري وسخريته ومروره بالشعراء في الجنة والنار.',
      ),
      AudioChapter(
        title: 'حي بن يقظان والعقل الذي يبحث عن الحقيقة',
        seconds: 38 * 60,
        summary: 'كيف يتعلم إنسان وحيد كل شيء من الطبيعة والتأمل؟',
      ),
      AudioChapter(
        title: 'ألف ليلة وليلة: لماذا لا تموت شهرزاد؟',
        seconds: 45 * 60,
        summary: 'سر الحكاية التي تؤجل الموت وتصنع الخلود.',
      ),
    ],
  ),
  AudioWork(
    id: 'pod_waraq',
    kind: AudioKind.podcast,
    title: 'صوت الورق',
    creator: 'إعداد وتقديم: فريق مكتبة الأدب العربي',
    description:
        'قراءات أدبية هادئة وتأملات في أجمل ما كُتب بالعربية، تناسب الطريق وكوب القهوة وآخر الليل.',
    icon: Icons.graphic_eq_rounded,
    coverColors: <Color>[Color(0xFF4A1D2E), Color(0xFFD46A8C), Color(0xFF1B0A12)],
    chapters: <AudioChapter>[
      AudioChapter(
        title: 'المنفلوطي: العبرات',
        seconds: 28 * 60,
        summary: 'لماذا ما زالت قصص المنفلوطي قادرة على إبكائنا؟',
      ),
      AudioChapter(
        title: 'زينب وهيكل: ميلاد الرواية العربية',
        seconds: 36 * 60,
        summary: 'حكاية أول رواية عربية حديثة، والريف الذي لم يغادرنا.',
      ),
      AudioChapter(
        title: 'طوق الحمامة: فلسفة الحب عند ابن حزم',
        seconds: 32 * 60,
        summary: 'رسالة أندلسية عن الهوى وعلاماته ووصاياه.',
      ),
      AudioChapter(
        title: 'حديث عيسى بن هشام: سخرية خالدة',
        seconds: 39 * 60,
        summary: 'كيف يضحك المويلحي من عيوبنا ونحن نقرأ أنفسنا؟',
      ),
    ],
  ),
  AudioWork(
    id: 'pod_madarat',
    kind: AudioKind.podcast,
    title: 'مدارات',
    creator: 'إعداد وتقديم: فريق مكتبة الأدب العربي',
    description:
        'أسئلة كبرى في الفلسفة وعلم النفس والاقتصاد، بلغة قريبة من الحياة اليومية ومن الكتب التي ألهمتها.',
    icon: Icons.blur_circular_rounded,
    coverColors: <Color>[Color(0xFF1D2B64), Color(0xFF6C63FF), Color(0xFF0B1033)],
    chapters: <AudioChapter>[
      AudioChapter(
        title: 'جبران بين النبي والأرواح المتمردة',
        seconds: 44 * 60,
        summary: 'وجهان لجبران: الروحاني الهادئ والثائر الغاضب.',
      ),
      AudioChapter(
        title: 'العقل الباطن: ما يخفيه اللاوعي',
        seconds: 31 * 60,
        summary: 'جولة في الأفكار التي تتحكم بنا دون أن نشعر.',
      ),
      AudioChapter(
        title: 'الاقتصاد السياسي: من أين تأتي الثروة؟',
        seconds: 37 * 60,
        summary: 'العمل والطبيعة ورأس المال، وكيف تتوزع حصص الناس.',
      ),
      AudioChapter(
        title: 'المملوك الشارد: حين يصبح التاريخ رواية',
        seconds: 29 * 60,
        summary: 'كيف أعاد جرجي زيدان إحياء مصر وسوريا في القرن التاسع عشر؟',
      ),
    ],
  ),
  AudioWork(
    id: 'pod_shahrazad',
    kind: AudioKind.podcast,
    title: 'ليالي شهرزاد',
    creator: 'إعداد وتقديم: فريق مكتبة الأدب العربي',
    description:
        'حكايات شعبية من ألف ليلة وليلة تُروى بصوت هادئ، قبل النوم أو في أمسية طويلة مع الشاي.',
    icon: Icons.nightlight_round,
    coverColors: <Color>[Color(0xFF5A2A00), Color(0xFFF2A541), Color(0xFF2A1000)],
    chapters: <AudioChapter>[
      AudioChapter(
        title: 'التاجر والعفريت',
        seconds: 26 * 60,
        summary: 'تاجر يقتل عفريتًا بغير قصد، ثم ينتظر مصيره تحت الشجرة.',
      ),
      AudioChapter(
        title: 'الصياد والعفريت',
        seconds: 33 * 60,
        summary: 'صياد فقير يخرج من البحر بقمقم لا يتوقع ما فيه.',
      ),
      AudioChapter(
        title: 'الحمال والثلاث بنات',
        seconds: 35 * 60,
        summary: 'حمال يحمل قفة غامضة إلى دار ثلاث أخوات.',
      ),
      AudioChapter(
        title: 'علاء الدين والمصباح السحري',
        seconds: 42 * 60,
        summary: 'من قاع الكهف إلى قصور السلطان، رحلة المصباح العجيب.',
      ),
    ],
  ),
];

final List<AudioWork> kAudioWorks = <AudioWork>[...kAudiobooks, ...kPodcasts];

final Map<String, AudioWork> _audioById = <String, AudioWork>{
  for (final work in kAudioWorks) work.id: work,
};

AudioWork? audioById(String id) => _audioById[id];

AudioWork? audioForBook(String bookId) {
  for (final work in kAudiobooks) {
    if (work.bookId == bookId) return work;
  }
  return null;
}

List<String> get kAuthorNames {
  final seen = <String>{};
  final names = <String>[];
  for (final book in kBooks) {
    if (seen.add(book.author)) names.add(book.author);
  }
  names.sort();
  return names;
}

int get kTotalTextChars => kBooks.fold<int>(0, (total, book) => total + book.charCount);
