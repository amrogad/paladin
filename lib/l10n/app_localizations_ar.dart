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
  String get next => 'التالي';

  @override
  String get skip => 'تخطٍّ';

  @override
  String get getStarted => 'ابدأ';

  @override
  String get help => 'المساعدة';

  @override
  String get wrongPin => 'رمز PIN هذا غير صحيح.';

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
  String get otherDevicesNote => 'أقرن هاتفًا آخر لك، أو هاتف طفل';

  @override
  String stepOf(int step, int total) {
    return 'الخطوة $step من $total';
  }

  @override
  String get beta => 'تجريبي';

  @override
  String get footer => 'يعمل دون إنترنت. لا حاجة إلى حساب.';

  @override
  String get protectionOn => 'الحماية مفعّلة';

  @override
  String looserWaitTime(String time) {
    return 'التغييرات الأقل صرامة تنتظر $time.';
  }

  @override
  String get looseningNeedsPin => 'التغييرات الأقل صرامة تحتاج إلى رمز PIN للوالدين.';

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
  String get removeBody => 'يتوقف Paladin عن حماية هذا الهاتف الآن، ويمكنك إلغاء تثبيته.';

  @override
  String get removeBodyNotes => 'يتوقف Paladin عن حماية هذا الهاتف الآن، ويمكنك إلغاء تثبيته. إلغاء التثبيت يحذف ملاحظاتك المقفلة، فافتح ما تحتاجه منها أولًا.';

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
  String get stopProtectingBody => 'يتوقف Paladin عن الحظر على هذا الهاتف وعن مشاركة القواعد مع هواتفك الأخرى. ويستمر في إدارة هواتف أطفالك.';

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
  String get childrensPhones => 'هواتف الأطفال';

  @override
  String get addChildPhone => '+  أضف هاتف طفل';

  @override
  String get addOwnPhone => '+  أضف هاتفًا آخر لك';

  @override
  String get unpair => 'إلغاء الإقران';

  @override
  String unpairTitle(String name) {
    return 'إلغاء إقران $name؟';
  }

  @override
  String get unpairBody => 'يتوقف هذا الهاتف عن مشاركة القواعد معه. افعل الشيء نفسه على ذلك الهاتف. يحتفظ كلاهما بقواعده الحالية.';

  @override
  String get changePin => 'تغيير رمز PIN للوالدين';

  @override
  String get newPinTitle => 'اختر رمز PIN جديدًا';

  @override
  String get pinsDidntMatchNothing => 'الرمزان غير متطابقين. لم يتغير شيء.';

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
  String get adultFilter => 'فلتر محتوى البالغين';

  @override
  String get dnsFilterRow => 'فلتر DNS';

  @override
  String get filterBlocksNote => 'ما دام مفعّلًا، تبقى تطبيقات VPN وبعض المتصفحات محظورة حتى تسمح بها في «التطبيقات».';

  @override
  String get timeLock => 'القفل الزمني';

  @override
  String get looserWait => 'التغييرات الأقل صرامة تنتظر';

  @override
  String timeLockNote(String time) {
    return 'زيادته تُطبَّق الآن. تقليله ينتظر $time.';
  }

  @override
  String get protectedApps => 'التطبيقات المحمية';

  @override
  String get protectedNote => 'لا يمكن إلغاء تثبيتها أو إعادة ضبطها.';

  @override
  String get protectedNoteChild => 'لا يمكن إلغاء تثبيتها أو إعادة ضبطها على ذلك الهاتف.';

  @override
  String get protectApp => '+  حماية تطبيق';

  @override
  String get pickAppToProtect => 'اختر تطبيقًا لحمايته';

  @override
  String get allowedApps => 'التطبيقات المسموح بها';

  @override
  String get allowedNote => 'لا تُحظر هذه كتطبيقات جديدة. ما دام فلتر محتوى البالغين مفعّلًا، يجب أن تكون تطبيقات VPN وبعض المتصفحات هنا أيضًا.';

  @override
  String get allowApp => '+  السماح بتطبيق';

  @override
  String get pickAppToAllow => 'السماح بتطبيق';

  @override
  String get stopAllowing => 'أزله من القائمة';

  @override
  String get notInstalled => 'غير مثبّت بعد';

  @override
  String get blockedApps => 'التطبيقات المحظورة';

  @override
  String get appsShowOnceSync => 'تظهر تطبيقاته هنا بعد مزامنته عبر شبكة Wi-Fi المنزلية.';

  @override
  String get nothingYet => 'لا شيء بعد.';

  @override
  String get browser => 'متصفح';

  @override
  String get vpnApp => 'تطبيق VPN';

  @override
  String get unblockNeedsPin => 'رفع الحظر يتطلب رمز PIN الخاص بالوالدين';

  @override
  String unblockWaits(String time) {
    return 'رفع الحظر بعد $time';
  }

  @override
  String get blockAnApp => '+  حظر تطبيق';

  @override
  String get blockedSites => 'المواقع المحظورة';

  @override
  String get blockSite => '+  حظر موقع';

  @override
  String get sitesNeedStrong => 'حظر المواقع يحتاج إلى الوضع القوي.';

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
  String get noteNameHint => 'الاسم، مثل كلمة مرور إنستغرام';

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
  String get guardTitle => 'حارس Paladin';

  @override
  String get guardDisclosure => 'يستخدم Paladin خدمة إمكانية الوصول في Android فقط لإيقاف شاشات الإعدادات التي قد تعطّله أو تغيّر إعداد DNS الخاص به.';

  @override
  String get guardIsOn => 'الحارس مفعّل.';

  @override
  String get turnOnGuard => 'شغّل حارس Paladin';

  @override
  String get disclosurePrivacy => 'لا يقرأ إلا شاشات الإعدادات هذه، على هذا الهاتف. لا يُحفظ شيء ولا يُرسل.';

  @override
  String get greyedOut => 'الخيار باهت؟ في معلومات تطبيق Paladin، اضغط على النقاط الثلاث ثم السماح بالإعدادات المقيدة.';

  @override
  String get dnsStrongBody => 'يوجّه Paladin إعداد DNS الخاص في هذا الهاتف إلى خدمة DNS تحظر مواقع البالغين، ويقفله عليها. يشمل ذلك كل المتصفحات والتطبيقات.';

  @override
  String get dnsStandardBody =>
      'فلتر محتوى البالغين هو إعداد DNS الخاص في Android، موجّهًا إلى خدمة DNS تحظر مواقع البالغين. اختر واحدة، ثم اضبطها في إعدادات Android.';

  @override
  String get dnsRecommended => 'المُوصى به';

  @override
  String get dnsRecommendedNote => 'يحظر مواقع البالغين والقمار والإعلانات وأدوات التتبع. تنوي Mullvad إيقافه.';

  @override
  String get dnsSafe => 'فلاتر آمنة';

  @override
  String get dnsSafeNote => 'كلها مجانية. التبديل بينها يُطبَّق فورًا.';

  @override
  String get dnsNoteCleanBrowsing => 'يحظر مواقع البالغين، وبعض مواقع القرصنة والبث أيضًا.';

  @override
  String get dnsNoteDns4eu => 'يحظر مواقع البالغين والبرامج الضارة. يديره الاتحاد الأوروبي.';

  @override
  String get dnsNoteCloudflare => 'يحظر مواقع البالغين والبرامج الضارة، وبعض مواقع القرصنة أيضًا.';

  @override
  String get dnsNoteAdguard => 'يحظر مواقع البالغين والإعلانات وأدوات التتبع، وبعض مواقع القرصنة أيضًا.';

  @override
  String get dnsOwn => 'اكتب عنوانًا آخر';

  @override
  String get dnsOwnNote => 'يجب أن يحظر هو نفسه مواقع البالغين. لا يستطيع Paladin التحقق من ذلك.';

  @override
  String get dnsHowTo => 'في إعدادات Android، افتح «DNS الخاص» (ابحث عن DNS إن لم تجده)، واختر «اسم مضيف مزوّد DNS الخاص»، ثم الصق العنوان واحفظ.';

  @override
  String get openSettings => 'افتح الإعدادات';

  @override
  String dnsIsSet(String host) {
    return 'تم ضبط DNS الخاص على $host.';
  }

  @override
  String get setPrivateDns => 'اضبط DNS الخاص';

  @override
  String get privateDns => 'DNS الخاص';

  @override
  String get howFirm => 'ما مدى صرامة Paladin؟';

  @override
  String get standard => 'عادي';

  @override
  String get standardNote => 'يُعدّ هنا في دقيقة. التحايل عليه أسهل.';

  @override
  String get strong => 'قوي';

  @override
  String get strongNote => 'التحايل عليه أصعب بكثير. يحتاج إلى حاسوب مرة واحدة.';

  @override
  String get tierRow => 'عادي أو قوي';

  @override
  String thisPhoneUses(String tier) {
    return 'وضع هذا الهاتف: $tier.';
  }

  @override
  String get tierStandardNote => 'يُعدّ على هذا الهاتف. يستطيع من يعرف الطريقة التحايل عليه.';

  @override
  String get switchToStrong => 'للتحويل إلى الوضع القوي';

  @override
  String get inUse => 'قيد الاستخدام';

  @override
  String get toStandard => 'للعودة إلى الوضع العادي، أوقف Paladin مؤقتًا وأزله، ثم ثبّته من جديد واختر «عادي».';

  @override
  String get uninstallProtection => 'الحماية من الإزالة';

  @override
  String get uninstallBody => 'لا يمكن إلغاء تثبيت Paladin إلا بعد إيقافه مؤقتًا.';

  @override
  String get uninstallBodyChild => 'لا يمكن إلغاء تثبيت Paladin إلا برمز PIN الخاص بالوالدين.';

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
  String get strongStepAdb => '3. احصل على adb، الأداة التي تتواصل مع الهاتف:';

  @override
  String get adbWindows => 'Windows: نزّل Platform Tools من صفحة Google، وفك ضغطه، وافتح نافذة الأوامر في ذلك المجلد.';

  @override
  String get adbMac => 'Mac، باستخدام Homebrew:';

  @override
  String get adbLinux => 'Linux (Ubuntu وDebian؛ وعلى Fedora: sudo dnf install android-tools):';

  @override
  String get strongStep3 => '4. على الحاسوب، شغّل:';

  @override
  String get adbFromFolder => 'تشغّله من المجلد المفكوك؟ ابدأ بـ ./adb على Mac أو Linux، أو .\\adb في PowerShell.';

  @override
  String get strongStep4 => '5. افتح Paladin مجددًا للمتابعة.';

  @override
  String get welcome => 'مرحبًا بك في Paladin';

  @override
  String get intro1Body => 'يحظر Paladin مواقع البالغين على هذا الهاتف.';

  @override
  String get intro1Limit => 'لا حاجة إلى حساب. لا يرى Paladin ما تتصفحه أبدًا.';

  @override
  String get intro2Title => 'الأشد صرامة فورًا، والأقل صرامة لاحقًا';

  @override
  String get intro2Body => 'حظر المزيد يعمل فورًا. أما رفع الحظر فينتظر وقتًا تختاره، كيوم مثلًا، حتى تمر لحظة الضعف.';

  @override
  String get intro2Limit => 'على هاتف مُعدّ لشخص آخر، يحتاج رفع الحظر إلى رمز PIN الخاص بك بدلًا من الانتظار.';

  @override
  String get intro3Title => 'غيّر رأيك متى شئت';

  @override
  String get intro3Body => 'كل ما ينتظر يظهر في «قيد الانتظار»، ويمكنك إلغاؤه من هناك. الإيقاف المؤقت يطفئ Paladin حتى تعيد تشغيله، وهو ينتظر أيضًا.';

  @override
  String get intro3Limit => 'لا يمكنك إزالة Paladin إلا وهو متوقف مؤقتًا.';

  @override
  String get intro4Title => 'والهواتف التي ترعاها أيضًا';

  @override
  String get intro4Body => 'ثبّت Paladin على هاتفه باختيار «لشخص آخر»، ثم اقرنه بهاتفك. بعدها تغيّر قواعده من هاتفك.';

  @override
  String get intro4Limit => 'يحتاج الهاتفان إلى شبكة Wi-Fi نفسها ليبقيا متزامنين.';

  @override
  String get tourAtStart => 'اعرض هذه الجولة عند فتح Paladin';

  @override
  String get showTour => 'اعرض الجولة';

  @override
  String get howUse => 'كيف ستستخدم Paladin هنا؟';

  @override
  String get forMe => 'لي';

  @override
  String get forMeNote => 'التغييرات الأقل صرامة تنتظر وقتًا تختاره.';

  @override
  String get forOthers => 'لشخص آخر';

  @override
  String get forOthersNote => 'شخص ترعاه.';

  @override
  String get whosePhone => 'هل هذا هاتفه أم هاتفك؟';

  @override
  String get theirPhone => 'هاتفه';

  @override
  String get theirPhoneNote => 'محمي ومقفل برمز PIN تختاره.';

  @override
  String get myPhone => 'هاتفي';

  @override
  String get myPhoneNote => 'لا يُحظر شيء هنا. تدير هواتفهم منه.';

  @override
  String get setPin => 'عيّن رمز PIN للوالدين';

  @override
  String get setPinNote => 'مطلوب لرفع الحظر عن أي شيء أو لإزالة Paladin.';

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
  String get stricterAtOnce => 'جعله أكثر صرامة يعمل فورًا دائمًا.';

  @override
  String get whatToBlock => 'ما الذي تريد حظره';

  @override
  String get protectApps => 'حماية التطبيقات';

  @override
  String get pickApps => 'اختر تطبيقات';

  @override
  String get pickOtherApps => 'اختر تطبيقات أخرى';

  @override
  String get whatPaladinHides => 'ما يخفيه Paladin';

  @override
  String get hidesBody =>
      'يمكن لهذه التطبيقات تجاوز فلتر محتوى البالغين، لذا يخفيها Paladin. ألغِ تحديد ما تحتاجه منها فيُضاف إلى قائمة التطبيقات المسموح بها.';

  @override
  String get hidesBrowser => 'متصفح لا يستطيع Paladin ضبطه';

  @override
  String get hidesVpn => 'تطبيق VPN';

  @override
  String get hidesLater => 'لاحقًا، السماح بأي منها ينتظر القفل الزمني.';

  @override
  String get hidesLaterChild => 'لاحقًا، السماح بأي منها يتطلب الرمز.';

  @override
  String get yourBrowser => 'متصفحك';

  @override
  String get browserBody => 'اختر المتصفح الذي يفتح الروابط. يضبط Paladin هذه المتصفحات، فلا يمكن تجاوز فلتر محتوى البالغين فيها.';

  @override
  String get browserBodyStandard => 'اختر المتصفح الذي يفتح الروابط من إعدادات Android. أبقِ DNS الآمن الخاص به متوقفًا، ليعمل فلتر محتوى البالغين فيه.';

  @override
  String get noBrowserHere =>
      'لا يوجد على هذا الهاتف أي من المتصفحات التي يضبطها Paladin: Quetta أو Chrome أو Brave أو Vivaldi أو Kiwi أو Cromite. بعد الإعداد، يمكنك السماح بأحدها من «التطبيقات».';

  @override
  String get chooseInAndroid => 'اختر في Android';

  @override
  String get readyTitle => 'جاهز متى شئت';

  @override
  String get readyBody => 'يمكنك تغيير كل هذا لاحقًا من «القواعد» و«المزيد».';

  @override
  String get readyBodyChild => 'بعد ذلك، اقرنه بهاتفك: «المزيد»، ثم «الإقران بهاتف أحد الوالدين».';

  @override
  String get looserChanges => 'التغييرات الأقل صرامة';

  @override
  String get needPin => 'تتطلب رمز PIN الخاص بالوالدين';

  @override
  String get turnPaladinOn => 'شغّل Paladin';

  @override
  String get pairIntro => 'يجب أن يكون الهاتفان على شبكة Wi-Fi نفسها.';

  @override
  String get addChildTitle => 'أضف هاتف طفل';

  @override
  String get addChildStep1 => '1. على هاتفه، ثبّت Paladin واختر «لشخص آخر» ثم «هاتفه».';

  @override
  String get addChildStep2 => '2. على ذلك الهاتف، افتح «المزيد» واضغط «الإقران بهاتف أحد الوالدين».';

  @override
  String get addChildStep3 => '3. اضغط عليه بالأسفل واكتب الرمز الذي يظهر عليه.';

  @override
  String get addOwnTitle => 'أضف هاتفًا آخر لك';

  @override
  String get addOwnBody => 'سيتشارك الهاتفان القواعد نفسها.';

  @override
  String addOwnWaits(String time) {
    return 'الإقران ينتظر $time أولًا. اطلب على الهاتفين، وسيُفتح الإقران تلقائيًا عندما يجهز.';
  }

  @override
  String get addOwnAsk => 'اطلب على الهاتفين، ثم اضغط «نفّذ» في «قيد الانتظار».';

  @override
  String get addOwnOpen => 'اعرض رمزًا على أحد الهاتفين، ثم اكتبه على الآخر.';

  @override
  String get parentPairBody => 'على هاتف الوالد، اضغط «أضف هاتف طفل»، ثم اكتب هذا الرمز.';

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
  String get looking => 'جارٍ البحث…';

  @override
  String get showCode => 'عرض رمز';

  @override
  String get newCode => 'رمز جديد';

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
  String get blockSiteTitle => 'حظر موقع';

  @override
  String blockAnAppFor(String who) {
    return 'حظر تطبيق لـ$who';
  }

  @override
  String blockSiteFor(String who) {
    return 'حظر موقع لـ$who';
  }

  @override
  String get appHint => 'اسم التطبيق، مثل Snapchat';

  @override
  String get pickAnApp => 'اختر تطبيقًا';

  @override
  String get unblockingWaits => 'رفع الحظر ينتظر';

  @override
  String get ruleNoteLock => 'رفع الحظر ينتظر قفلك الزمني. والإيقاف المؤقت يرفعه أيضًا.';

  @override
  String get ruleNoteKept => 'يبقى مفعّلًا حتى أثناء إيقاف Paladin مؤقتًا. لا يرفعه إلا رفع حظره بعد انتظاره.';

  @override
  String get onInPause => 'يبقى أثناء الإيقاف المؤقت';

  @override
  String get offInPause => 'يتوقف أثناء الإيقاف المؤقت';

  @override
  String get searchApps => 'ابحث في التطبيقات';

  @override
  String get noApps => 'لا تطبيقات للاختيار.';

  @override
  String get noAppMatch => 'لا يوجد تطبيق مطابق.';

  @override
  String get searchOrType => 'ابحث، أو اكتب اسم الحزمة أو رابط Play';

  @override
  String typedApp(String pkg) {
    return 'استخدام $pkg';
  }

  @override
  String get searchOrWord => 'ابحث في التطبيقات أو اكتب كلمة';

  @override
  String anyAppWith(String word) {
    return 'أي تطبيق في اسمه \"$word\"';
  }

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
  String get reqPair => 'إقران هاتف آخر لك';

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
  String reqAllowList(String name) {
    return 'إضافة $name إلى التطبيقات المسموح بها';
  }

  @override
  String reqDns(String host) {
    return 'فلتر DNS: $host';
  }

  @override
  String get helpBlocksTitle => 'ما الذي يحظره Paladin';

  @override
  String get helpBlocksBody =>
      'مواقع البالغين على الهاتف كله، عبر خدمة DNS تفلترها. وفي الوضع القوي أيضًا: المواقع التي تضيفها في «القواعد»، والبحث الآمن من Google في متصفحاتك، والتطبيقات التي تحظرها.';

  @override
  String get helpLockBody =>
      'كل ما يجعل Paladin أقل صرامة ينتظر القفل الزمني: رفع الحظر، أو إيقاف شيء، أو الإيقاف المؤقت. أما جعله أكثر صرامة فيعمل فورًا. غيّر القفل الزمني من «القواعد».';

  @override
  String get helpPendingBody => 'كل ما ينتظر مذكور هناك مع الوقت المتبقي. ألغِ أي شيء قبل حدوثه. عندما يحين وقته، يحدث تلقائيًا ويصلك إشعار.';

  @override
  String get helpPauseTitle => 'الإيقاف المؤقت والإزالة';

  @override
  String get helpPauseBody => 'أوقف Paladin مؤقتًا من «المزيد». بعد الإيقاف تظهر «إزالة Paladin» في «الرئيسية». إعادة تشغيل كل شيء تعمل فورًا.';

  @override
  String get helpAppsBody =>
      '«حظر التطبيقات الجديدة» يُبقي التطبيقات الجديدة مخفية حتى ترفع الحظر عنها. التطبيقات المحمية لا يمكن إلغاء تثبيتها أو إعادة ضبطها. التطبيقات المسموح بها لا تُحظر كتطبيقات جديدة أبدًا، وما دام فلتر محتوى البالغين مفعّلًا، تحتاج تطبيقات VPN وبعض المتصفحات إلى السماح بها. كل هذا يحتاج إلى الوضع القوي.';

  @override
  String get helpNotesBody => 'أقفل شيئًا لا تريد الوصول إليه في لحظة اندفاع، مثل كلمة مرور. قراءته تنتظر الوقت الذي اخترته. يبقى على هذا الهاتف فقط.';

  @override
  String get helpFamilyBody =>
      'أعدّ هاتفه باختيار «لشخص آخر» ثم «هاتفه»، واختر رمز PIN. اقرنه بهاتفك من «أجهزة أخرى». التغييرات من هاتفك تُطبَّق فورًا، وعلى هاتفه تحتاج التغييرات الأقل صرامة إلى الرمز.';

  @override
  String get helpTierBody =>
      'الوضع العادي يُعدّ على الهاتف في دقيقة، ويستطيع من يعرف الطريقة التحايل عليه. الوضع القوي يحتاج إلى حاسوب مرة واحدة والتحايل عليه أصعب بكثير. «المزيد» ثم «عادي أو قوي» يوضح طريقة التحويل.';

  @override
  String get helpPrivacyTitle => 'خصوصيتك';

  @override
  String get helpPrivacyBody =>
      'لا يرى Paladin ما تتصفحه أبدًا. فلتر محتوى البالغين خدمة DNS: مثل أي DNS، ترى أسماء المواقع التي يفتحها الهاتف، وفق سياسة الخصوصية الخاصة بها. الهواتف المقترنة تتشارك القواعد عبر شبكة Wi-Fi لديك، وهاتف الطفل يعرض قائمة تطبيقاته لوالديه. لا يوجد لدى Paladin حساب ولا خادم.';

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
  String get rLetGo => 'توقف Paladin عن حماية هذا الهاتف. يمكنك إلغاء تثبيته الآن.';

  @override
  String get rLetGoNotes => 'توقف Paladin عن حماية هذا الهاتف. يمكنك إلغاء تثبيته الآن. إلغاء التثبيت يحذف ملاحظاتك المقفلة، فافتح ما تحتاجه منها أولًا.';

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
  String get rSharedRulesBroken => 'لم تُفتح قواعد Paladin المشتركة، لذا يستخدم أشد إعداداته صرامة حتى تُفتح.';

  @override
  String get rGuardNotRunning => 'حارس Paladin لا يعمل. سيعيد التشغيل تلقائيًا خلال 15 دقيقة، أو عند إعادة فتح Paladin.';

  @override
  String get rNewerPeer => 'هاتف آخر يشغّل إصدارًا أحدث من Paladin. حدّث هذا الهاتف ليستمرا في المزامنة.';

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
    return 'الإيقاف المؤقت قيد الانتظار، جاهز بعد $time. سيبدأ تلقائيًا ويُعلمك.';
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
  String rBlockedAgain(String name) {
    return 'تم حظر $name مجددًا.';
  }

  @override
  String rBlocked(String name) {
    return 'محظور: $name.';
  }

  @override
  String rListed(String name) {
    return '$name في قائمة التطبيقات المسموح بها.';
  }

  @override
  String rUnlisted(String name) {
    return 'أُزيل $name من قائمة التطبيقات المسموح بها.';
  }

  @override
  String rDnsNow(String host) {
    return 'فلتر DNS الآن هو $host.';
  }

  @override
  String get rDnsNoFilter => 'لا يحظر هذا الـDNS مواقع البالغين، لذا لا يمكن أن يكون فلتر محتوى البالغين. اختر واحدًا من القائمة، أو DNS آخر يحظرها.';

  @override
  String get rDnsUnreachable => 'لم يتمكن Paladin من الوصول إلى هذا الـDNS لفحصه. تحقّق من الاسم والاتصال، ثم حاول مرة أخرى.';

  @override
  String rBrowserSet(String name) {
    return '$name يفتح الروابط الآن.';
  }

  @override
  String get rNotDns => 'هذا ليس عنوان DNS. يبدو مثل dns.example.com.';

  @override
  String rDnsNotYet(String host) {
    return 'لم يُضبط DNS الخاص على $host بعد، لذا لا تُفلتر مواقع البالغين. يواصل Paladin المحاولة؛ وإن استمر ذلك، تحقق من العنوان في «القواعد».';
  }

  @override
  String rStdDnsUnset(String host) {
    return 'DNS الخاص غير مضبوط على $host، لذا لا تُفلتر مواقع البالغين. اضبطه في إعدادات Android.';
  }

  @override
  String get rGuardOff => 'حارس Paladin متوقف في إعدادات إمكانية الوصول في Android، لذا يمكن تعطيل Paladin من الإعدادات.';

  @override
  String get rAlreadySetUp => 'Paladin مُعدّ بالفعل.';

  @override
  String get rOnlySelf => 'لا يستطيع ذلك إلا هاتف مُعدّ لك أنت.';

  @override
  String get rPinChanged => 'تم تغيير رمز PIN للوالدين.';
}
