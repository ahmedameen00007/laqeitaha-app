# مراجعة متطلبات Flutter Final Project

تمت مراجعة ملف المتطلبات المرفق يوم 4 ديسمبر 2026. هذه خريطة المتطلبات إلى النسخة المحلية الحالية من لقّيتها.

| المتطلب | التنفيذ |
| --- | --- |
| 3–4 شاشات | أكثر من عشر صفحات داخل `lib/screens/` |
| go_router | `lib/app/routing.dart`، مع StatefulShellRoute للتبويبات |
| تمرير بيانات | معرف البلاغ في `/reports/:id`، ونوع البلاغ في query، وإرجاع المكان من الدليل |
| redirect guard | انتظار التهيئة، ثم الترحيب حتى اكتمال onboarding، ثم الاستكشاف |
| Row / Column / Stack | البطاقات، النماذج ورسم الترحيب |
| ListView.builder | التنبيهات ونتائج Genia |
| GridView | شبكة البلاغات المتكيفة `widgets/report_grid.dart` |
| Responsive | SafeArea وقيود عرض وWrap وأعمدة متكيفة، مع اختبارات للشاشات الصغيرة والكبيرة والنص المكبر |
| Riverpod | Providers للخدمات، FutureProvider للتهيئة، AsyncNotifier للحسابات وGenia، وController موثق في README |
| Form + validation | الترحيب والنشر والمطالبة ومفاتيح Genia، مع GlobalKey<FormState> وTextFormField |
| Dio وAPI حقيقية | `services/genia_search_service.dart` يرسل POST إلى خدمة Google، خارج Widgets |
| fromJson | نماذج البلاغ والمطالبة والتطابق والحساب وإعداد Genia |
| loading / error / empty / retry | تهيئة التطبيق وبحث Genia وأخطاء الشبكة والنتائج الفارغة وزر إعادة المحاولة |
| معالجة DioException | `services/network_errors.dart` يميز الاتصال والمهلة وأخطاء الخدمة، وGenia يعالج 429 |
| Pagination إذا لزم | كشف دفعات من 12 بطاقة عند الاقتراب من نهاية التمرير، وزر بديل للعرض؛ هذه دفعات عرض محلية، وليست pagination من API |
| SharedPreferences | المظهر والمحفوظات والحساب المختار ومهلة الحصة بعد إعادة الفتح |
| ThemeData | `theme/app_theme.dart`؛ ألوان وخطوط وأشكال مركزية |
| Image.asset | شعار التطبيق المحلي مسجل في pubspec ويعرضه Brand |
| تنظيم الكود | app / data / models / providers / screens / services / theme / widgets |
| جودة Widgets | أقسام صغيرة، const وsuper.key، States خاصة، والتخلص من Controllers |
| README | الفكرة والصور والحزم والتشغيل واختيار إدارة الحالة وحدود التجربة |
| GitHub وAPK | مستودع التسليم، ونسخة release في GitHub Releases بعد نشرها |

## تجهيز العرض

أضف مفتاحًا صالحًا من إعداد Genia قبل المناقشة وتأكد من الإنترنت والحصة. انشر بلاغ موجودات من حساب، بدّل للثاني، وابحث عن الغرض ثم أرسل المطالبة. ارجع للأول لقبولها وتأكيد التسليم. جرّب المظهر والمحفوظات بعد إعادة الفتح، وأوقف الإنترنت لعرض خطأ الشبكة وإعادة المحاولة.

الشبكة الحقيقية هنا هي خدمة Genia؛ البيانات المحلية لا تحتاج خادمًا، لكن عرض AI يحتاج إنترنت. الاختبارات الاصطناعية تتحقق من منطق التكامل ولا تثبت صلاحية مفتاح المستخدم أو توفر الخدمة لحسابه. لا تستخدم بيانات ملكية أو تواصل حقيقية أثناء العرض.
