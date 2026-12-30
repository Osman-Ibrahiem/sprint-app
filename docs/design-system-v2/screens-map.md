# خريطة الشاشات

456 لوحة في 22 صفحة، بنفس ترتيب الـ canvas. صورة كل لوحة في `screens/<الصفحة>/<الملف>.jpg`، وأصلها في `canvas/ticket/<الملف>.dc.html`.

- أول الاسم: `Tkt` حاجز وزائر، `Desk` استقبال، `Cap` مدرب، `Mgr` مدير مكان، `Adm` أدمن، `Rev` مسؤول توثيق.
- قبلهم `Web` (1440×900) أو `TabL` (1180×820) أو `Tab` (820×1180). من غيرهم موبايل 390×844.
- آخر الاسم `Dark` للداكن، و `Big` لخط 200%، و `Small` لموبايل 375×667.
- صور الموبايل بضعف المقاس، والكبيرة بـ 1.25.

**تجربة الدخول في التصميم** (الباسورد `sprint2026`): `sara@` طالبة، `mona@` مدربة، `hoda@` استقبال، `khaled@` مدير مكان، `sameh@` أدمن، `rania@` مسؤول توثيق، كلهم `example.com`.

## التذكرة

الصفحة `tkt` · US-01، US-06 لـ US-14

| الشاشة | الملف |
| --- | --- |
| 1 · الهوم | `TktHome` |
| 2 · الحجز | `TktPool` |
| 3 · الدفع | `TktPay` |
| 4 · التذكرة | `TktTicket` |
| 5 · حجوزاتي | `TktBookings` |
| 6 · المنشآت | `TktPlaces` |
| 7 · حسابي | `TktAccount` |
| الدفع · صفحة المزوّد | `TktPayGate` |
| الدفع · بنأكد | `TktPayConfirm` |
| الدفع · ماتمّش | `TktPayFailed` |
| الدفع · التأكيد اتأخر | `TktPayLate` |
| الدفع · آخر دقيقة | `TktPayLast` |
| الدفع · المهلة خلصت | `TktPayOver` |
| الهوم · من غير حجز | `TktHomeNone` |
| الهوم · قبل الميعاد بساعة | `TktHomeSoon` |
| حجوزاتي · اللي فاتت | `TktBookingsPast` |
| تذكرة فيها إلغاء | `TktTicketTennis` |
| تذكرة السباحة · إلغاء | `TktTicketPool` |
| الإلغاء قبل الميعاد بساعة | `TktTicketLate` |
| التنس | `TktTennis` |
| كرة القدم | `TktPitch` |
| الصالة | `TktHall` |
| الجيم | `TktGym` |
| الهوم · Dark | `TktHomeDark` |
| الحجز · Dark | `TktPoolDark` |
| الدفع · Dark | `TktPayDark` |
| حجوزاتي · Dark | `TktBookingsDark` |
| المنشآت · Dark | `TktPlacesDark` |
| حسابي · Dark | `TktAccountDark` |
| الحمام · سباحة حرة | `TktPoolFree` |
| الحمام · حساب راجل | `TktPoolMen` |
| الجيم · ساعتين | `TktGymTwo` |
| تذكرة الجيم | `TktTicketGym` |
| تذكرة ملعب الكورة | `TktTicketPitch` |
| المجاني · الحد الأقصى | `TktGymFull` |
| الجيم · حساب راجل | `TktGymMen` |

## الحجز على الويب

الصفحة `web` · US-01، US-06 لـ US-12

| الشاشة | الملف |
| --- | --- |
| 1 · الرئيسية | `WebHome` |
| 2 · المنشآت | `WebPlaces` |
| 3 · اختيار الميعاد | `WebPool` |
| 7 كباتن و8 حارات | `WebPoolMany` |
| 4 · الدفع | `WebPay` |
| مزوّد الدفع | `WebPayGate` |
| 5 · تم الحجز | `WebPayDone` |
| الدفع ماتمّش | `WebPayFailed` |
| التنس، وعليه عرض | `WebTennis` |
| صالة الحديد | `WebGym` |
| ملعب الاستاد | `WebPitch` |
| الصالة المغطاة | `WebHall` |
| التذكرة من الرئيسية | `WebTicket` |

## الحجز على التابلت

الصفحة `tab` · US-01، US-06 لـ US-12

| الشاشة | الملف |
| --- | --- |
| 1 · الرئيسية، بالطول | `TabHome` |
| 2 · المنشآت | `TabPlaces` |
| 3 · اختيار الميعاد | `TabPool` |
| 4 · الدفع | `TabPay` |
| 5 · تم الحجز | `TabPayDone` |
| 1 · الرئيسية، بالعرض | `TabLHome` |
| 2 · المنشآت | `TabLPlaces` |
| 3 · اختيار الميعاد | `TabLPool` |
| 4 · الدفع | `TabLPay` |
| 5 · تم الحجز | `TabLPayDone` |
| التنس | `TabTennis` |
| صالة الحديد | `TabGym` |
| ملعب الاستاد | `TabPitch` |
| الصالة المغطاة | `TabHall` |
| التذكرة | `TabTicket` |
| التنس | `TabLTennis` |
| صالة الحديد | `TabLGym` |
| ملعب الاستاد | `TabLPitch` |
| الصالة المغطاة | `TabLHall` |
| التذكرة | `TabLTicket` |

## الدخول وحجوزاتي وحسابي على الويب

الصفحة `stuweb` · US-01 لـ US-04، US-13، US-14

| الشاشة | الملف |
| --- | --- |
| زائر · الرئيسية | `WebHomeGuest` |
| زائر · المنشآت | `WebPlacesGuest` |
| زائر · عند المتابعة | `WebGate` |
| زائر · حجوزاتي | `WebBookingsGuest` |
| زائر · حسابي | `WebAccountGuest` |
| 1 · تسجيل الدخول | `WebSignIn` |
| 2 · إنشاء حساب | `WebSignUp` |
| 3 · تأكيد الإيميل | `WebConfirm` |
| استرجاع الباسورد | `WebForgot` |
| باسورد جديد | `WebReset` |
| 4 · حجوزاتي | `WebBookings` |
| إيصال الدفع | `WebReceipt` |
| اللي فاتت | `WebBookingsPast` |
| 5 · حسابي | `WebAccount` |
| الإشعارات | `WebNotes` |
| تعديل البيانات | `WebEdit` |
| تأكيد الإيميل الجديد | `WebEditMail` |
| تغيير الباسورد | `WebPassword` |
| حذف الحساب | `WebDelete` |
| الحساب اتحذف | `WebDeleted` |
| حساب جديد | `WebAccountNew` |
| طلب التوثيق | `WebVerify` |
| الطلب اتبعت | `WebVerifySent` |

## الدخول وحجوزاتي وحسابي على التابلت

الصفحة `stutab` · US-01 لـ US-04، US-13، US-14

| الشاشة | الملف |
| --- | --- |
| زائر · الرئيسية | `TabHomeGuest` |
| زائر · المنشآت | `TabPlacesGuest` |
| زائر · عند المتابعة | `TabGate` |
| زائر · حجوزاتي | `TabBookingsGuest` |
| زائر · حسابي | `TabAccountGuest` |
| 1 · تسجيل الدخول | `TabSignIn` |
| 2 · إنشاء حساب | `TabSignUp` |
| 3 · تأكيد الإيميل | `TabConfirm` |
| استرجاع الباسورد | `TabForgot` |
| باسورد جديد | `TabReset` |
| 4 · حجوزاتي | `TabBookings` |
| إيصال الدفع | `TabReceipt` |
| اللي فاتت | `TabBookingsPast` |
| 5 · حسابي | `TabAccount` |
| الإشعارات | `TabNotes` |
| تعديل البيانات | `TabEdit` |
| تأكيد الإيميل الجديد | `TabEditMail` |
| تغيير الباسورد | `TabPassword` |
| حذف الحساب | `TabDelete` |
| الحساب اتحذف | `TabDeleted` |
| حساب جديد | `TabAccountNew` |
| طلب التوثيق | `TabVerify` |
| الطلب اتبعت | `TabVerifySent` |
| زائر · الرئيسية | `TabLHomeGuest` |
| زائر · المنشآت | `TabLPlacesGuest` |
| زائر · عند المتابعة | `TabLGate` |
| زائر · حجوزاتي | `TabLBookingsGuest` |
| زائر · حسابي | `TabLAccountGuest` |
| 1 · تسجيل الدخول | `TabLSignIn` |
| 2 · إنشاء حساب | `TabLSignUp` |
| 3 · تأكيد الإيميل | `TabLConfirm` |
| استرجاع الباسورد | `TabLForgot` |
| باسورد جديد | `TabLReset` |
| 4 · حجوزاتي | `TabLBookings` |
| إيصال الدفع | `TabLReceipt` |
| اللي فاتت | `TabLBookingsPast` |
| 5 · حسابي | `TabLAccount` |
| الإشعارات | `TabLNotes` |
| تعديل البيانات | `TabLEdit` |
| تأكيد الإيميل الجديد | `TabLEditMail` |
| تغيير الباسورد | `TabLPassword` |
| حذف الحساب | `TabLDelete` |
| الحساب اتحذف | `TabLDeleted` |
| حساب جديد | `TabLAccountNew` |
| طلب التوثيق | `TabLVerify` |
| الطلب اتبعت | `TabLVerifySent` |

## العروض وتفاصيل المنشأة

الصفحة `info` · US-24، FR-CAT-02، FR-CAT-04

| الشاشة | الملف |
| --- | --- |
| عرض التنس، من جوه | `TktTennisDeal` |
| عرض الحمام | `TktPoolDeal` |
| 8 حارات | `TktPoolMany` |
| 7 كباتن | `TktPoolCoaches` |
| تفاصيل الحمام | `TktInfoPool` |
| تفاصيل التنس | `TktInfoTennis` |
| تفاصيل صالة الحديد | `TktInfoGym` |
| تفاصيل ملعب الاستاد | `TktInfoPitch` |
| تفاصيل الصالة | `TktInfoHall` |
| تفاصيل الحمام · Dark | `TktInfoPoolDark` |

## الأدمن

الصفحة `adm` · US-05، US-20، US-21، US-24، FR-OPS، FR-AST-01

| الشاشة | الملف |
| --- | --- |
| 1 · الرئيسية | `AdmHome` |
| التقارير | `AdmReports` |
| تقارير جهة واحدة | `AdmReportsUnit` |
| الإشعارات | `AdmNotes` |
| سجل التعديلات | `AdmLog` |
| 4 · حسابي | `AdmAccount` |
| الأدمن في وضع الحجز | `AdmAsBooker` |
| 2 · المنشآت | `AdmPlaces` |
| إعداد منشأة | `AdmPlace` |
| جدول السيدات والرجال | `AdmHours` |
| تأكيد الجدول | `AdmHoursSure` |
| جدول من غير فصل | `AdmHoursOpen` |
| الأسعار | `AdmPrices` |
| سعر غلط | `AdmPricesWrong` |
| منشأة مجانية | `AdmPricesFree` |
| الحارات والعدد | `AdmUnits` |
| العدد أقل من المحجوز | `AdmUnitsLow` |
| منشأة جديدة | `AdmNew` |
| بيانات ناقصة | `AdmNewErrors` |
| منشأة لسه مخفية | `AdmPlaceNew` |
| الوصف والمكان | `AdmAbout` |
| عهدة المكان | `AdmAssets` |
| قطعة من العهدة | `AdmAsset` |
| إضافة للعهدة | `AdmAssetNew` |
| 3 · طلبات التوثيق | `AdmVerify` |
| مراجعة طلب | `AdmRequest` |
| صورة الكارنيه | `AdmRequestBig` |
| رفض بسبب | `AdmRequestNo` |
| مفيش طلبات | `AdmVerifyNone` |
| مسؤول التوثيق | `RevHome` |
| طلب عند مسؤول التوثيق | `RevRequest` |
| حساب مسؤول التوثيق | `RevAccount` |
| مسؤول التوثيق في وضع الحجز | `RevAsBooker` |
| الصلاحيات | `AdmRoles` |
| مدير مكان | `AdmPerson` |
| مسؤول جهة | `AdmPersonUnit` |
| الأدمن الوحيد | `AdmPersonOnly` |
| إضافة شخص | `AdmAdd` |
| العروض | `AdmOffers` |
| عرض جديد | `AdmOfferSet` |
| عرض فاضي | `AdmOffer` |
| الإعدادات | `AdmSettings` |
| إعدادات مكان واحد | `AdmSettingsPlace` |
| إعداد مش منطقي | `AdmSettingsBad` |
| الرئيسية · Dark | `AdmHomeDark` |

## الأدمن على الويب

الصفحة `admweb` · زي الأدمن

| الشاشة | الملف |
| --- | --- |
| 1 · الرئيسية | `WebAdmHome` |
| التقارير | `WebAdmReports` |
| السجل | `WebAdmLog` |
| 2 · المنشآت | `WebAdmPlaces` |
| الأسعار | `WebAdmPrices` |
| الأقسام والعدد | `WebAdmUnits` |
| الوصف والمكان | `WebAdmAbout` |
| العهدة | `WebAdmAssets` |
| قطعة من العهدة | `WebAdmAsset` |
| إضافة للعهدة | `WebAdmAssetNew` |
| منشأة جديدة | `WebAdmNew` |
| 3 · التوثيق | `WebAdmVerify` |
| الصلاحيات | `WebAdmRoles` |
| إضافة شخص | `WebAdmAdd` |
| العروض | `WebAdmOffers` |
| الإعدادات | `WebAdmSettings` |
| 4 · حسابي | `WebAdmAccount` |

## الأدمن على التابلت

الصفحة `admtab` · زي الأدمن

| الشاشة | الملف |
| --- | --- |
| 1 · الرئيسية | `TabAdmHome` |
| التقارير | `TabAdmReports` |
| السجل | `TabAdmLog` |
| 2 · المنشآت | `TabAdmPlaces` |
| المواعيد | `TabAdmHours` |
| الأسعار | `TabAdmPrices` |
| الأقسام والعدد | `TabAdmUnits` |
| الوصف والمكان | `TabAdmAbout` |
| العهدة | `TabAdmAssets` |
| قطعة من العهدة | `TabAdmAsset` |
| إضافة للعهدة | `TabAdmAssetNew` |
| منشأة جديدة | `TabAdmNew` |
| 3 · التوثيق | `TabAdmVerify` |
| الصلاحيات | `TabAdmRoles` |
| إضافة شخص | `TabAdmAdd` |
| العروض | `TabAdmOffers` |
| الإعدادات | `TabAdmSettings` |
| 4 · حسابي | `TabAdmAccount` |
| 1 · الرئيسية | `TabLAdmHome` |
| التقارير | `TabLAdmReports` |
| السجل | `TabLAdmLog` |
| 2 · المنشآت | `TabLAdmPlaces` |
| الأسعار | `TabLAdmPrices` |
| الأقسام والعدد | `TabLAdmUnits` |
| الوصف والمكان | `TabLAdmAbout` |
| العهدة | `TabLAdmAssets` |
| قطعة من العهدة | `TabLAdmAsset` |
| إضافة للعهدة | `TabLAdmAssetNew` |
| منشأة جديدة | `TabLAdmNew` |
| 3 · التوثيق | `TabLAdmVerify` |
| الصلاحيات | `TabLAdmRoles` |
| إضافة شخص | `TabLAdmAdd` |
| العروض | `TabLAdmOffers` |
| الإعدادات | `TabLAdmSettings` |
| 4 · حسابي | `TabLAdmAccount` |

## مدير المكان

الصفحة `mgr` · US-18، US-19، US-21، US-22

| الشاشة | الملف |
| --- | --- |
| 1 · اليوم | `MgrHome` |
| 2 · الحجوزات | `MgrBookings` |
| الحجز | `MgrBooking` |
| إلغاء بسبب | `MgrCancel` |
| الحجز اتلغى | `MgrCancelled` |
| يوم مقفول | `MgrBookingsFri` |
| الأماكن المقفولة | `MgrClosures` |
| قفل مكان | `MgrClose` |
| تأكيد القفل | `MgrCloseSure` |
| قفل من غير حجوزات | `MgrCloseFree` |
| البلاغات | `MgrReports` |
| بلاغ عاجل | `MgrReport` |
| بلاغ بيتصلح | `MgrReportFix` |
| 3 · الفريق | `MgrTeam` |
| موظف الاستقبال | `MgrMember` |
| المدرب | `MgrCoach` |
| إضافة للفريق | `MgrAdd` |
| الحساب موجود | `MgrAddFound` |
| مفيش حساب | `MgrAddNone` |
| التقارير | `MgrStats` |
| 4 · حسابي | `MgrAccount` |
| المسح | `MgrScan` |
| الإشعارات | `MgrNotes` |
| المدير في وضع الحجز | `MgrAsBooker` |
| اليوم · Dark | `MgrHomeDark` |
| العهدة | `MgrAssets` |
| قطعة من العهدة | `MgrAsset` |
| إضافة للعهدة | `MgrAssetNew` |
| بيانات ناقصة | `MgrAssetErrors` |

## مدير المكان على الويب

الصفحة `mgrweb` · زي مدير المكان

| الشاشة | الملف |
| --- | --- |
| 1 · اليوم | `WebMgrHome` |
| المسح | `WebMgrScan` |
| التقارير | `WebMgrStats` |
| 2 · الحجوزات | `WebMgrBookings` |
| قفل مكان | `WebMgrClosures` |
| البلاغات | `WebMgrReports` |
| 3 · الفريق | `WebMgrTeam` |
| إضافة للفريق | `WebMgrAdd` |
| 4 · حسابي | `WebMgrAccount` |
| العهدة | `WebMgrAssets` |
| إضافة للعهدة | `WebMgrAssetNew` |

## مدير المكان على التابلت

الصفحة `mgrtab` · زي مدير المكان

| الشاشة | الملف |
| --- | --- |
| 1 · اليوم | `TabMgrHome` |
| المسح | `TabMgrScan` |
| التقارير | `TabMgrStats` |
| 2 · الحجوزات | `TabMgrBookings` |
| قفل مكان | `TabMgrClosures` |
| البلاغات | `TabMgrReports` |
| 3 · الفريق | `TabMgrTeam` |
| إضافة للفريق | `TabMgrAdd` |
| 4 · حسابي | `TabMgrAccount` |
| العهدة | `TabMgrAssets` |
| إضافة للعهدة | `TabMgrAssetNew` |
| 1 · اليوم | `TabLMgrHome` |
| المسح | `TabLMgrScan` |
| التقارير | `TabLMgrStats` |
| 2 · الحجوزات | `TabLMgrBookings` |
| قفل مكان | `TabLMgrClosures` |
| البلاغات | `TabLMgrReports` |
| 3 · الفريق | `TabLMgrTeam` |
| إضافة للفريق | `TabLMgrAdd` |
| 4 · حسابي | `TabLMgrAccount` |
| العهدة | `TabLMgrAssets` |
| إضافة للعهدة | `TabLMgrAssetNew` |

## الاستقبال

الصفحة `desk` · US-15، US-16، US-22

| الشاشة | الملف |
| --- | --- |
| 1 · الاستقبال | `DeskHome` |
| 2 · المسح | `DeskScan` |
| 3 · المطابقة | `DeskCheck` |
| 4 · الحضور اتسجل | `DeskDone` |
| حجوزات الساعة | `DeskList` |
| حساب الاستقبال | `DeskAccount` |
| المطابقة · حساب خارجي | `DeskCheckOut` |
| متسجل قبل كده | `DeskAgain` |
| ميعاد تاني | `DeskOther` |
| مكان تاني | `DeskPlace` |
| التسجيل لسه مفتحش | `DeskEarly` |
| حجز ملغي | `DeskGone` |
| الكود مش مقروء | `DeskNone` |
| رقم الحجز | `DeskCode` |
| رقم غلط | `DeskCodeWrong` |
| الكاميرا مش مسموحة | `DeskNoCam` |
| البحث بالاسم | `DeskListAll` |
| مفيش نتيجة | `DeskListNone` |
| البلاغات | `DeskReports` |
| بلاغ جديد | `DeskReport` |
| الاستقبال · Dark | `DeskHomeDark` |
| الحجوزات · Dark | `DeskListDark` |
| الموظف في وضع الحجز | `DeskAsBooker` |

## الاستقبال على التابلت والويب

الصفحة `deskwide` · US-15، US-16، US-22

| الشاشة | الملف |
| --- | --- |
| 1 · دلوقتي | `TabLDeskHome` |
| 2 · المسح | `TabLDeskScan` |
| 3 · مطابقة الكارنيه | `TabLDeskCheck` |
| 4 · الحضور اتسجل | `TabLDeskDone` |
| حسابي | `TabLDeskAccount` |
| بلاغ جديد | `TabLDeskReport` |
| 1 · دلوقتي | `TabDeskHome` |
| 2 · المسح | `TabDeskScan` |
| 3 · مطابقة الكارنيه | `TabDeskCheck` |
| 4 · الحضور اتسجل | `TabDeskDone` |
| حسابي | `TabDeskAccount` |
| بلاغ جديد | `TabDeskReport` |
| 1 · دلوقتي | `WebDeskHome` |
| 2 · المسح | `WebDeskScan` |
| 3 · مطابقة الكارنيه | `WebDeskCheck` |
| 4 · الحضور اتسجل | `WebDeskDone` |
| حسابي | `WebDeskAccount` |
| بلاغ جديد | `WebDeskReport` |

## المدرب

الصفحة `coach` · US-15 لـ US-17، US-22

| الشاشة | الملف |
| --- | --- |
| 1 · حصصي | `CapHome` |
| 2 · مين وصل | `CapSession` |
| حصة خلصت | `CapSessionPast` |
| حصة جاية | `CapSessionNext` |
| تسجيل من عند المدرب | `CapScan` |
| حساب المدرب | `CapAccount` |
| البلاغات | `CapReports` |
| بلاغ جديد | `CapReport` |
| بلاغ ناقص | `CapReportErrors` |
| الإشعارات | `CapNotes` |
| مفيش حصص النهارده | `CapHomeNone` |
| المدرب في وضع الحجز | `CapAsBooker` |
| حصصي · Dark | `CapHomeDark` |
| مين وصل · Dark | `CapSessionDark` |

## المدرب على التابلت والويب

الصفحة `capwide` · US-15 لـ US-17، US-22

| الشاشة | الملف |
| --- | --- |
| 1 · حصصي | `TabLCapHome` |
| 2 · تسجيل الحضور | `TabLCapScan` |
| البلاغات | `TabLCapReports` |
| حسابي | `TabLCapAccount` |
| 1 · حصصي | `TabCapHome` |
| 2 · تسجيل الحضور | `TabCapScan` |
| البلاغات | `TabCapReports` |
| حسابي | `TabCapAccount` |
| 1 · حصصي | `WebCapHome` |
| 2 · تسجيل الحضور | `WebCapScan` |
| البلاغات | `WebCapReports` |
| حسابي | `WebCapAccount` |

## مسؤول التوثيق على التابلت والويب

الصفحة `revwide` · US-05

| الشاشة | الملف |
| --- | --- |
| 1 · الطلبات | `TabLRevHome` |
| حسابي | `TabLRevAccount` |
| 1 · الطلبات | `TabRevHome` |
| حسابي | `TabRevAccount` |
| 1 · الطلبات | `WebRevHome` |
| حسابي | `WebRevAccount` |

## الدخول والحساب

الصفحة `auth` · US-02، US-03، وحذف الحساب

| الشاشة | الملف |
| --- | --- |
| الزائر · الخطوة محتاجة حساب | `TktGate` |
| تسجيل الدخول | `TktSignIn` |
| إنشاء حساب | `TktSignUp` |
| تأكيد الإيميل | `TktConfirm` |
| الرجوع لنفس الحجز | `TktGateReady` |
| استرجاع الباسورد | `TktForgot` |
| باسورد جديد | `TktReset` |
| الدخول · بيانات غلط | `TktSignInWrong` |
| الدخول · متوقف مؤقتًا | `TktSignInLocked` |
| الحساب · بيانات ناقصة | `TktSignUpErrors` |
| الحساب · الإيميل متسجل | `TktSignUpTaken` |
| التأكيد · الكود غلط | `TktConfirmWrong` |
| الرجوع · الاختيار كان للرجال | `TktGateMoved` |
| الهوم · زائر | `TktHomeGuest` |
| الحجز · زائر | `TktGateOpen` |
| المنشآت · زائر | `TktPlacesGuest` |
| حجوزاتي · زائر | `TktBookingsGuest` |
| حسابي · زائر | `TktAccountGuest` |
| حسابي · قبل التوثيق | `TktAccountNew` |
| الدخول · Dark | `TktSignInDark` |
| الحساب · Dark | `TktSignUpDark` |
| التأكيد · Dark | `TktConfirmDark` |
| البيانات الشخصية | `TktProfile` |
| حذف الحساب | `TktDelete` |
| الحساب اتحذف | `TktDeleted` |
| الحذف · فيه حجز قريب | `TktDeleteWait` |
| البيانات · Dark | `TktProfileDark` |
| الحذف · Dark | `TktDeleteDark` |

## الإشعارات والإيصال والبيانات

الصفحة `notes` · US-12 لـ US-14، FR-NTF، FR-PAY-03

| الشاشة | الملف |
| --- | --- |
| الإشعارات | `TktNotes` |
| تذكير بالميعاد | `TktNotesSoon` |
| حساب جديد · نتيجة التوثيق | `TktNotesOk` |
| مفيش إشعارات | `TktNotesNew` |
| طلب إذن الإشعارات | `TktAllow` |
| على الموبايل من برا | `TktPush` |
| الإشعارات · Dark | `TktNotesDark` |
| بعد أول حجز، على آيفون | `TktAddHome` |
| بعد أول حجز، على أندرويد | `TktAddHomeAndroid` |
| إيميل تأكيد الحجز | `MailBooked` |
| إيميل التذكير | `MailReminder` |
| إيميل إلغاء الإدارة | `MailCancelled` |
| إيصال الدفع | `TktReceipt` |
| الإيصال · المبلغ رجع | `TktReceiptBack` |
| الإيصال · Dark | `TktReceiptDark` |
| تعديل البيانات · موثّق | `TktEdit` |
| تعديل البيانات · خارجي | `TktEditNew` |
| التعديل · بيانات ناقصة | `TktEditErrors` |
| ترك التعديلات | `TktEditLeave` |
| تأكيد الإيميل الجديد | `TktEditMail` |
| تغيير الباسورد | `TktPassword` |
| الباسورد الحالي غلط | `TktPasswordWrong` |
| التعديل · Dark | `TktEditDark` |
| الباسورد · Dark | `TktPasswordDark` |

## طلب التوثيق

الصفحة `verify` · US-04

| الشاشة | الملف |
| --- | --- |
| طلب التوثيق | `TktVerify` |
| الصورة اتضافت | `TktVerifyPhoto` |
| الطلب اتبعت | `TktVerifySent` |
| بعد الموافقة | `TktVerifyDone` |
| بيانات ناقصة | `TktVerifyErrors` |
| رقم قومي متكرر | `TktVerifyDup` |
| طلب التوثيق · Dark | `TktVerifyDark` |
| حسابي · قيد المراجعة | `TktAccountPending` |
| حسابي · موثّق | `TktAccountOk` |
| حسابي · الطلب اترفض | `TktAccountRejected` |
| حسابي · التوثيق انتهى | `TktAccountExpired` |

## أيقونة التطبيق

الصفحة `icon`

| الشاشة | الملف |
| --- | --- |
| 1 · الملعب تذكرة (المختارة) | `IconCourt` |
| 2 · حرف السين | `IconSeen` |
| 3 · السين على التذكرة | `IconBoth` |
| 4 · الكورة سابقة التذكرة | `IconRun` |
| 5 · الكود كورة | `IconCode` |

## الخط الكبير والموبايل الصغير

الصفحة `fit` · NFR-10

| الشاشة | الملف |
| --- | --- |
| الهوم · خط 200% | `TktHomeBig` |
| الحجز · خط 200% | `TktPoolBig` |
| إنشاء حساب · خط 200% | `TktSignUpBig` |
| حجوزاتي · خط 200% | `TktBookingsBig` |
| حسابي · خط 200% | `TktAccountBig` |
| الحجز · موبايل صغير | `TktPoolSmall` |
| إنشاء حساب · موبايل صغير | `TktSignUpSmall` |
| شكل الضغطة | `TktPress` |
