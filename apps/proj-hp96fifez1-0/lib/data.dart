import 'dart:ui' show Color;

import 'models.dart';

const Team _hilal =
    Team(name: 'الهلال', shortName: 'هل', color: Color(0xFF1D4ED8));
const Team _nassr =
    Team(name: 'النصر', shortName: 'نص', color: Color(0xFFB45309));
const Team _ahli =
    Team(name: 'الأهلي', shortName: 'أهل', color: Color(0xFF047857));
const Team _ittihad =
    Team(name: 'الاتحاد', shortName: 'اتح', color: Color(0xFF374151));
const Team _real =
    Team(name: 'ريال مدريد', shortName: 'ري', color: Color(0xFF4338CA));
const Team _barca =
    Team(name: 'برشلونة', shortName: 'بر', color: Color(0xFF9F1239));
const Team _arsenal =
    Team(name: 'أرسنال', shortName: 'آرس', color: Color(0xFFB91C1C));
const Team _liverpool =
    Team(name: 'ليفربول', shortName: 'ليف', color: Color(0xFF0E7490));
const Team _city =
    Team(name: 'مانشستر سيتي', shortName: 'سيت', color: Color(0xFF0369A1));
const Team _chelsea =
    Team(name: 'تشيلسي', shortName: 'تشل', color: Color(0xFF1E40AF));
const Team _bayern =
    Team(name: 'بايرن ميونخ', shortName: 'باي', color: Color(0xFFBE185D));
const Team _dortmund =
    Team(name: 'دورتموند', shortName: 'دور', color: Color(0xFFB45309));
const Team _psg =
    Team(name: 'باريس سان جيرمان', shortName: 'بار', color: Color(0xFF1E3A8A));
const Team _inter =
    Team(name: 'إنتر ميلان', shortName: 'إنر', color: Color(0xFF0F766E));
const Team _juve =
    Team(name: 'يوفنتوس', shortName: 'يوف', color: Color(0xFF374151));
const Team _atletico =
    Team(name: 'أتلتيكو مدريد', shortName: 'أتل', color: Color(0xFFB91C1C));
const Team _sevilla =
    Team(name: 'إشبيلية', shortName: 'إشب', color: Color(0xFFC2410C));

const List<Match> demoMatches = <Match>[
  Match(
    id: 'saudi-hilal-nassr',
    league: League.saudi,
    homeTeam: _hilal,
    awayTeam: _nassr,
    homeScore: 2,
    awayScore: 1,
    status: MatchStatus.live,
    day: MatchDay.today,
    kickoff: '20:00',
    minute: 67,
    venue: 'المملكة أرينا',
    channel: 'SSC 1',
    featured: true,
    events: <MatchEvent>[
      MatchEvent(
        minute: 12,
        type: MatchEventType.goal,
        teamName: 'الهلال',
        description: 'هدف الهلال عن طريق سالم الدوسري بعد تمريرة بينية ذكية.',
      ),
      MatchEvent(
        minute: 34,
        type: MatchEventType.goal,
        teamName: 'النصر',
        description: 'هدف التعادل للنصر بتسديدة قوية من داخل منطقة الجزاء.',
      ),
      MatchEvent(
        minute: 58,
        type: MatchEventType.goal,
        teamName: 'الهلال',
        description: 'هدف التقدم للهلال عبر ألكسندر ميتروفيتش من ركلة ركنية.',
      ),
      MatchEvent(
        minute: 63,
        type: MatchEventType.yellowCard,
        teamName: 'النصر',
        description: 'بطاقة صفراء للاعِب النصر بعد تدخل متأخر في منتصف الملعب.',
      ),
    ],
    stats: MatchStats(
      homePossession: 56,
      awayPossession: 44,
      homeShots: 11,
      awayShots: 7,
      homeOnTarget: 6,
      awayOnTarget: 3,
      homeCorners: 5,
      awayCorners: 2,
    ),
  ),
  Match(
    id: 'laliga-real-barca',
    league: League.laliga,
    homeTeam: _real,
    awayTeam: _barca,
    homeScore: 1,
    awayScore: 1,
    status: MatchStatus.live,
    day: MatchDay.today,
    kickoff: '20:30',
    minute: 54,
    venue: 'سانتياغو برنابيو',
    channel: 'beIN 1',
    events: <MatchEvent>[
      MatchEvent(
        minute: 19,
        type: MatchEventType.goal,
        teamName: 'ريال مدريد',
        description:
            'هدف ريال مدريد عن طريق فينيسيوس جونيور بهجمة مرتدة سريعة.',
      ),
      MatchEvent(
        minute: 41,
        type: MatchEventType.goal,
        teamName: 'برشلونة',
        description:
            'هدف التعادل لبرشلونة عبر لامين يامال بتسديدة أرضية زاحفة.',
      ),
      MatchEvent(
        minute: 49,
        type: MatchEventType.yellowCard,
        teamName: 'ريال مدريد',
        description: 'بطاقة صفراء للاعِب ريال مدريد بعد إيقاف هجمة واعدة.',
      ),
    ],
    stats: MatchStats(
      homePossession: 52,
      awayPossession: 48,
      homeShots: 9,
      awayShots: 8,
      homeOnTarget: 4,
      awayOnTarget: 4,
      homeCorners: 3,
      awayCorners: 4,
    ),
  ),
  Match(
    id: 'saudi-ahli-ittihad',
    league: League.saudi,
    homeTeam: _ahli,
    awayTeam: _ittihad,
    status: MatchStatus.upcoming,
    day: MatchDay.today,
    kickoff: '21:00',
    venue: 'مدينة الملك عبدالله الرياضية',
    channel: 'SSC 1',
  ),
  Match(
    id: 'premier-arsenal-liverpool',
    league: League.premier,
    homeTeam: _arsenal,
    awayTeam: _liverpool,
    status: MatchStatus.upcoming,
    day: MatchDay.today,
    kickoff: '22:15',
    venue: 'ملعب الإمارات',
    channel: 'beIN 2',
  ),
  Match(
    id: 'premier-city-chelsea',
    league: League.premier,
    homeTeam: _city,
    awayTeam: _chelsea,
    status: MatchStatus.upcoming,
    day: MatchDay.tomorrow,
    kickoff: '20:30',
    venue: 'ملعب الاتحاد',
    channel: 'beIN 1',
  ),
  Match(
    id: 'bundesliga-bayern-dortmund',
    league: League.bundesliga,
    homeTeam: _bayern,
    awayTeam: _dortmund,
    status: MatchStatus.upcoming,
    day: MatchDay.tomorrow,
    kickoff: '21:30',
    venue: 'أليانز أرينا',
    channel: 'beIN 5',
  ),
  Match(
    id: 'ucl-psg-inter',
    league: League.ucl,
    homeTeam: _psg,
    awayTeam: _inter,
    status: MatchStatus.upcoming,
    day: MatchDay.tomorrow,
    kickoff: '22:00',
    venue: 'حديقة الأمراء',
    channel: 'beIN 3',
  ),
  Match(
    id: 'seriea-inter-juve',
    league: League.serieA,
    homeTeam: _inter,
    awayTeam: _juve,
    homeScore: 3,
    awayScore: 0,
    status: MatchStatus.finished,
    day: MatchDay.today,
    kickoff: '18:30',
    venue: 'جوزيبي مياتزا',
    channel: 'beIN 4',
    events: <MatchEvent>[
      MatchEvent(
        minute: 22,
        type: MatchEventType.goal,
        teamName: 'إنتر ميلان',
        description: 'هدف إنتر ميلان الأول عن طريق لاوتارو مارتينيز.',
      ),
      MatchEvent(
        minute: 55,
        type: MatchEventType.goal,
        teamName: 'إنتر ميلان',
        description: 'هدف ثانٍ لإنتر ميلان عبر نيكولو باريلا من خارج المنطقة.',
      ),
      MatchEvent(
        minute: 78,
        type: MatchEventType.goal,
        teamName: 'إنتر ميلان',
        description: 'هدف ثالث لإنتر ميلان سجله ماركوس تورام بعد هجمة منظمة.',
      ),
    ],
    stats: MatchStats(
      homePossession: 58,
      awayPossession: 42,
      homeShots: 15,
      awayShots: 6,
      homeOnTarget: 8,
      awayOnTarget: 2,
      homeCorners: 6,
      awayCorners: 3,
    ),
  ),
  Match(
    id: 'laliga-atletico-sevilla',
    league: League.laliga,
    homeTeam: _atletico,
    awayTeam: _sevilla,
    homeScore: 2,
    awayScore: 2,
    status: MatchStatus.finished,
    day: MatchDay.yesterday,
    kickoff: '22:00',
    venue: 'ميتروبوليتانو',
    channel: 'beIN 2',
    events: <MatchEvent>[
      MatchEvent(
        minute: 9,
        type: MatchEventType.goal,
        teamName: 'أتلتيكو مدريد',
        description: 'هدف أتلتيكو مدريد المبكر عبر أنطوان غريزمان.',
      ),
      MatchEvent(
        minute: 27,
        type: MatchEventType.goal,
        teamName: 'إشبيلية',
        description: 'هدف التعادل لإشبيلية عن طريق دودي لوكيباكيو.',
      ),
      MatchEvent(
        minute: 61,
        type: MatchEventType.goal,
        teamName: 'إشبيلية',
        description: 'هدف تقدم إشبيلية عبر إيساك روميرو بعد ركلة حرة.',
      ),
      MatchEvent(
        minute: 84,
        type: MatchEventType.goal,
        teamName: 'أتلتيكو مدريد',
        description: 'هدف التعادل لأتلتيكو مدريد سجله خوليان ألفاريز.',
      ),
    ],
    stats: MatchStats(
      homePossession: 54,
      awayPossession: 46,
      homeShots: 13,
      awayShots: 9,
      homeOnTarget: 6,
      awayOnTarget: 5,
      homeCorners: 7,
      awayCorners: 4,
    ),
  ),
];

const List<NewsArticle> demoArticles = <NewsArticle>[
  NewsArticle(
    id: 'hilal-derby-winner',
    title: 'قمة الرياض تنتهي بفوز الهلال بهدف قاتل',
    summary:
        'مباراة مفتوحة ومبادرة هجومية من الطرفين حسمها الهلال في الدقائق الأخيرة ليخطف نقاط القمة.',
    category: NewsCategory.saudi,
    source: 'غرفة الأخبار',
    timeLabel: 'قبل 12 دقيقة',
    readMinutes: 3,
    emoji: '🏆',
    featured: true,
    paragraphs: <String>[
      'قدّم الفريقان مباراة سريعة الإيقاع منذ الدقائق الأولى، مع تبادل واضح للهجمات وضغط متقدم من لاعبي الوسط.',
      'افتتح الهلال التسجيل عبر هجمة منظمة من الجهة اليمنى، لكن النصر لم يتأخر في الرد بهدف التعادل بعد ركلة ركنية.',
      'وفي الوقت بدل الضائع، استغل الهلال خطأ في التغطية الدفاعية ليسجل هدف الفوز، وسط احتجاجات محدودة من الجهاز الفني للنصر.',
      'بهذه النتيجة يرفع الهلال رصيده إلى صدارة مؤقتة، بينما ينتظر النصر نتائج بقية الجولة لمعرفة حجم الابتعاد عن القمة.',
    ],
  ),
  NewsArticle(
    id: 'clasico-open-draw',
    title: 'كلاسيكو مفتوح بين ريال مدريد وبرشلونة ينتهي بالتعادل',
    summary:
        'تبادل الفريقان السيطرة والأهداف في شوط أول ممتع، مع أفضلية طفيفة لريال مدريد في الاستحواذ.',
    category: NewsCategory.europe,
    source: 'غرفة الأخبار',
    timeLabel: 'قبل 28 دقيقة',
    readMinutes: 4,
    emoji: '⚽',
    paragraphs: <String>[
      'بدأ برشلونة المباراة بضغط عالٍ وحاول استغلال المساحات خلف الظهيرين، لكن ريال مدريد تعامل مع الضغط بتمريرات قصيرة سريعة.',
      'جاء هدف ريال مدريد من هجمة مرتدة أنهاها فينيسيوس جونيور بتسديدة أرضية، قبل أن يدرك برشلونة التعادل عبر لامين يامال.',
      'الشوط الثاني ما زال مفتوحًا على كل الاحتمالات، مع تغييرات متوقعة من الجانبين لزيادة كثافة الوسط.',
    ],
  ),
  NewsArticle(
    id: 'arsenal-liverpool-striker',
    title: 'تقارير: أرسنال يدرس تقديم عرض جديد لضم مهاجم ليفربول',
    summary:
        'إدارة المدفعجية تبحث عن تعزيز الخط الأمامي قبل إغلاق سوق الانتقالات، مع اهتمام بثلاثة أسماء.',
    category: NewsCategory.transfers,
    source: 'سوق الانتقالات',
    timeLabel: 'قبل 45 دقيقة',
    readMinutes: 3,
    emoji: '🔁',
    paragraphs: <String>[
      'تشير التقارير إلى أن أرسنال حدد أولوياته الهجومية للموسم المقبل، وأن مهاجم ليفربول يتصدر القائمة إلى جانب بديلين في الدوري الإسباني.',
      'لم يتقدم النادي بعرض رسمي حتى الآن، في وقت تؤكد فيه مصادر مقربة أن المحادثات الأولية مع وكيل اللاعب كانت إيجابية.',
      'يتمسك ليفربول بالحفاظ على نجمه حتى نهاية الموسم على الأقل، ما قد يجعل الصفقة مرتبطة بعرض استثنائي.',
    ],
  ),
  NewsArticle(
    id: 'national-team-camp',
    title: 'المنتخب الوطني يبدأ تجمعه استعدادًا للتصفيات الآسيوية',
    summary:
        'أعلن الجهاز الفني قائمة من 26 لاعبًا، ضمت وجهين جديدين وأبقت على قادة الفريق الأساسيين.',
    category: NewsCategory.national,
    source: 'المنتخبات',
    timeLabel: 'قبل ساعة',
    readMinutes: 4,
    emoji: '🇸🇦',
    paragraphs: <String>[
      'انطلق المعسكر في الرياض بجلسة استشفائية للمجموعة، قبل أن تبدأ التدريبات التكتيكية على فترتين صباحية ومسائية.',
      'يركز الجهاز الفني على تحسين بناء الهجمة من الخلف وضغط ما بعد الفقدان، مع منح اللاعبين الجدد فرصة لإثبات جاهزيتهم.',
      'يخوض المنتخب مباراتين وديتين مغلقتين قبل مواجهته الرسمية الأولى، على أن تُعلن القائمة النهائية بعد انتهاء المعسكر.',
    ],
  ),
  NewsArticle(
    id: 'jeddah-derby-preview',
    title: 'الأهلي والاتحاد في ديربي جدة مساء اليوم',
    summary:
        'المواجهة المرتقبة تجمع فريقين يبحثان عن تثبيت مركزهما في المربع الذهبي وسط أجواء جماهيرية كبيرة.',
    category: NewsCategory.saudi,
    source: 'دوري روشن',
    timeLabel: 'قبل ساعة و20 دقيقة',
    readMinutes: 3,
    emoji: '🔥',
    paragraphs: <String>[
      'يدخل الأهلي المباراة بمعنويات مرتفعة بعد سلسلة نتائج إيجابية، بينما يسعى الاتحاد لتصحيح مساره خارج أرضه.',
      'التشكيل المتوقع يشير إلى اعتماد الفريقين على السرعة في الأطراف، مع صراع مهم في وسط الملعب على حيازة الكرة.',
      'تُقام المباراة على مدينة الملك عبدالله الرياضية، ويتوقع أن تشهد مدرجاتها حضورًا جماهيريًا كثيفًا.',
    ],
  ),
  NewsArticle(
    id: 'bayern-star-returns',
    title: 'بايرن ميونخ يستعيد نجمه قبل قمة دورتموند',
    summary:
        'عاد صانع الألعاب إلى التدريبات الجماعية، ما يمنح المدرب خيارات أوسع في خط الوسط.',
    category: NewsCategory.europe,
    source: 'الدوري الألماني',
    timeLabel: 'قبل ساعتين',
    readMinutes: 3,
    emoji: '🏟️',
    paragraphs: <String>[
      'شارك اللاعب في الحصة التدريبية الكاملة بعد تعافيه من إصابة عضلية أبعدته عن آخر ثلاث مباريات.',
      'يفاضل الجهاز الفني بين الدفع به من البداية أو إبقائه كورقة هجومية في الشوط الثاني، بحسب إيقاع المباراة.',
      'قمة دورتموند تأتي في توقيت حساس للفريقين، إذ يتنافسان على تقليص الفارق مع المتصدر.',
    ],
  ),
  NewsArticle(
    id: 'psg-midfielder-renewal',
    title: 'باريس سان جيرمان يجدد عقد أحد أعمدة خط الوسط',
    summary:
        'اتفاق مبدئي على تمديد العقد لثلاثة مواسم إضافية، مع الإعلان الرسمي خلال الأيام المقبلة.',
    category: NewsCategory.transfers,
    source: 'سوق الانتقالات',
    timeLabel: 'قبل 3 ساعات',
    readMinutes: 2,
    emoji: '✍️',
    paragraphs: <String>[
      'توصل النادي إلى اتفاق مبدئي مع اللاعب ووكيله، ويتبقى استكمال الإجراءات الروتينية قبل الإعلان الرسمي.',
      'يُعد اللاعب ركيزة أساسية في مشروع باريس سان جيرمان، إذ خاض معظم دقائق الفريق في الموسم الحالي.',
      'العقد الجديد سيمتد حتى صيف 2030، مع بند خاص يتيح تجديده لموسم إضافي بالاتفاق المشترك.',
    ],
  ),
  NewsArticle(
    id: 'national-coach-ready',
    title: 'مدرب المنتخب: جاهزون للمحطة المقبلة والمنافسة على التأهل',
    summary:
        'أكد الجهاز الفني أن المجموعة وصلت إلى درجة جاهزية جيدة، وأن المنافسة على بطاقة التأهل مفتوحة.',
    category: NewsCategory.national,
    source: 'المنتخبات',
    timeLabel: 'قبل 4 ساعات',
    readMinutes: 4,
    emoji: '🎙️',
    paragraphs: <String>[
      'قال المدرب في المؤتمر الصحفي إن التركيز ينصب على المباراة المقبلة فقط، دون النظر إلى ترتيب المجموعة.',
      'أضاف أن المنافسة على المراكز المؤهلة ستستمر حتى الجولة الأخيرة، وأن الفريق مطالب بالحفاظ على تركيزه.',
      'يختتم المنتخب تحضيراته غدًا بمران تكتيكي مغلق قبل إعلان التشكيلة الأساسية.',
    ],
  ),
  NewsArticle(
    id: 'inter-clean-sheet-win',
    title: 'إنتر ميلان يواصل صحوته بثلاثية نظيفة في الدوري',
    summary:
        'فوز مستحق لإنتر بثلاثية دون رد، مع أداء هجومي مميز وأفضلية واضحة في أغلب فترات اللقاء.',
    category: NewsCategory.europe,
    source: 'الدوري الإيطالي',
    timeLabel: 'قبل 5 ساعات',
    readMinutes: 3,
    emoji: '📊',
    paragraphs: <String>[
      'افتتح إنتر التسجيل مبكرًا عبر لاوتارو مارتينيز، ثم أضاف نيكولو باريلا الهدف الثاني في الشوط الثاني.',
      'أغلق ماركوس تورام النتيجة في الدقائق الأخيرة بعد هجمة منظمة، في حين لم ينجح الخصم في تهديد المرمى كثيرًا.',
      'الفوز يعزز موقع إنتر في صدارة الترتيب ويمنحه دفعة معنوية قبل استئناف المنافسات القارية.',
    ],
  ),
];
