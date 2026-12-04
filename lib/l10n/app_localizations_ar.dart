// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get notNow => 'ليس الآن';

  @override
  String get cancel => 'إلغاء';

  @override
  String get back => 'رجوع';

  @override
  String get continueButton => 'متابعة';

  @override
  String get remove => 'إزالة';

  @override
  String get delete => 'حذف';

  @override
  String get keepIt => 'احتفظ بها';

  @override
  String get yesDoIt => 'نعم، نفّذ';

  @override
  String get stop => 'إيقاف';

  @override
  String get pause => 'إيقاف مؤقت';

  @override
  String get save => 'حفظ';

  @override
  String get pair => 'إقران';

  @override
  String get show => 'إظهار';

  @override
  String get ask => 'اطلب';

  @override
  String get copy => 'نسخ';

  @override
  String get copied => 'تم النسخ';

  @override
  String get tryAgain => 'حاول مرة أخرى';

  @override
  String get done => 'تم';

  @override
  String get unblock => 'رفع الحظر';

  @override
  String get block => 'حظر';

  @override
  String get pick => 'اختر';

  @override
  String get set => 'تعيين';

  @override
  String get rename => 'إعادة تسمية';

  @override
  String get didntWork => 'لم ينجح ذلك. لم يتغير شيء، حاول مرة أخرى.';

  @override
  String get on => 'مفعّل';

  @override
  String get off => 'متوقف';

  @override
  String get never => 'أبدًا';

  @override
  String get thisPhone => 'هذا الهاتف';

  @override
  String get cantReadSettings => 'تعذّر على Paladin قراءة إعداداته.';

  @override
  String get starting => 'جارٍ البدء…';

  @override
  String get protectionStaysOn => 'تبقى الحماية مفعّلة في هذه الأثناء. حاول مرة أخرى، أو أعد تشغيل الهاتف إذا تكرر ذلك.';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navRules => 'القواعد';

  @override
  String get navApps => 'التطبيقات';

  @override
  String get navPending => 'قيد الانتظار';

  @override
  String get navMore => 'المزيد';

  @override
  String get thisDevice => 'هذا الجهاز';

  @override
  String get otherDevices => 'أجهزة أخرى';

  @override
  String stepOf(int step, int total) {
    return 'الخطوة $step من $total';
  }

  @override
  String get footer => 'يعمل دون إنترنت. لا يغادر شيء هذا الهاتف.';

  @override
  String get protectionOn => 'الحماية مفعّلة';

  @override
  String looserWaitTime(String time) {
    return 'التغييرات التي تخفف القيود تنتظر $time.';
  }

  @override
  String get looseningNeedsPin => 'تخفيف القيود يتطلب رمز PIN الخاص بالوالدين.';

  @override
  String get paused => 'متوقف مؤقتًا';

  @override
  String get pausedNote => 'كل شيء متوقف حتى تعيد تشغيله.';

  @override
  String get offForPass => 'متوقف لفترة سماح';

  @override
  String passNote(String when) {
    return 'يعود كل شيء للعمل $when.';
  }

  @override
  String get somethingNeedsYou => 'مفعّل، لكن هناك ما يحتاجك';

  @override
  String get turnBackOn => 'أعد تشغيل كل شيء';

  @override
  String get stopProtectingPhone => 'أوقف حماية هذا الهاتف';

  @override
  String get removePaladin => 'إزالة Paladin';

  @override
  String get turnOnFilter => 'شغّل فلتر المواقع';

  @override
  String get turnOnProtection => 'شغّل الحماية من الإزالة';

  @override
  String get pendingChanges => 'تغييرات قيد الانتظار';

  @override
  String get nothingWaiting => 'لا شيء قيد الانتظار.';

  @override
  String countingDown(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n تغيير قيد العد التنازلي.',
      many: '$n تغييرًا قيد العد التنازلي.',
      few: '$n تغييرات قيد العد التنازلي.',
      two: 'تغييران قيد العد التنازلي.',
      one: 'تغيير واحد قيد العد التنازلي.',
      zero: 'لا تغييرات.',
    );
    return '$_temp0';
  }

  @override
  String pendingSummary(int n, int r) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n تغيير ينتظر، $r جاهز الآن.',
      many: '$n تغييرًا ينتظر، $r جاهز الآن.',
      few: '$n تغييرات تنتظر، $r جاهز الآن.',
      two: 'تغييران ينتظران، $r جاهز الآن.',
      one: 'تغيير واحد ينتظر، $r جاهز الآن.',
      zero: 'لا تغييرات.',
    );
    return '$_temp0';
  }

  @override
  String get seePending => 'عرض التغييرات المنتظرة';

  @override
  String get areYouSure => 'هل أنت متأكد؟';

  @override
  String get warnRemove => 'سيؤدي هذا إلى إزالة Paladin من هذا الهاتف نهائيًا.';

  @override
  String get warnRemoveNotes => 'سيؤدي هذا إلى إزالة Paladin من هذا الهاتف نهائيًا. إلغاء تثبيته يحذف ملاحظاتك المقفلة.';

  @override
  String get warnPause => 'سيوقف هذا كل شيء حتى تستأنف.';

  @override
  String get removeTitle => 'إزالة Paladin؟';

  @override
  String get removeBody => 'سيتخلى Paladin عن هذا الهاتف الآن، ويمكنك إلغاء تثبيته.';

  @override
  String get removeBodyNotes => 'سيتخلى Paladin عن هذا الهاتف الآن، ويمكنك إلغاء تثبيته. إلغاء التثبيت يحذف ملاحظاتك المقفلة، فافتح ما تحتاجه منها أولًا.';

  @override
  String stopManagingTitle(String who) {
    return 'إيقاف إدارة $who؟';
  }

  @override
  String get stopManagingBody => 'يحتفظ ذلك الهاتف بقواعده. لإدارته مرة أخرى، أقرن الهاتفين من جديد.';

  @override
  String pauseWho(String who) {
    return 'إيقاف $who مؤقتًا؟';
  }

  @override
  String get childPausedNote => 'كل شيء متوقف على ذلك الهاتف حتى تعيد تشغيله.';

  @override
  String get stopProtectingTitle => 'إيقاف حماية هذا الهاتف؟';

  @override
  String get stopProtectingBody => 'سيتخلى Paladin عن هذا الهاتف ويترك قواعد هواتفك الأخرى. ويواصل إدارة هواتف أطفالك.';

  @override
  String get stopProtecting => 'إيقاف الحماية';

  @override
  String get yourPhone => 'هاتفك';

  @override
  String get sharesYourRules => 'يشارك قواعدك';

  @override
  String get childsPhone => 'هاتف طفل';

  @override
  String get nonePaired => 'لا أجهزة مقترنة بعد.';

  @override
  String get pairDevice => '+  إقران جهاز';

  @override
  String get protectThisToo => 'احمِ هذا الجهاز أيضًا';

  @override
  String get reportProblem => 'الإبلاغ عن مشكلة';

  @override
  String get noBrowser => 'لم يفتحه أي متصفح. اذهب إلى github.com/amrogad/paladin/issues.';

  @override
  String get parentsPhones => 'هواتف الوالدين';

  @override
  String get pairWithParent => 'الإقران بهاتف أحد الوالدين';

  @override
  String get pausePaladin => 'إيقاف Paladin مؤقتًا';

  @override
  String get needsPin => 'يتطلب رمز PIN الخاص بالوالدين';

  @override
  String waitsTime(String time) {
    return 'ينتظر $time';
  }

  @override
  String get stopManaging => 'إيقاف إدارة هذا الهاتف';

  @override
  String get blocking => 'الحظر';

  @override
  String get blockNewApps => 'حظر التطبيقات الجديدة';

  @override
  String get filterAdultSites => 'فلترة مواقع البالغين';

  @override
  String get timeLock => 'القفل الزمني';

  @override
  String get looserWait => 'التغييرات المخففة تنتظر';

  @override
  String timeLockNote(String time) {
    return 'زيادته تُطبَّق الآن. تقليله ينتظر $time.';
  }

  @override
  String get protectedApps => 'التطبيقات المحمية';

  @override
  String get protectedNote => 'لا يمكن مسح بياناتها أو إيقافها أو إلغاء تثبيتها.';

  @override
  String get protectedNoteChild => 'لا يمكن مسح بياناتها أو إيقافها أو إلغاء تثبيتها على ذلك الهاتف.';

  @override
  String get protectApp => '+  حماية تطبيق';

  @override
  String get trustedApps => 'التطبيقات الموثوقة';

  @override
  String get trustedNote => 'إعادة التثبيت من المطوّر نفسه تمر فورًا.';

  @override
  String get stopTrusting => 'إلغاء الثقة';

  @override
  String get trustApp => '+  الثقة بتطبيق';

  @override
  String get pickAppToTrust => 'اختر تطبيقًا للثقة به';

  @override
  String get pickAppToProtect => 'اختر تطبيقًا لحمايته';

  @override
  String get blockedApps => 'التطبيقات المحظورة';

  @override
  String get blockedSitesWords => 'المواقع والكلمات المحظورة';

  @override
  String get appsShowOnceSync => 'تظهر تطبيقاته هنا بعد مزامنته عبر شبكة Wi-Fi المنزلية.';

  @override
  String get nothingYet => 'لا شيء بعد.';

  @override
  String get browser => 'متصفح';

  @override
  String get unblockNeedsPin => 'رفع الحظر يتطلب رمز PIN الخاص بالوالدين';

  @override
  String unblockWaits(String time) {
    return 'رفع الحظر بعد $time';
  }

  @override
  String get blockAnApp => '+  حظر تطبيق';

  @override
  String get blockSiteOrWord => '+  حظر موقع أو كلمة';

  @override
  String get removalPending => 'الإزالة قيد الانتظار';

  @override
  String get lockedNotes => 'ملاحظات مقفلة';

  @override
  String get lockedNotesNote => 'لا تُقرأ إلا بعد انتظار تختاره.';

  @override
  String get notesBroken => 'لا يمكن قراءة ملاحظاتك المقفلة الآن. لم يُحذف شيء، أعد فتح Paladin للمحاولة مرة أخرى.';

  @override
  String noteOpensIn(String time) {
    return 'تُفتح بعد $time';
  }

  @override
  String noteOpenFor(String time) {
    return 'مفتوحة لمدة $time';
  }

  @override
  String noteLockedWaits(String time) {
    return 'مقفلة · تنتظر $time';
  }

  @override
  String get deleteNoteTip => 'حذف الملاحظة';

  @override
  String get lockNote => '+  قفل ملاحظة';

  @override
  String deleteNoteTitle(String title) {
    return 'حذف \"$title\"؟';
  }

  @override
  String get deleteNoteBody => 'ستُحذف نهائيًا ولن يتمكن أحد من قراءتها بعد ذلك. احتفظ بنسخة ورقية من أي شيء لا يمكنك فقدانه.';

  @override
  String get noteLockedAgain => 'تلك الملاحظة مقفلة مجددًا.';

  @override
  String get lockItAgain => 'أقفلها مجددًا';

  @override
  String get lockNoteTitle => 'قفل ملاحظة';

  @override
  String get noteNameHint => 'الاسم، مثل مفتاح التوقيع';

  @override
  String get noteTextHint => 'النص المراد قفله';

  @override
  String get showTyping => 'إظهار ما تكتبه';

  @override
  String get hideTyping => 'إخفاء ما تكتبه';

  @override
  String get readingWaits => 'قراءتها تنتظر';

  @override
  String get noteStays => 'تبقى على هذا الهاتف فقط. إزالة Paladin تحذفها.';

  @override
  String get lockNoteButton => 'قفل الملاحظة';

  @override
  String get readyNow => 'جاهز الآن';

  @override
  String timeLeft(String time) {
    return 'متبقٍ $time';
  }

  @override
  String get doIt => 'نفّذ';

  @override
  String get notHeardYet => 'لم يتصل بعد. تظهر تطبيقاته هنا بعد مزامنته عبر شبكة Wi-Fi المنزلية.';

  @override
  String get changesApplyAtOnce => 'التغييرات التي تجريها هنا تُطبَّق فورًا.';

  @override
  String get pauseThisPhone => 'إيقاف هذا الهاتف مؤقتًا';

  @override
  String get siteFilter => 'فلتر المواقع';

  @override
  String get agreeTurnOn => 'موافق، شغّله';

  @override
  String get disclosure => 'يستخدم Paladin خدمة إمكانية الوصول في Android لقراءة شريط العنوان في متصفحك وحظر مواقع البالغين وعمليات البحث عنها.';

  @override
  String get disclosureStandard =>
      'يستخدم Paladin خدمة إمكانية الوصول في Android لقراءة شريط العنوان في متصفحك وحظر مواقع البالغين وعمليات البحث عنها، ولإيقاف شاشات الإعدادات التي قد تعطّله.';

  @override
  String get disclosurePrivacy => 'يتم الفحص على هذا الهاتف. لا يُحفظ شيء ولا يُرسل.';

  @override
  String get filterIsOn => 'فلتر المواقع مفعّل.';

  @override
  String get greyedOut => 'الخيار باهت؟ في معلومات تطبيق Paladin، اضغط على النقاط الثلاث ثم السماح بالإعدادات المقيدة.';

  @override
  String get howFirm => 'ما مدى صرامة Paladin؟';

  @override
  String get standard => 'عادي';

  @override
  String get standardNote => 'يُعدّ من هنا. يمكن إيقافه من الإعدادات.';

  @override
  String get strong => 'قوي';

  @override
  String get strongNote => 'لا يمكن إيقافه أو إلغاء تثبيته في لحظة ضعف. يحتاج إلى حاسوب مرة واحدة.';

  @override
  String get uninstallProtection => 'الحماية من الإزالة';

  @override
  String get uninstallBody => 'لا يمكن إلغاء تثبيت Paladin إلا بعد إيقافه مؤقتًا.';

  @override
  String get uninstallOn => 'الحماية من الإزالة مفعّلة.';

  @override
  String get turnItOn => 'شغّلها';

  @override
  String get strongTitle => 'الوضع القوي يحتاج إلى حاسوب مرة واحدة';

  @override
  String get strongBody => 'لا يسمح Android بذلك إلا عبر إعداد لمرة واحدة.';

  @override
  String get fromComputer => 'من حاسوب';

  @override
  String get strongStep1 => '1. أزل كل الحسابات من هذا الهاتف (الإعدادات، الحسابات). يمكنك إضافتها مجددًا بعد ذلك.';

  @override
  String get strongStep2 => '2. شغّل تصحيح أخطاء USB (الإعدادات، خيارات المطوّر) ووصّل الهاتف.';

  @override
  String get strongStep3 => '3. على الحاسوب، شغّل:';

  @override
  String get strongStep4 => '4. افتح Paladin مجددًا للمتابعة.';

  @override
  String get welcome => 'مرحبًا بك في Paladin';

  @override
  String get welcomeBody => 'يحظر محتوى البالغين. دون إنترنت ودون حساب.';

  @override
  String get howUse => 'كيف ستستخدم Paladin هنا؟';

  @override
  String get forMe => 'لي';

  @override
  String get forMeNote => 'التغييرات المخففة تنتظر قفلًا زمنيًا.';

  @override
  String get forChild => 'لطفلي';

  @override
  String get forChildNote => 'مقفل برمز PIN الخاص بالوالدين.';

  @override
  String get manageChildren => 'لإدارة أطفالي';

  @override
  String get manageChildrenNote => 'لا يُحظر شيء على هذا الهاتف.';

  @override
  String get setPin => 'عيّن رمز PIN للوالدين';

  @override
  String get setPinNote => 'مطلوب لتخفيف القواعد أو إزالة Paladin.';

  @override
  String get samePinAgain => 'أدخل الرمز نفسه مرة أخرى';

  @override
  String get pinsDidntMatch => 'الرمزان غير متطابقين. ابدأ من جديد.';

  @override
  String get parentPin => 'رمز PIN للوالدين';

  @override
  String get enterParentPin => 'أدخل رمز PIN الخاص بالوالدين للمتابعة.';

  @override
  String get enterPin => 'أدخل رمزًا من 4 أرقام';

  @override
  String get pinWriteDown => 'دوّنه في مكان آمن. لا يستطيع Paladin إعادة تعيينه.';

  @override
  String get stricterAtOnce => 'التغييرات الأكثر صرامة تُطبَّق فورًا دائمًا.';

  @override
  String get whatToBlock => 'ما الذي تريد حظره';

  @override
  String get protectApps => 'حماية التطبيقات';

  @override
  String get pickApps => 'اختر تطبيقات';

  @override
  String get pickOtherApps => 'اختر تطبيقات أخرى';

  @override
  String get readyTitle => 'جاهز متى شئت';

  @override
  String get readyBody => 'يمكنك جعله أكثر صرامة في أي وقت.';

  @override
  String get looserChanges => 'التغييرات المخففة';

  @override
  String get needPin => 'تتطلب رمز PIN الخاص بالوالدين';

  @override
  String get turnPaladinOn => 'شغّل Paladin';

  @override
  String get pairDeviceTitle => 'إقران جهاز';

  @override
  String get pairIntroChild => 'يتطلب رمز PIN الخاص بالوالدين. يجب أن يكون الهاتفان على شبكة Wi-Fi نفسها.';

  @override
  String get pairIntro => 'يجب أن يكون الهاتفان على شبكة Wi-Fi نفسها.';

  @override
  String get roleChild => 'هاتف طفل';

  @override
  String get roleParent => 'هاتف أحد الوالدين';

  @override
  String get roleSelf => 'مُعدّ لمالكه';

  @override
  String get roleUnknown => 'يعرض رمزًا';

  @override
  String pairWithName(String name) {
    return 'الإقران مع $name';
  }

  @override
  String get codeHint => 'الرمز المكوّن من 6 أرقام الظاهر عليه';

  @override
  String get pairing => 'جارٍ الإقران…';

  @override
  String get phonesShowing => 'هواتف تعرض رمزًا';

  @override
  String get tapShowCode => 'اضغط على «عرض رمز» في الهاتف الآخر.';

  @override
  String get looking => 'جارٍ البحث…';

  @override
  String get orShowCode => 'أو اعرض رمزًا هنا';

  @override
  String get showCode => 'عرض رمز';

  @override
  String get newCode => 'رمز جديد';

  @override
  String get anotherPhone => 'هاتف آخر لك';

  @override
  String get pairOpenNow => 'متاح الآن. أقرنه بالطريقة نفسها.';

  @override
  String pairSharesWaits(String time) {
    return 'يشارك قواعدك، لذا ينتظر الإقران $time. اطلب ذلك على الهاتفين.';
  }

  @override
  String get pairSharesAsk => 'يشارك قواعدك. اطلب ذلك على الهاتفين.';

  @override
  String get askPairOwn => 'طلب إقران هاتفي الآخر';

  @override
  String get notPairedAnyMore => 'لم يعد هذا الهاتف مقترنًا بهذا الجهاز.';

  @override
  String get managesThisPhone => 'يدير هذا الهاتف';

  @override
  String get changeReaches => 'أي تغيير على أحدهما يصل إلى الآخر عبر Wi-Fi.';

  @override
  String get blockAnAppTitle => 'حظر تطبيق';

  @override
  String get blockSiteOrWordTitle => 'حظر موقع أو كلمة';

  @override
  String blockAnAppFor(String who) {
    return 'حظر تطبيق لـ$who';
  }

  @override
  String blockSiteOrWordFor(String who) {
    return 'حظر موقع أو كلمة لـ$who';
  }

  @override
  String get anApp => 'تطبيق';

  @override
  String get aSite => 'موقع';

  @override
  String get aWord => 'كلمة';

  @override
  String get appHint => 'اسم التطبيق، مثل Snapchat';

  @override
  String get wordHint => 'قمار';

  @override
  String get pickAnApp => 'اختر تطبيقًا';

  @override
  String get wordNote => 'تُحظر في عناوين الويب وعمليات البحث.';

  @override
  String get unblockingWaits => 'رفع الحظر ينتظر';

  @override
  String get searchApps => 'ابحث في التطبيقات';

  @override
  String get noApps => 'لا تطبيقات للاختيار.';

  @override
  String get noAppMatch => 'لا يوجد تطبيق مطابق.';

  @override
  String get unitInstant => 'فوري';

  @override
  String get unitMinutes => 'دقائق';

  @override
  String get unitHours => 'ساعات';

  @override
  String get unitDays => 'أيام';

  @override
  String get instant => 'فوري';

  @override
  String minutes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n دقيقة',
      many: '$n دقيقة',
      few: '$n دقائق',
      two: 'دقيقتان',
      one: 'دقيقة واحدة',
      zero: '0 دقيقة',
    );
    return '$_temp0';
  }

  @override
  String hours(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ساعة',
      many: '$n ساعة',
      few: '$n ساعات',
      two: 'ساعتان',
      one: 'ساعة واحدة',
      zero: '0 ساعة',
    );
    return '$_temp0';
  }

  @override
  String days(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n يوم',
      many: '$n يومًا',
      few: '$n أيام',
      two: 'يومان',
      one: 'يوم واحد',
      zero: '0 يوم',
    );
    return '$_temp0';
  }

  @override
  String weeks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n أسبوع',
      many: '$n أسبوعًا',
      few: '$n أسابيع',
      two: 'أسبوعان',
      one: 'أسبوع واحد',
      zero: '0 أسبوع',
    );
    return '$_temp0';
  }

  @override
  String minShort(int n) {
    return '$n دقيقة';
  }

  @override
  String twoParts(String a, String b) {
    return '$a و$b';
  }

  @override
  String inTime(String time) {
    return 'بعد $time';
  }

  @override
  String get now => 'الآن';

  @override
  String get notSynced => 'لم تتم المزامنة منذ بدء Paladin';

  @override
  String get syncedNow => 'تمت المزامنة للتو';

  @override
  String syncedAgo(String time) {
    return 'تمت المزامنة قبل $time';
  }

  @override
  String get notHeard => 'لم يتصل بعد';

  @override
  String get heardNow => 'اتصل للتو';

  @override
  String heardAgo(String time) {
    return 'اتصل قبل $time';
  }

  @override
  String reqUnblock(String name) {
    return 'رفع الحظر عن $name';
  }

  @override
  String reqRule(String name, String wait) {
    return 'قاعدة $name: $wait';
  }

  @override
  String reqReadNote(String title) {
    return 'قراءة الملاحظة: $title';
  }

  @override
  String reqTimeLock(String time) {
    return 'القفل الزمني: $time';
  }

  @override
  String get reqRemove => 'إزالة Paladin';

  @override
  String get reqPair => 'إقران هاتف';

  @override
  String get reqPause => 'إيقاف مؤقت';

  @override
  String get reqStopBlockingNew => 'إيقاف حظر التطبيقات الجديدة';

  @override
  String reqStopProtecting(String name) {
    return 'إيقاف حماية $name';
  }

  @override
  String get reqSiteFilterOff => 'إيقاف فلتر المواقع';

  @override
  String get reqSiteFilterOn => 'تشغيل فلتر المواقع';

  @override
  String get rOn => 'Paladin مفعّل.';

  @override
  String get rPinDigits => 'اختر رمزًا من 4 أرقام على الأقل.';

  @override
  String get rAlreadyProtected => 'هذا الهاتف محمي بالفعل.';

  @override
  String get rPauseFirstStop => 'أوقف Paladin مؤقتًا أولًا. بعد إيقافه، يمكن لهذا الهاتف التوقف عن حماية نفسه.';

  @override
  String get rNotProtectedAnyMore => 'لم يعد هذا الهاتف محميًا. وما زال يدير هواتف أطفالك.';

  @override
  String rAllowed(String name) {
    return 'تم السماح بـ$name.';
  }

  @override
  String rAllowedSync(String name) {
    return 'تم السماح بـ$name. سيظهر على ذلك الهاتف عند مزامنة الجهازين.';
  }

  @override
  String rNoLongerAllowed(String name) {
    return 'لم يعد $name مسموحًا.';
  }

  @override
  String get rParentPairsChildren => 'هاتف أحد الوالدين يقترن بهواتف الأطفال فقط.';

  @override
  String get rPairOpenHour => 'الإقران متاح خلال الساعة القادمة.';

  @override
  String get rPairOwnOpenHour => 'إقران هواتفك متاح خلال الساعة القادمة.';

  @override
  String rPairOwnOpenFor(String time) {
    return 'إقران هواتفك متاح لمدة $time.';
  }

  @override
  String get rNeedsPin => 'هذا يتطلب رمز PIN الخاص بالوالدين.';

  @override
  String rWaitingHappens(String time) {
    return 'قيد الانتظار: سيحدث هذا بعد $time. يمكنك إلغاؤه حتى ذلك الحين.';
  }

  @override
  String rAlreadyWaitingNoReset(String time) {
    return 'قيد الانتظار بالفعل، بعد $time. الطلب مجددًا لا يعيد العداد.';
  }

  @override
  String get rUnknownSetting => 'إعداد غير معروف.';

  @override
  String get rNothingToChange => 'لا شيء لتغييره.';

  @override
  String get rNewAppsBlocked => 'التطبيقات الجديدة محظورة حتى تسمح بها.';

  @override
  String get rNewAppsNotBlocked => 'لم تعد التطبيقات الجديدة محظورة.';

  @override
  String rProtected(String name) {
    return '$name محمي.';
  }

  @override
  String rNoLongerProtected(String name) {
    return 'لم يعد $name محميًا.';
  }

  @override
  String get rPauseFirstRemove => 'أوقف Paladin مؤقتًا أولًا. بعد إيقافه يمكنك إزالته.';

  @override
  String get rLetGo => 'تخلّى Paladin عن هذا الهاتف. يمكنك إلغاء تثبيته الآن.';

  @override
  String get rLetGoNotes => 'تخلّى Paladin عن هذا الهاتف. يمكنك إلغاء تثبيته الآن. إلغاء التثبيت يحذف ملاحظاتك المقفلة، فافتح ما تحتاجه منها أولًا.';

  @override
  String rNeverUnblocks(String name) {
    return 'لا. قاعدتك تقول إن الحظر عن $name لا يُرفع أبدًا.';
  }

  @override
  String get rAppRulesHere => 'في إعداد هذا الهاتف، تتبع قواعد التطبيقات أجهزتك الأخرى لكنها لا تستطيع حظر التطبيقات هنا.';

  @override
  String get rCancelled => 'تم الإلغاء.';

  @override
  String rNotYetIn(String time) {
    return 'ليس بعد: بعد $time.';
  }

  @override
  String get rLapsed => 'بقي ذلك الطلب جاهزًا أكثر من يوم فانتهت صلاحيته. اطلبه مجددًا إن كنت ما زلت تريده.';

  @override
  String get rDone => 'تم.';

  @override
  String get rNoSuchRequest => 'لا يوجد طلب كهذا.';

  @override
  String rRuleWaitsLonger(String name, String time) {
    return 'ليس بعد: قاعدتك لـ$name تجعله ينتظر أكثر، بعد $time.';
  }

  @override
  String get rFilterOffHidden => 'فلتر المواقع متوقف، لذا المتصفحات مخفية حتى يعود للعمل.';

  @override
  String get rSharedRulesBroken => 'لم تُفتح قواعد Paladin المشتركة، لذا يستخدم أشد إعداداته صرامة حتى تُفتح.';

  @override
  String get rGuardNotRunning => 'حارس Paladin لا يعمل. سيعيد التشغيل تلقائيًا خلال 15 دقيقة، أو عند إعادة فتح Paladin.';

  @override
  String get rNewerPeer => 'هاتف آخر يشغّل إصدارًا أحدث من Paladin. حدّث هذا الهاتف ليستمرا في المزامنة.';

  @override
  String get rStdFilterOff => 'فلتر المواقع متوقف في إعدادات إمكانية الوصول في Android، لذا لا يحظر Paladin المواقع.';

  @override
  String get rStdProtectionOff => 'الحماية من الإزالة متوقفة، لذا يمكن إلغاء تثبيت Paladin فورًا.';

  @override
  String get rNothingToResume => 'لا شيء للاستئناف: Paladin مفعّل.';

  @override
  String get rBackOn => 'عاد كل شيء للعمل.';

  @override
  String get rRuleName => 'القاعدة لتطبيق أو موقع، باسم من حروف لاتينية أو أرقام أو نقاط أو شرطات.';

  @override
  String get rNoRule => 'لا توجد قاعدة لذلك.';

  @override
  String rRuleRemoved(String name) {
    return 'أُزيلت قاعدتك لـ$name.';
  }

  @override
  String rRuleNowWaits(String name, String time) {
    return 'رفع الحظر عن $name ينتظر الآن $time.';
  }

  @override
  String rRuleNever(String name) {
    return 'الحظر عن $name لن يُرفع أبدًا الآن.';
  }

  @override
  String rAlreadyWaitingApplies(String time) {
    return 'قيد الانتظار بالفعل، يُطبَّق بعد $time.';
  }

  @override
  String rAlreadyWaitingLeft(String time) {
    return 'قيد الانتظار بالفعل، متبقٍ $time.';
  }

  @override
  String rRemovingRuleWaits(String name, String time) {
    return 'إزالة قاعدتك لـ$name تنتظر $time. يمكنك إلغاؤها من قائمة الانتظار.';
  }

  @override
  String rThatWaits(String time) {
    return 'هذا ينتظر $time. يمكنك إلغاؤه من قائمة الانتظار.';
  }

  @override
  String rSettingNow(String setting, String value) {
    return '$setting الآن $value.';
  }

  @override
  String rSettingAlready(String setting, String value) {
    return '$setting بالفعل $value.';
  }

  @override
  String rSettingGoes(String setting, String from, String to, String time) {
    return '$setting سيتغير من $from إلى $to بعد $time تلقائيًا. يمكنك إلغاؤه من قائمة الانتظار.';
  }

  @override
  String rRuleAlready(String wait) {
    return 'هذه القاعدة بالفعل $wait.';
  }

  @override
  String rShorteningRuleWaits(String name, String wait, String time) {
    return 'تقصير قاعدتك لـ$name إلى $wait ينتظر $time. يمكنك إلغاؤه من قائمة الانتظار.';
  }

  @override
  String rCancelledWhat(String what) {
    return 'تم الإلغاء: $what.';
  }

  @override
  String get rAlreadyPaused => 'متوقف مؤقتًا بالفعل.';

  @override
  String get rPausedNow => 'متوقف مؤقتًا: كل شيء متوقف حتى الاستئناف.';

  @override
  String rAlreadyWaitingReady(String time) {
    return 'قيد الانتظار بالفعل، جاهز بعد $time.';
  }

  @override
  String rPauseWaiting(String time) {
    return 'الإيقاف المؤقت قيد الانتظار، جاهز بعد $time. ثم ابدأه من قائمة الانتظار.';
  }

  @override
  String rNotYetReady(String time) {
    return 'ليس بعد. جاهز بعد $time.';
  }

  @override
  String get rAppliesByItself => 'هذا يُطبَّق تلقائيًا.';

  @override
  String get rUpdateBoth => 'حدّث Paladin على الهاتفين، ثم أقرنهما مجددًا.';

  @override
  String get rBothChild => 'الهاتفان مُعدّان لطفل. أقرن كلًا منهما بهاتف أحد الوالدين بدلًا من ذلك.';

  @override
  String get rPairOwnWaits => 'إقران هاتفين لك ينتظر القفل الزمني. على كل هاتف، اضغط «طلب إقران هاتفي الآخر»، ثم أقرنهما عندما يجهزان.';

  @override
  String rPairedShareWith(String name) {
    return 'تم الإقران مع $name. يتشارك الهاتفان قواعدهما الآن.';
  }

  @override
  String get rPairedShare => 'تم الإقران. يتشارك الهاتفان قواعدهما الآن.';

  @override
  String rPairedManagedBy(String name) {
    return 'تم الإقران. يمكن لـ$name الآن إدارة قواعد هذا الهاتف.';
  }

  @override
  String rPairedYouManage(String name) {
    return 'تم الإقران. أنت تدير $name الآن من هذا الهاتف.';
  }

  @override
  String get rCodeNoMatch => 'الرمز غير مطابق. تحقق منه وحاول مجددًا.';

  @override
  String get rPairFailed => 'لم ينجح ذلك. حاول الإقران مجددًا.';

  @override
  String get rUpdateOther => 'حدّث Paladin على الهاتف الآخر، ثم أقرنهما مجددًا.';

  @override
  String get rCoreNotOpen => 'نواة Paladin غير مفتوحة.';

  @override
  String get rNoLongerManages => 'لم يعد هذا الهاتف يدير ذلك الهاتف.';

  @override
  String get rSharedNoAnswer => 'لم تستجب قواعد Paladin المشتركة. لم يتغير شيء.';

  @override
  String get rStoppedSyncing => 'توقف هذا الجهاز عن المزامنة. تبقى قواعده كما هي.';

  @override
  String get rNoteNeedsText => 'الملاحظة تحتاج إلى نص.';

  @override
  String get rNoteTooLong => 'تتسع الملاحظة لـ4000 حرف كحد أقصى.';

  @override
  String get rKeystore => 'لم يستجب مخزن مفاتيح الهاتف، لذا لم يُقفل شيء. حاول بعد قليل.';

  @override
  String get rLockCheck => 'لم يكتمل التحقق من القفل، لذا لم يُقفل شيء. حاول مجددًا.';

  @override
  String rNoteLocked(String time) {
    return 'تم القفل. قراءتها تنتظر $time من وقت طلبك.';
  }

  @override
  String get rNoteOpenNow => 'إنها مفتوحة الآن.';

  @override
  String get rNoteAsked => 'تم الطلب. ستُفتح عند انتهاء الانتظار. يمكنك إلغاؤه من قائمة الانتظار.';

  @override
  String get rNoteIsLocked => 'الملاحظة مقفلة.';

  @override
  String get rNoteKeyGone => 'لم يعد ممكنًا قراءة هذه الملاحظة على هذا الهاتف: المفتاح الذي أقفلها لم يعد موجودًا. استخدم نسختك الورقية ثم احذف هذه الملاحظة.';

  @override
  String get rRenamed => 'تمت إعادة التسمية.';

  @override
  String get rNotPairedAnyMore => 'لم يعد ذلك الهاتف مقترنًا بهذا الهاتف.';

  @override
  String get rDidntWork => 'لم ينجح ذلك. لم يتغير شيء.';

  @override
  String get rUnmanaged => 'لم يعد هذا الهاتف يديره. تبقى قواعده كما هي.';

  @override
  String get rAlreadyDone => 'تم بالفعل.';

  @override
  String get rWentWrong => 'حدث خطأ ما.';

  @override
  String rCantTrust(String name) {
    return '$name محظور، لذا لا يمكن الوثوق به. اسمح به أولًا.';
  }

  @override
  String rNotOnPhone(String name) {
    return '$name غير موجود على هذا الهاتف.';
  }

  @override
  String rTrusted(String name) {
    return '$name موثوق: إعادة التثبيت الموقّعة بالمفتاح نفسه تمر فورًا.';
  }

  @override
  String rNoLongerTrusted(String name) {
    return 'لم يعد $name موثوقًا.';
  }

  @override
  String rBlockedAgain(String name) {
    return 'تم حظر $name مجددًا.';
  }

  @override
  String get rAlreadySetUp => 'Paladin مُعدّ بالفعل.';

  @override
  String get rOnlySelf => 'لا يستطيع ذلك إلا هاتف مُعدّ لك أنت.';
}
