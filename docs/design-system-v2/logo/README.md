# أيقونة سبرنت

الملعب من فوق هو نفسه التذكرة: خط النص هو مكان القطع.

| المجلد | مكانه في مشروع Flutter |
|---|---|
| `ios/AppIcon.appiconset` | `ios/Runner/Assets.xcassets/AppIcon.appiconset` (بدل القديم) |
| `android/res` | يتدمج مع `android/app/src/main/res` |
| `android/play-store-512.png` | صورة الأيقونة في Play Console |
| `web/icons` و `web/favicon.png` | `web/` |
| `windows/app_icon.ico` | `windows/runner/resources/app_icon.ico` |
| `svg/sprint-tile*` | اللوجو جوه مربع مدوّر، لشريط الويب |
| `svg/sprint-mark-*` | العلامة لوحدها: `clay` على الخلفيات العادية، و `white` على البرتقاني |
| `svg/sprint-icon*` | الأصل، لأي مقاس تاني |

الألوان: خلفية `#C2441D` والرسم أبيض. الـ Dark خلفية `#0D1416` والرسم `#E2592C`.

- iOS: نسخة 1024 لكل شكل (Light و Dark و Tinted)، و Xcode بيطلع باقي المقاسات.
- Android: الرسم جوه المنطقة الآمنة للـ adaptive icon، ومعاه monochrome للأيقونات الملوّنة.
- المقاسات الصغيرة (48 وأقل) خطوطها أتخن عشان تتقري.
