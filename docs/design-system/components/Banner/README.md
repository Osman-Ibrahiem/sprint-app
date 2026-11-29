# Banner

شريط جملة وأيقونة بدرجة من خمسة (US-13، US-14، BR-12، BR-31، BR-32). في الكود `SprintBanner` و `SprintBannerTone` في `lib/core/widgets/banner/`، وفي Figma `Banner` بـ property واحدة `tone`؛ الجملة والأيقونة بيتغيروا في كل instance: `hold` (`warning-soft`)، `neutral` (`surface-sunken`)، `success` (`success-soft`)، `info` (`primary-soft`)، `danger` (`danger-soft`).

- كل درجة ليها أيقونتها، فالدرجة بتتفهم من غير اللون (refactor 000، قرار U4):

| الدرجة | الخلفية | الأيقونة | جملة مثال |
| --- | --- | --- | --- |
| `hold` | `warning-soft` | ساعة رملية (hourglass) | المكان متحجز لك لحد ما المهلة تخلص |
| `neutral` | `surface-sunken` | info | مفيش أي رسوم أو عقوبة على الغياب |
| `success` | `success-soft` | دايرة فيها صح (check-circle) | الدفع اتأكد |
| `info` | `primary-soft` | info | التوثيق بيدّيك سعر الطلاب |
| `danger` | `danger-soft` | دايرة فيها X (x-circle) | الحجز اتلغى من الإدارة |

- **أيقونة الحالة على الـ start** (يمين في العربي) زي `SettingsRow` و `NotificationCard`، وفيه إجراء اختياري كزرار نص (`trailing` في الكود)، مثلًا "حجز ميعاد تاني" (قرار X12). أيقونات الدرجات وكلماتها زي U4.
- أقل ارتفاع 48 وبيكبر مع النص. الأيقونة دايمًا معاها كلام: اللون لوحده مش كفاية.
- بيتعلن كـ live region. `trailing` اختياري (زر إغلاق) وبيفضل قابل للوصول.
- `icon` اختياري: أيقونة أدق بنفس المعنى للاستخدام ده (ساعة للـ cutoff مثلًا)، وإلا أيقونة الدرجة.
- حلّ مكان `InfoBanner` في تدفق الحجز.
