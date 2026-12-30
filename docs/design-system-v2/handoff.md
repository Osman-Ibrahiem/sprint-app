# من v1 لـ v2

الملف ده لـ Claude Code أو أي حد هينفّذ. عثمان اعتمد v2 في 29 ديسمبر 2026، والتحويل **حاجة حاجة**: كل خطوة PR لوحدها، وعثمان بيشوفها قبل اللي بعدها.

متراجع على `develop` عند `2a1b9d7` (25 ديسمبر 2026): features 001 لـ 007 مبنية، و refactor 000 خلص.

## الخطوات

| # | الخطوة | الحالة |
| --- | --- | --- |
| 1 | الوثائق: `CLAUDE.md` والـ constitution والـ BRD و `docs/decisions.md` | في PR الـ branch `docs/design-ticket` |
| 2 | الألوان والخط (التفاصيل تحت) | الجاية |
| 3 | اللوجو والأيقونة وألوان شاشة البداية | |
| 4 | المكونات بالترتيب: `Button`، `TextField`، `SlotChip`، `DayStrip`، `StatusBadge`، `BookingTicket`، `FacilityCard`، `AppNavigation`. وبعدهم `Segmented`، `Menu`، `ListRow`، `PhotoHeader`، `BookingCard`، `NotificationBell`، `Dialog` | |
| 5 | الشاشات المبنية فلو فلو: الهوم والمنشآت، الحجز، الدفع والتأكيد، حجوزاتي والإلغاء، الدخول والتوثيق، حسابي والإشعارات | |
| 6 | القواعد الجديدة في الكود (جدول "الـ BRD" تحت)، كل واحدة مع شاشتها | |
| 7 | feature 8 وطالع بيتبني على v2 على طول | |

في الخطوات 2 لـ 5 التطبيق هيبقى نص قديم ونص جديد، والديمو اللي د. سارة بتفتحه بيتنشر من `develop`. فالأحسن الخطوات تتجمع على branch واحد طويل (`design/ticket`)، وكل PR يدخل عليه، ويدخل `develop` لما فلو الحاجز يكمل. *(اقتراح من كلود، محتاج كلمة عثمان.)*

## خطوة 2: الألوان والخط

1. `git mv docs/design-system docs/design-system-v1`، و `git mv docs/design-system-v2 docs/design-system`. قبلها اتساب v1 في مكانه، لأن الحاجات دي بتقرا منه بالاسم:
   - `tool/gen_tokens.dart` (المصدر، ومكان `tokens.css`).
   - `test/core/tokens/tokens_drift_test.dart` و `test/web/splash_test.dart`.
   - اللوجو القديم: `pubspec.yaml` و `lib/core/splash/sprint_splash.dart` و `lib/core/widgets/sprint_logo/sprint_logo.dart`. مساراتهم بتبقى `docs/design-system-v1/logo/` لحد خطوة 3.
   - تعليقات في `web/index.html` و `android/app/src/main/res/`.
   - `canvas/` و `screens/` مش في git، فبيتنقلوا مع الفولدر على جهاز عثمان بـ `mv`.
2. `fonts/Cairo-ExtraBold.ttf` لـ `assets/fonts/`، ووزن 800 في `pubspec.yaml`. من غيره `tokens_drift_test` بيقع.
3. `dart run tool/gen_tokens.dart`. الملف بنفس الشكل الأخير (`highContrast` و `blur` و `opacity` و `stroke`)، وكل أسماء v1 موجودة ما عدا `volt` و `volt-hover` و `volt-pressed` و `on-volt`.
4. اللي بيستخدم `volt` في الكود: `booking_row.dart`، `booking_ticket.dart`، `facility_card.dart`، `slot_chip.dart`، `sprint_theme.dart`، `sprint_extras.dart`، `token_gallery.dart`، `sprint_logo.dart`، `sprint_splash.dart`. البديل المؤقت لحد ما كل مكون ييجي دوره: `surface-sunken` بنص `warning` لـ "فاضل"، و `selected` بنص `on-selected` لشريط ميعاد التذكرة.
5. `primary` كنص أو أيقونة بيبقى `primary-ink`. ده أكتر تعديل متكرر، لأن `primary` ثابت في الـ Dark ومش بيتقري كنص (3.4:1).
6. الاختبارات اللي بتتغير، ومعاها السبب في الـ PR:
   - `token_contrast_test.dart`: أزواج `primary` كنص تبقى `primary-ink`، وأزواج `volt` تتشال، والقيم المتقاسة بتاعة C1 و C2 تتحدّث، ويتضاف: `on-selected` على `selected`، و `on-badge` على `badge`، و `ink-muted` على `surface-track` و `row-selected`.
   - `slot_chip_test`، `booking_ticket_test`، `facility_card_test`، `sprint_button_test`، `sprint_logo_test`، `splash_test`، `source_scan_test`: فيهم `volt`.

الأزواج دي كلها متقاسة على `tokens.json` بنفس حدود الاختبار، في الثيمين ومع زيادة التباين، وعدّت. المتقاس حساب، مش تشغيل للاختبار نفسه.

## الـ tokens اللي اتغير معناها

| الاسم | كان | بقى |
| --- | --- | --- |
| `primary` | أزرق، وبيفتح في الـ Dark | برتقاني ثابت في الثيمين |
| `primary` للمختار | اليوم والساعة والتاب | اليوم والفلتر `selected`، والساعة بخامة المكان، والتاب `primary-ink` |
| `primary-soft` | أزرق فاتح | رمادي هادي |
| `volt` | فاضل قليل، والحجز الجاي | اتشال. "فاضل" نص `warning` |
| `warning-soft` | أصفر فاتح | رمادي |
| `control-border` | حدود الخانات والـ chips | حد مكان رفع الصورة بس. الخانات من غير حدود |
| `focus-ring` | أزرق، وليموني في الـ Dark | أسود، وبرتقاني فاتح في الـ Dark |
| `radius-sm` / `md` / `lg` / `xl` | 8 / 12 / 16 / 24 | 18 / 24 / 28 / 34 |
| `radius-md` للأزرار | 12 | الأزرار كلها `radius-full` |
| `shadow-sheet` | الشيتات | ظل التذكرة فوق الصورة |
| `blur-bar` | 10 | 30 |
| `day-circle` | 40 | 39 |
| `control-height-sm` | 36 | 44 |
| `bp-expanded` | 840 | 1024 |
| `content-max` | 1200 | 1240 |
| `rail-width` و `sidebar-width` | مستخدمين | متسابين للكود بس |
| `chart-1` لـ `chart-5` | سلاسل البيانات | زي ما هي (قرار X6)، ومش مستخدمة في أي شاشة مرسومة. خريطة الزحمة والأعمدة بـ `heat-1` لـ `heat-6` |

## الـ widgets

| في الكود | في v2 |
| --- | --- |
| `BookingTicket` | الأكبر. بقى حاوية: جسم وكعب بمحتوى حر، بالطول أو بالعرض، وقطع فاضي فعلًا (`ShapeBorder` مشترك للشكل والظل والـ clip). التذكرة بالـ QR استخدام منه |
| `AppNavigation` و `sprint_nav_rail` و `sprint_sidebar` | شكلين بس: عايم، وشريط ويب من 1024. الـ rail والـ sidebar بيتشالوا |
| `SlotChip` | حالة جديدة: خصم. و `past` مش مرسوم. المختار بصورة المكان |
| `FacilityCard` | صورة كاملة بدل كارت، وشكلين: موزاييك وبالعرض |
| `DayStrip` | كبسولة، 7 مفتوحين و7 مقفولين، ومن غير نقطة التوفر |
| `BookingRow` | `BookingCard` |
| `SettingsRow` | `ListRow` |
| `SegmentedControl` | `Segmented` |
| `SprintPopover` و `SprintSheet` | `Menu` على كل المقاسات |
| `WideDialog` و `AdaptiveDialog` | `Dialog` واحد |
| `NotificationBell` | على كل المقاسات، مش compact بس |
| `AdaptiveAppBar` | مش مستخدم. `PhotoHeader` أو عنوان الصفحة |
| `StatusBadge` | مدموج فيه شارة التوثيق |
| `Avatar` | اتشال، مفيش صورة شخصية ولا حرف |
| `SprintToast`، `Skeleton`، `SprintBanner`، `CodeEntry`، `DemoCodeNotice`، `Checkbox`، `Radio`، `FilterChip`، `AccountGatePrompt`، `NotificationCard` | مالهمش صفحة في v2. السلوك من صفحة v1 والألوان والزوايا من v2، والشكل من الشاشة نفسها في `canvas/` |

الزجاج (`BackdropFilter`) في الشريط العايم محتاج تجربة على أجهزة أندرويد ضعيفة. البديل: `nav-surface` من غير blur، وفرقه بسيط لأنه 94%.

## قرارات قديمة اتغيرت

دي قرارات عثمان من نوفمبر وديسمبر اللي v2 بيحل محلها. الباقي كله لسه شغال.

| القرار | كان | بقى |
| --- | --- | --- |
| 18 وتوابعه، X17 (`DayStrip`) | دايرة وذيل، والأيام بتتفرد، ونقطة توفر | كبسولة واحدة، والأيام جنب بعض، ومن غير نقطة |
| U5، H5، قرار 2026-11-18 للتنقل | rail و sidebar، والإشعارات وجهة من medium | نفس الشريط، والإشعارات من الجرس و"حسابي" |
| H9 | شريط عنوان iOS شفاف | مفيش شريط عنوان |
| 21 (`FilterChip`) | المختار `primary-soft` بعلامة صح | كبسولة `selected` |
| K2، H12، X16 (`Popover`، `Sheet`) | radio، وعلى compact شيت | قايمة بعلامة صح على كل المقاسات |
| X11، C1 للخانات | حد `control-border` | من غير حد. الخانة بتبان من لون الأرضية والعنوان فوقها، ومع الكتابة خط 2px |
| X3، X10 (`SlotChip`) | `volt` لـ "فاضل" | كلمة بـ `warning` |
| P1 (ترتيب الحوار) | الآمن الأول والمدمّر الأخير، وبشكل النظام | الآمن فوق بالبرتقاني والتاني تحته، وشكل واحد |
| 19 (نجاح الحجز) | علامة صح | التذكرة نفسها بتدخل |
| K1، وصورة البروفايل من feature 007 | حرف أو صورة | مفيش |
| 12 (زوايا الأزرار) | `radius-md` | `radius-full` |

**لسه شغالين زي ما هم:** H1 (زيادة التباين والنص العريض، والقيم في `highContrast`)، H2 (تكبير لحد 300%)، H3 (متى تظهر شاشة البداية)، H7 (الـ haptics)، H8 (أيقونة Tinted، موجودة في `logo/`)، T1 و T3 و T4 و C1 للنص، X1 (hover و pressed والفوكس)، X2 (من غير فعل أمر)، X5 (`ink-disabled` للأزرار المقفولة بس)، X6، X7، X9، V1 (الوقت ما يتقسمش).

**محتاجين كلمة من عثمان** لما ييجي دورهم:

- التصميم مرسوم لحد 200%، والقرار 300%. الأماكن الضيقة (كعب التذكرة، مربعات الساعات) محتاجة تجربة في التطبيق.
- اسم اليوم 10 ومش بيكبر، واسم التاب بيقف عند 13. دول استثناءين من H2.
- الخانات من غير حد: أرضيتها قريبة من لون الكارت (1.1:1)، فاللي نظره ضعيف ممكن ما يشوفش حدودها. زيادة التباين ممكن ترجّع الحد.

## الـ BRD

اتعدل في خطوة 1. اللي الكود لازم يلحقه:

| القاعدة | المبني | المطلوب |
| --- | --- | --- |
| BR-30، BR-40 | زرار الإلغاء بيختفي بعد الـ cutoff | لحد بداية الميعاد، والحوار بيقول الفلوس بترجع ولا لأ |
| BR-08 | 3 ساعات | ساعتين (إعداد) |
| BR-14 | بلا حد | 3 مجاني جايين |
| BR-09، BR-10 | المدرب إجباري في الحمام | سباحة حرة أو مع كابتن |
| BR-49 | مش موجود | "النوع" في الحساب، ومواعيد لكل مجموعة |
| BR-22، BR-23، FR-VER-02 | موافقة تلقائية من الشيت | مقفولة، والمراجعة يدوي |
| BR-36، FR-MYB-03 | صورة في تعديل البيانات | تتشال |
| BR-50، BR-51، FR-AUTH-05 | مش موجود | حذف الحساب |
| BR-39 | push محاكى | 3 إيميلات في صندوق البريد المحاكى، وشاشة الإضافة للشاشة الرئيسية |
| القسم 6 | 7 أدوار | `RECEPTIONIST` |
| BR-20، US-24 | مقفول (`applyOffers`) | مرسوم ومطبق على السعر |

## إزاي تستخدم التصميم

1. الشاشة من `screens-map.md`، وصورتها من `screens/<page>/<Board>.jpg`.
2. المقاسات الدقيقة من `canvas/ticket/<Board>.dc.html`. ده HTML بـ inline styles ومعاه منطق الشاشة: الحالات والنصوص والحسابات. الصور في `canvas/ticket/img/`.
3. لو الصورة والـ README اختلفوا، الـ README للقواعد، والـ canvas للشكل، ويتسأل عثمان.
4. الأرقام والأسماء والأسعار عينة. الأوصاف والعناوين (مجمع سبرباي) محتاجة د. سارة.
5. المربع المنقّط "للعرض بس" في شاشات المسح مش جزء من المنتج.

التصميم الشغال اللي بيتجرب بالضغط: https://claude.ai/artifact/G4fvdaNaW87v2tQ8b4yGUJ . لو اتغير هناك، النسخة دي محتاجة تتحدّث. لترجيع الملفات للـ canvas: `python3 canvas/join.py ticket out`.

## الناقص

- الـ Dark للتابلت والويب. الموبايل مرسوم منه 23 شاشة، والألوان كلها محددة.
- الـ splash: لسه بالبرق والأزرق في الكود، ومفيش بديل مرسوم.
- الإنجليزي (LTR).
- رسومات الـ Lottie، كانت كلها على البرق.
- رفع شيت التوثيق، والإشعار الترويجي (FR-MKT-02)، ومسؤول الجهة (شاشات الأدمن على جهته بس).
- هوم الحاجز وقت التحميل، وشاشة "مفيش اتصال".
- قيم زيادة التباين ودرجات الـ hover محسوبة مش مرسومة.
