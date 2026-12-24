import '../models.dart';
import 'books_part1.dart';
import 'books_part2.dart';

const List<String> kCategories = [
  'روايات',
  'أدب',
  'فلسفة',
  'تاريخ',
  'علم نفس',
  'اقتصاد',
  'شعر',
  'ثقافة',
];

final List<Book> kBooks = [...booksPart1, ...booksPart2];

Book? bookById(String id) {
  for (final b in kBooks) {
    if (b.id == id) return b;
  }
  return null;
}

const List<Audiobook> kAudiobooks = [
  Audiobook(
    id: 'audio-mawsim',
    title: 'موسم الهجرة إلى الشمال',
    author: 'الطيب صالح',
    narrator: 'صوت: سلمى الحسن',
    category: 'روايات',
    description:
        'الرواية كاملة بصوت واضح، من عودة مصطفى سعيد إلى القرية حتى آخر مشاهد النهر.',
    seconds: 3 * 3600 + 25 * 60,
  ),
  Audiobook(
    id: 'audio-ayyam',
    title: 'الأيام',
    author: 'طه حسين',
    narrator: 'صوت: عبد الرحمن الشامي',
    category: 'أدب',
    description:
        'سيرة عميد الأدب العربي من القرية إلى الأزهر ثم باريس، بصوت هادئ ومتمهل.',
    seconds: 4 * 3600 + 10 * 60,
  ),
  Audiobook(
    id: 'audio-kalila',
    title: 'كليلة ودمنة',
    author: 'ابن المقفع',
    narrator: 'صوت: مروان العلي',
    category: 'أدب',
    description:
        'حكايات الحيوان كاملة، بأداء تمثيلي يجعل لكل حكاية صوتها الخاص.',
    seconds: 5 * 3600 + 40 * 60,
  ),
  Audiobook(
    id: 'audio-bukhala',
    title: 'البخلاء',
    author: 'الجاحظ',
    narrator: 'صوت: سلمى الحسن',
    category: 'أدب',
    description:
        'مجالس البخلاء الساخرة، مختارات موسّعة من أشهر نوادر الجاحظ.',
    seconds: 2 * 3600 + 50 * 60,
  ),
  Audiobook(
    id: 'audio-layla',
    title: 'ألف ليلة وليلة',
    author: 'تراث عربي',
    narrator: 'صوت: شهرزاد',
    category: 'روايات',
    description:
        'ليالٍ مختارة من حكايات شهرزاد، من الصياد والجني إلى علي بابا والأربعين لصًا.',
    seconds: 6 * 3600 + 15 * 60,
  ),
  Audiobook(
    id: 'audio-nabi',
    title: 'النبي',
    author: 'جبران خليل جبران',
    narrator: 'صوت: عبد الرحمن الشامي',
    category: 'أدب',
    description:
        'المصطفى يودّع أهل أورفاليس في خطبه عن الحب والعمل والفرح والحزن.',
    seconds: 1 * 3600 + 55 * 60,
  ),
  Audiobook(
    id: 'audio-rijal',
    title: 'رجال في الشمس',
    author: 'غسان كنفاني',
    narrator: 'صوت: مروان العلي',
    category: 'روايات',
    description:
        'رحلة أبي قيس وأسعد ومروان في خزان الماء، رواية قصيرة مؤثرة كاملة.',
    seconds: 1 * 3600 + 40 * 60,
  ),
  Audiobook(
    id: 'audio-adat',
    title: 'العادات الذرية',
    author: 'جيمس كلير',
    narrator: 'صوت: ليلى منصور',
    category: 'علم نفس',
    description:
        'دليل عملي لبناء العادات الصغيرة وتحسين حياتك واحدًا بالمئة كل يوم.',
    seconds: 4 * 3600 + 30 * 60,
  ),
  Audiobook(
    id: 'audio-hubb',
    title: 'فن الحب',
    author: 'إريك فروم',
    narrator: 'صوت: ليلى منصور',
    category: 'علم نفس',
    description:
        'الحب كفن يحتاج معرفة وممارسة، لا كعاطفة تُنتظر من الصدفة.',
    seconds: 2 * 3600 + 20 * 60,
  ),
  Audiobook(
    id: 'audio-shawqiyat',
    title: 'الشوقيات',
    author: 'أحمد شوقي',
    narrator: 'صوت: عبد الرحمن الشامي',
    category: 'شعر',
    description:
        'قصائد مختارة من ديوان أمير الشعراء: في الوطن والوجدان والحكمة.',
    seconds: 1 * 3600 + 30 * 60,
  ),
];

const List<PodcastEpisode> kPodcasts = [
  PodcastEpisode(
    id: 'pod-1',
    show: 'أثر',
    title: 'لماذا ما زلنا نحب الروايات؟',
    host: 'تقديم: ريم العمري',
    category: 'روايات',
    description:
        'حلقة عن الرواية العربية وأثرها في تشكيل وجدان القارئ، مع قراءات من أعمال خالدة.',
    seconds: 42 * 60,
  ),
  PodcastEpisode(
    id: 'pod-2',
    show: 'أثر',
    title: 'الطيب صالح: صوت النهر',
    host: 'تقديم: ريم العمري',
    category: 'روايات',
    description:
        'رحلة في أدب الطيب صالح، من القرية السودانية إلى العالمية، وشهادات قراء وكتّاب.',
    seconds: 48 * 60,
  ),
  PodcastEpisode(
    id: 'pod-3',
    show: 'حبر',
    title: 'زقاق المدق: الحارة بوصفها عالمًا',
    host: 'تقديم: يوسف كمال',
    category: 'أدب',
    description:
        'قراءة نقدية في رواية نجيب محفوظ، وأثر المكان الشعبي في السرد العربي الحديث.',
    seconds: 35 * 60,
  ),
  PodcastEpisode(
    id: 'pod-4',
    show: 'حبر',
    title: 'من الجاحظ إلى السوشيال ميديا',
    host: 'تقديم: يوسف كمال',
    category: 'ثقافة',
    description:
        'كيف انتقلت السخرية العربية من مجالس البخلاء إلى المنصات الرقمية؟',
    seconds: 38 * 60,
  ),
  PodcastEpisode(
    id: 'pod-5',
    show: 'حبر',
    title: 'أبو العلاء المعري ومرآة الشك',
    host: 'تقديم: يوسف كمال',
    category: 'فلسفة',
    description:
        'قراءة في رسالة الغفران وفلسفة أبي العلاء المعري بين الإيمان والسخرية.',
    seconds: 40 * 60,
  ),
  PodcastEpisode(
    id: 'pod-6',
    show: 'الدحيح',
    title: 'تاريخ الورق والكتابة',
    host: 'تقديم: أحمد الغندور',
    category: 'ثقافة',
    description:
        'من الطين إلى البردي إلى الورق، قصة الطريقة التي حفظ بها الإنسان كلمته.',
    seconds: 31 * 60,
  ),
  PodcastEpisode(
    id: 'pod-7',
    show: 'الدحيح',
    title: 'كيف نقرأ الدماغ؟',
    host: 'تقديم: أحمد الغندور',
    category: 'علم نفس',
    description:
        'رحلة سريعة في علوم الأعصاب وعلم النفس المعرفي، ولماذا نخطئ واثقين.',
    seconds: 33 * 60,
  ),
  PodcastEpisode(
    id: 'pod-8',
    show: 'فنجان',
    title: 'اقتصاد الفقراء: حين تصنع القروض فرقًا',
    host: 'تقديم: عبد الرحمن أبو مالح',
    category: 'اقتصاد',
    description:
        'كيف تعمل التمويلات الصغيرة في بلدان العالم العربي، وهل تكفي لبناء حياة؟',
    seconds: 52 * 60,
  ),
];

const List<List<int>> kCoverPalettes = [
  [0xFF1B3A4B, 0xFF0E6B6B],
  [0xFF5B2333, 0xFFB3541E],
  [0xFF2E1A47, 0xFF8E3B7A],
  [0xFF1F2A44, 0xFF3E5C98],
  [0xFF3D2C1E, 0xFFB8863B],
  [0xFF1E3A2F, 0xFF3F7D5A],
  [0xFF4A1C1C, 0xFFC1440E],
  [0xFF152238, 0xFF4A6FA5],
  [0xFF2D3B1E, 0xFF8B9D3F],
  [0xFF3B1F3B, 0xFFB05C8A],
  [0xFF163B3F, 0xFF2E8B8B],
  [0xFF4B2E1E, 0xFFD4A24C],
];

int _seedOf(String key) {
  var h = 11;
  for (final c in key.codeUnits) {
    h = (h * 31 + c) & 0x7fffffff;
  }
  return h;
}

List<int> coverPaletteFor(String key, [String category = '']) {
  final catIdx = kCategories.indexOf(category);
  final seed = _seedOf(key);
  return kCoverPalettes[(seed + (catIdx < 0 ? 0 : catIdx * 3)) %
      kCoverPalettes.length];
}

String formatDuration(int totalSeconds) {
  final h = totalSeconds ~/ 3600;
  final m = (totalSeconds % 3600) ~/ 60;
  if (h > 0) return '$h س $m د';
  return '$m دقيقة';
}

String formatClock(int totalSeconds) {
  final h = totalSeconds ~/ 3600;
  final m = ((totalSeconds % 3600) ~/ 60).toString().padLeft(2, '0');
  final s = (totalSeconds % 60).toString().padLeft(2, '0');
  if (h > 0) return '$h:$m:$s';
  return '$m:$s';
}
