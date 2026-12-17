import '../models/dev_post.dart';

const layla =
    Author(name: 'ليلى مرزوق', handle: '@layla_codes', avatar: '🦋', tone: 0);
const ziad =
    Author(name: 'زياد الحارثي', handle: '@ziad_builds', avatar: '⚡', tone: 3);
const mariam =
    Author(name: 'مريم عبدالله', handle: '@maryam_ui', avatar: '🎨', tone: 2);
const omar =
    Author(name: 'عمر الشمري', handle: '@omar_systems', avatar: '🐢', tone: 1);
const noura =
    Author(name: 'نورة العتيبي', handle: '@noura_notes', avatar: '🌙', tone: 3);
const currentUser =
    Author(name: 'دانة المهيري', handle: '@dana_codes', avatar: '🌱', tone: 1);

List<DevPost> seedPosts() {
  return [
    DevPost(
      id: 'code-clean-arabic',
      kind: ContentKind.code,
      author: layla,
      title: 'دالة تنظيف النصوص العربية',
      summary:
          'تتخلص من التشكيل والتطويل، وتضبط المسافات الزائدة قبل حفظ النص أو البحث فيه.',
      language: 'Dart',
      tags: const ['نصوص', 'Dart'],
      createdLabel: 'قبل ساعتين',
      likes: 184,
      saved: true,
      isFeatured: true,
      content: r'''
String cleanArabic(String input) {
  final marks =
      RegExp(r'[\u064B-\u065F\u0670]');
  final spaces = RegExp(r'\s+');
  final tatweel = '\u0640';
  return input
      .replaceAll(marks, '')
      .replaceAll(tatweel, '')
      .replaceAll(spaces, ' ')
      .trim();
}''',
    ),
    DevPost(
      id: 'code-smart-retry',
      kind: ContentKind.code,
      author: ziad,
      title: 'إعادة المحاولة بذكاء لا تفشل مرتين',
      summary:
          'طلب واحد ينتظر ثم يعيد المحاولة بفاصل يتضاعف، ويتوقف فوراً إذا كان الخطأ من الطلب نفسه.',
      language: 'TypeScript',
      tags: const ['شبكات', 'TypeScript'],
      createdLabel: 'أمس',
      likes: 97,
      liked: true,
      content: r'''
export async function retry<T>(
  task: () => Promise<T>,
  attempts = 3,
  delay = 400,
): Promise<T> {
  try {
    return await task();
  } catch (error) {
    if (attempts <= 1) throw error;
    await new Promise((done) => setTimeout(done, delay));
    return retry(task, attempts - 1, delay * 2);
  }
}''',
    ),
    DevPost(
      id: 'code-clean-timer',
      kind: ContentKind.code,
      author: mariam,
      title: 'مؤقّت واجهة لا يترك أثراً',
      summary:
          'عدّاد يتنظف تلقائياً عند اختفاء المكوّن، حتى لا تستمر التحديثات في الخلفية.',
      language: 'JavaScript',
      tags: const ['واجهات', 'JavaScript'],
      createdLabel: 'قبل يومين',
      likes: 121,
      saved: true,
      content: r'''
import { useEffect, useState } from 'react';

export function useSeconds(active) {
  const [seconds, setSeconds] = useState(0);

  useEffect(() => {
    if (!active) return;
    const timer = setInterval(() => {
      setSeconds((value) => value + 1);
    }, 1000);

    return () => clearInterval(timer);
  }, [active]);

  return seconds;
}''',
    ),
    DevPost(
      id: 'code-count-lines',
      kind: ContentKind.code,
      author: omar,
      title: 'عدّ الأسطر في ملف ضخم بذاكرة ثابتة',
      summary:
          'يقرأ الملف على دفعات بدل تحميله كاملاً، مناسب للسجلات التي تكبر بلا توقف.',
      language: 'Python',
      tags: const ['ملفات', 'Python'],
      createdLabel: 'قبل ٣ أيام',
      likes: 64,
      content: r'''
def count_lines(path, chunk_size=64 * 1024):
    total = 0
    with open(path, "rb") as file:
        while chunk := file.read(chunk_size):
            total += chunk.count(b"\n")
    return total + 1''',
    ),
    DevPost(
      id: 'post-code-review',
      kind: ContentKind.post,
      author: layla,
      title: 'مراجعة الكود ليست محاكمة',
      summary: '',
      language: null,
      tags: const ['فريق', 'مراجعة'],
      createdLabel: 'أمس',
      likes: 143,
      liked: true,
      content:
          'أفضل مراجعة قرأتها لم تبدأ بـ «هذا خطأ». بدأت بسؤال: «ماذا كنت تحاول أن تفعل هنا؟»\n\n'
          'حين نفهم النية أولاً، يصبح الحديث عن الكود أسهل بكثير من الحديث عن الشخص. جرّب في المراجعة القادمة أن تكتب ملاحظتين فقط: واحدة عن أثر التغيير، وأخرى عن شيء أعجبك فعلاً.\n\n'
          'النتيجة ليست كوداً أنظف فقط، بل فريقاً يطلب المراجعة بدل أن يخاف منها.',
    ),
    DevPost(
      id: 'post-same-function',
      kind: ContentKind.post,
      author: ziad,
      title: 'لماذا أعيد كتابة نفس الدالة كل شهر؟',
      summary: '',
      language: null,
      tags: const ['إنتاجية', 'أدوات'],
      createdLabel: 'قبل ٣ أيام',
      likes: 88,
      content:
          'كنت أظن أن إعادة كتابة دالة صغيرة في كل مشروع أسرع من البحث عنها. الحقيقة أنني كنت أدفع ثمن نفس الحل خمس مرات، وبنكهات مختلفة.\n\n'
          'صرت أحتفظ بمجلد واحد للحلول الصغيرة: التحقق من التاريخ، تنظيف المدخلات، وتحويل الأرقام. كل دالة هناك لها مثال واحد على الأقل يشرح لماذا وُجدت.\n\n'
          'المكتبة الجيدة لا تبدأ كبيرة. تبدأ بدالة واحدة تتذكر أنك كتبتها.',
    ),
    DevPost(
      id: 'post-ten-minutes',
      kind: ContentKind.post,
      author: noura,
      title: 'عشر دقائق قبل أول سطر كود',
      summary: '',
      language: null,
      tags: const ['تنظيم', 'إنتاجية'],
      createdLabel: 'قبل ٤ أيام',
      likes: 76,
      content:
          'أصبحت أكتب قبل أن أبرمج: ما المشكلة؟ ما شكل النتيجة؟ وما أول اختبار سيثبت أنني انتهيت؟\n\n'
          'عشر دقائق فقط، لكنها تغيّر شكل اليوم كله. أتوقف عن فتح الملفات على غير هدى، وأعرف متى أتوقف لأنني حددت معنى «انتهى» مسبقاً.\n\n'
          'ليست طقوساً مقدسة، مجرد ورقة وقلم قبل لوحة المفاتيح.',
    ),
    DevPost(
      id: 'post-smaller-component',
      kind: ContentKind.post,
      author: mariam,
      title: 'مكوّن أصغر أم مكوّن أذكى؟',
      summary: '',
      language: null,
      tags: const ['واجهات', 'تصميم'],
      createdLabel: 'قبل أسبوع',
      likes: 112,
      saved: true,
      content:
          'كلما زادت الخصائص في المكوّن، شعرت أنه «مرن». ثم جاءت الحالة الخامسة، وبدأت الشروط تتكاثر داخله.\n\n'
          'صرت أسأل سؤالاً واحداً: هل يمكن استخدام هذا المكوّن دون معرفة ما يحدث داخله؟ إذا كان الجواب لا، فالمشكلة في حدوده لا في حجمه.\n\n'
          'أحياناً يكون الحل مكوّنين صغيرين وواضحين، وأحياناً يكون الحل أن تعيد تسمية الشيء الذي تبنيه أصلاً.',
    ),
    DevPost(
      id: 'post-measure-first',
      kind: ContentKind.post,
      author: currentUser,
      title: 'قِس أولاً، ثم حسّن',
      summary: '',
      language: null,
      tags: const ['أداء', 'تجربة'],
      createdLabel: 'قبل ٥ أيام',
      likes: 34,
      isMine: true,
      content:
          'أسرع تحسين أداء كتبته لم يكن تحسيناً أصلاً، كان حذف استعلام لم يحتج إليه أحد.\n\n'
          'صرت أبدأ بسؤال: ما الرقم الذي يزعج المستخدم فعلاً؟ ثم أقيسه قبل اللمس وبعده. الباقي تفاصيل قد تنتظر.\n\n'
          'السرعة شعور قبل أن تكون رقماً، والرقم وحده لا يخبرك أين الألم.',
    ),
  ];
}
