# SODA BANK
تطبيق محفظة رقمية عربية (RTL) للتحويلات وطلبات الإيداع والسحب والإيصالات مع لوحة إدارة متجاوبة.
- التشغيل: `flutter pub get && flutter run`
- مستخدم تجريبي: `1230000` / `123456` (الحسابات 1230000–1230005 بكلمة المرور `123456`)
- لوحة الإدارة: `admin` / `soda2026` عبر رابط "دخول لوحة الإدارة" في شاشة الدخول.
- API: `flutter run --dart-define=API_BASE_URL=https://api.example.com/v1` ويمكن تعديله من لوحة الإدارة.
- ملاحظة: الخادم الخلفي محاكى داخل التطبيق في `lib/core/backend.dart` بسبب قيود ملفات المشروع.
- الأيقونة: `dart run tool/icon_gen.dart "SODA BANK" "Modern (Material 3)"`
