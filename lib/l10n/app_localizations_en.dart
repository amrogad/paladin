// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get notNow => 'Not now';

  @override
  String get cancel => 'Cancel';

  @override
  String get back => 'Back';

  @override
  String get continueButton => 'Continue';

  @override
  String get remove => 'Remove';

  @override
  String get delete => 'Delete';

  @override
  String get keepIt => 'Keep it';

  @override
  String get yesDoIt => 'Yes, do it';

  @override
  String get stop => 'Stop';

  @override
  String get pause => 'Pause';

  @override
  String get save => 'Save';

  @override
  String get pair => 'Pair';

  @override
  String get show => 'Show';

  @override
  String get ask => 'Ask';

  @override
  String get copy => 'Copy';

  @override
  String get copied => 'Copied';

  @override
  String get tryAgain => 'Try again';

  @override
  String get done => 'Done';

  @override
  String get unblock => 'Unblock';

  @override
  String get block => 'Block';

  @override
  String get pick => 'Pick';

  @override
  String get set => 'Set';

  @override
  String get rename => 'Rename';

  @override
  String get next => 'Next';

  @override
  String get skip => 'Skip';

  @override
  String get getStarted => 'Get started';

  @override
  String get help => 'Help';

  @override
  String get wrongPin => 'That PIN isn\'t right.';

  @override
  String get didntWork => 'That didn\'t work. Nothing was changed; try again.';

  @override
  String get on => 'on';

  @override
  String get off => 'off';

  @override
  String get never => 'never';

  @override
  String get thisPhone => 'this phone';

  @override
  String get cantReadSettings => 'Paladin couldn\'t read its settings.';

  @override
  String get starting => 'Starting…';

  @override
  String get protectionStaysOn => 'Protection stays on. Try again, or restart the phone.';

  @override
  String get navHome => 'Home';

  @override
  String get navRules => 'Rules';

  @override
  String get navApps => 'Apps';

  @override
  String get navPending => 'Pending';

  @override
  String get navMore => 'More';

  @override
  String get thisDevice => 'This device';

  @override
  String get otherDevicesNote => 'Pair a child\'s phone';

  @override
  String stepOf(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String get beta => 'Beta';

  @override
  String get footer => 'Works offline. No account needed.';

  @override
  String get protectionOn => 'Protection is on';

  @override
  String get looseningNeedsPin => 'Locked with the parent PIN';

  @override
  String get paused => 'Paused';

  @override
  String get pausedNote => 'Everything is off until you turn it back on.';

  @override
  String get offForPass => 'Off for a pass';

  @override
  String passNote(String when) {
    return 'Everything comes back on $when.';
  }

  @override
  String get somethingNeedsYou => 'On, but something needs you';

  @override
  String get turnBackOn => 'Turn everything back on';

  @override
  String get stopProtectingPhone => 'Stop protecting this phone';

  @override
  String get removePaladin => 'Remove Paladin';

  @override
  String get turnOnProtection => 'Turn on uninstall protection';

  @override
  String get pendingChanges => 'Pending changes';

  @override
  String get nothingWaiting => 'Nothing is waiting.';

  @override
  String countingDown(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n changes counting down.', one: '1 change counting down.');
    return '$_temp0';
  }

  @override
  String pendingSummary(int n, int r) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n changes waiting, $r ready now.', one: '1 change waiting, $r ready now.');
    return '$_temp0';
  }

  @override
  String get seePending => 'See pending changes';

  @override
  String get areYouSure => 'Are you sure?';

  @override
  String get warnRemove => 'This removes Paladin from this phone for good.';

  @override
  String get warnRemoveNotes => 'Uninstalling Paladin deletes your locked notes.';

  @override
  String get warnPause => 'This switches everything off until you resume.';

  @override
  String get removeTitle => 'Remove Paladin?';

  @override
  String get removeBody => 'Paladin stops protecting this phone now, and you can uninstall it.';

  @override
  String get removeBodyNotes =>
      'Paladin stops protecting this phone now, and you can uninstall it. Uninstalling it deletes your locked notes, so open any you still need first.';

  @override
  String stopManagingTitle(String who) {
    return 'Stop managing $who?';
  }

  @override
  String get stopManagingBody => 'That phone keeps its rules. Pair again to manage it.';

  @override
  String pauseWho(String who) {
    return 'Pause $who?';
  }

  @override
  String get childPausedNote => 'Everything is off on that phone until you turn it back on.';

  @override
  String get stopProtectingTitle => 'Stop protecting this phone?';

  @override
  String get stopProtectingBody => 'Blocking stops here. You still manage your children\'s phones.';

  @override
  String get stopProtecting => 'Stop protecting';

  @override
  String get yourPhone => 'Your phone';

  @override
  String get sharesYourRules => 'Shares your rules';

  @override
  String get childsPhone => 'Child\'s phone';

  @override
  String get nonePaired => 'None paired yet.';

  @override
  String get childrensPhones => 'Children\'s phones';

  @override
  String get addChildPhone => '+  Add a child\'s phone';

  @override
  String get unpair => 'Unpair';

  @override
  String unpairTitle(String name) {
    return 'Unpair $name?';
  }

  @override
  String get unpairBody => 'Both phones keep their rules. Unpair on that phone too.';

  @override
  String get changePin => 'Change parent PIN';

  @override
  String get newPinTitle => 'Choose a new PIN';

  @override
  String get pinsDidntMatchNothing => 'The two PINs didn\'t match. Nothing was changed.';

  @override
  String get protectThisToo => 'Protect this device too';

  @override
  String get reportProblem => 'Report a problem';

  @override
  String get noBrowser => 'No browser opened it. Go to github.com/amrogad/paladin/issues.';

  @override
  String get parentsPhones => 'Parents\' phones';

  @override
  String get pairWithParent => 'Pair with a parent\'s phone';

  @override
  String get pausePaladin => 'Pause Paladin';

  @override
  String get needsPin => 'Needs the parent PIN';

  @override
  String waitsTime(String time) {
    return 'Waits $time';
  }

  @override
  String get stopManaging => 'Stop managing this phone';

  @override
  String get blocking => 'Blocking';

  @override
  String get blockNewApps => 'Block new apps';

  @override
  String get filterAdultSites => 'Filter adult sites';

  @override
  String get adultFilter => 'Adult filter';

  @override
  String get dnsFilterRow => 'DNS filter';

  @override
  String get filterBlocksNote => 'VPN apps and some browsers stay blocked.';

  @override
  String get timeLock => 'Time lock';

  @override
  String timeLockIs(String time) {
    return 'Time lock: $time';
  }

  @override
  String timeLockNote(String time) {
    return 'Longer: now. Shorter: after $time.';
  }

  @override
  String get protectedApps => 'Protected apps';

  @override
  String get protectedNote => 'Can\'t be uninstalled or reset.';

  @override
  String get protectedNoteChild => 'Can\'t be uninstalled or reset on that phone.';

  @override
  String get protectApp => '+  Protect an app';

  @override
  String get pickAppToProtect => 'Pick an app to protect';

  @override
  String get allowedApps => 'Allowed apps';

  @override
  String get allowedNote => 'Apps Paladin lets through.';

  @override
  String get allowApp => '+  Allow an app';

  @override
  String get pickAppToAllow => 'Allow an app';

  @override
  String get stopAllowing => 'Take it off the list';

  @override
  String get notInstalled => 'Not installed yet';

  @override
  String get blockedApps => 'Blocked apps';

  @override
  String get appsShowOnceSync => 'Its apps show here once it syncs over your home Wi-Fi.';

  @override
  String get nothingYet => 'Nothing yet.';

  @override
  String get browser => 'Browser';

  @override
  String get vpnApp => 'VPN app';

  @override
  String get unblockNeedsPin => 'Unblocking needs the parent PIN';

  @override
  String get blockAnApp => '+  Block an app';

  @override
  String get blockedSites => 'Blocked sites';

  @override
  String get blockSite => '+  Block a site';

  @override
  String get sitesNeedStrong => 'Blocking sites needs Strong.';

  @override
  String get removalPending => 'Removal pending';

  @override
  String get lockedNotes => 'Locked notes';

  @override
  String get lockedNotesNote => 'Read only after a wait you pick.';

  @override
  String get notesBroken => 'Notes can\'t be read now. Nothing was deleted; reopen Paladin.';

  @override
  String noteOpensIn(String time) {
    return 'Opens in $time';
  }

  @override
  String noteOpenFor(String time) {
    return 'Open for $time';
  }

  @override
  String noteLockedWaits(String time) {
    return 'Locked · waits $time';
  }

  @override
  String get deleteNoteTip => 'Delete note';

  @override
  String get lockNote => '+  Lock a note';

  @override
  String deleteNoteTitle(String title) {
    return 'Delete \"$title\"?';
  }

  @override
  String get deleteNoteBody => 'Nobody can read it after. Keep a paper copy if you need it.';

  @override
  String get noteLockedAgain => 'That note is locked again.';

  @override
  String get lockItAgain => 'Lock it again';

  @override
  String get lockNoteTitle => 'Lock a note';

  @override
  String get noteNameHint => 'Name, like Instagram password';

  @override
  String get noteTextHint => 'The text to lock';

  @override
  String get showTyping => 'Show what you type';

  @override
  String get hideTyping => 'Hide what you type';

  @override
  String get readingWaits => 'Reading it waits';

  @override
  String get noteStays => 'Stays on this phone only. Removing Paladin deletes it.';

  @override
  String get lockNoteButton => 'Lock note';

  @override
  String get readyNow => 'Ready now';

  @override
  String timeLeft(String time) {
    return '$time left';
  }

  @override
  String get doIt => 'Do it';

  @override
  String get notHeardYet => 'Its apps show here once it syncs over your Wi-Fi.';

  @override
  String get changesApplyAtOnce => 'Changes you make here apply at once.';

  @override
  String get pauseThisPhone => 'Pause this phone';

  @override
  String get siteFilter => 'Site filter';

  @override
  String get agreeTurnOn => 'Agree and turn on';

  @override
  String get guardTitle => 'Paladin\'s guard';

  @override
  String get guardDisclosure =>
      'Paladin uses Android\'s accessibility service only to stop Settings screens that would switch it off or change its Private DNS.';

  @override
  String get guardIsOn => 'The guard is on.';

  @override
  String get turnOnGuard => 'Turn on Paladin\'s guard';

  @override
  String get disclosurePrivacy => 'It reads only those Settings screens, on this phone. Nothing is saved or sent.';

  @override
  String get greyedOut => 'Greyed out? App info, ⋮, then Allow restricted settings.';

  @override
  String get dnsStrongBody => 'Private DNS is locked to a filter that blocks adult sites.';

  @override
  String get dnsStandardBody => 'Pick a filter, then set it as Private DNS in Android\'s settings.';

  @override
  String get dnsRecommended => 'Recommended';

  @override
  String get dnsSafe => 'Safe filters';

  @override
  String get dnsSafeNote => 'All free. Switching between them applies at once.';

  @override
  String get dnsNoteCleanBrowsing => 'Blocks adult sites. Also some piracy and streaming sites.';

  @override
  String get dnsNoteDns4eu => 'Blocks adult sites and malware. Run by the EU.';

  @override
  String get dnsNoteCloudflare => 'Blocks adult sites and malware. Also some piracy sites.';

  @override
  String get dnsNoteAdguard => 'Blocks adult sites, ads, trackers and some piracy sites.';

  @override
  String get dnsOwn => 'Type your own';

  @override
  String get dnsOwnNote => 'It must block adult sites. Paladin checks first.';

  @override
  String get dnsHowTo => 'Search DNS in Settings, pick Private DNS provider hostname, paste and save.';

  @override
  String get openSettings => 'Open settings';

  @override
  String dnsIsSet(String host) {
    return 'Private DNS is set to $host.';
  }

  @override
  String get setPrivateDns => 'Set Private DNS';

  @override
  String get privateDns => 'Private DNS';

  @override
  String get howFirm => 'How firm should Paladin be?';

  @override
  String get standard => 'Standard';

  @override
  String get standardNote => 'Set up here in a minute. Easier to get around.';

  @override
  String get strong => 'Strong';

  @override
  String get strongNote => 'Much harder to get around. Needs a computer once.';

  @override
  String get tierRow => 'Standard or Strong';

  @override
  String thisPhoneUses(String tier) {
    return 'This phone uses $tier.';
  }

  @override
  String get tierStandardNote => 'Set up on the phone. Easier to get around.';

  @override
  String get switchToStrong => 'To switch to Strong';

  @override
  String get inUse => 'In use';

  @override
  String get toStandard => 'To go back: pause, remove Paladin, reinstall it and pick Standard.';

  @override
  String get uninstallProtection => 'Uninstall protection';

  @override
  String get uninstallBody => 'Paladin can only be uninstalled after you pause it.';

  @override
  String get uninstallBodyChild => 'Paladin can only be uninstalled with the parent PIN.';

  @override
  String get uninstallOn => 'Uninstall protection is on.';

  @override
  String get turnItOn => 'Turn it on';

  @override
  String get strongTitle => 'Strong mode needs a computer once';

  @override
  String get strongBody => 'Android allows this only through a one-time setup.';

  @override
  String get fromComputer => 'From a computer';

  @override
  String get strongStep1 => '1. Remove every account (Settings, Accounts). Add them back after.';

  @override
  String get strongStep2 => '2. Turn on USB debugging (Developer options) and connect the phone.';

  @override
  String get strongStepAdb => '3. Get adb, the tool that talks to the phone:';

  @override
  String get adbWindows => 'Windows: get Platform Tools from Google, unzip it, open a terminal there.';

  @override
  String get adbMac => 'Mac, with Homebrew:';

  @override
  String get adbLinux => 'Linux (Ubuntu, Debian; on Fedora: sudo dnf install android-tools):';

  @override
  String get strongStep3 => '4. On the computer, run:';

  @override
  String get adbFromFolder => 'From the unzipped folder? Use ./adb (Mac, Linux) or .\\adb (PowerShell).';

  @override
  String get strongStep4 => '5. Open Paladin again to carry on.';

  @override
  String get welcome => 'Welcome to Paladin';

  @override
  String get intro1Body => 'Paladin blocks adult sites on this phone.';

  @override
  String get intro1Limit => 'No account needed. Paladin never sees what you browse.';

  @override
  String get intro2Title => 'Block now, unblock later';

  @override
  String get intro2Body => 'Blocking is instant. Unblocking waits, so a weak moment can pass.';

  @override
  String get intro2Limit => 'On someone else\'s phone, unblocking needs your PIN.';

  @override
  String get intro3Title => 'Change your mind any time';

  @override
  String get intro3Body => 'See and cancel waiting changes in Pending. Pausing waits too.';

  @override
  String get intro3Limit => 'You can remove Paladin only while it\'s paused.';

  @override
  String get intro4Title => 'Phones you look after too';

  @override
  String get intro4Body => 'Set up their phone with For others, then pair it with yours.';

  @override
  String get intro4Limit => 'Both phones need the same Wi-Fi to stay in sync.';

  @override
  String get tourAtStart => 'Show this tour when Paladin opens';

  @override
  String get showTour => 'Show the tour';

  @override
  String get howUse => 'How will you use Paladin here?';

  @override
  String get forMe => 'For me';

  @override
  String get forMeNote => 'Unblocking waits a time you pick.';

  @override
  String get forOthers => 'For others';

  @override
  String get forOthersNote => 'Someone you look after.';

  @override
  String get whosePhone => 'Is this their phone or yours?';

  @override
  String get theirPhone => 'Their phone';

  @override
  String get theirPhoneNote => 'Protected, and locked with a PIN you set.';

  @override
  String get myPhone => 'My phone';

  @override
  String get myPhoneNote => 'Nothing is blocked here. You manage their phones from it.';

  @override
  String get setPin => 'Set a parent PIN';

  @override
  String get setPinNote => 'Needed to unblock things or remove Paladin.';

  @override
  String get samePinAgain => 'Enter the same PIN again';

  @override
  String get pinsDidntMatch => 'The two PINs didn\'t match. Start again.';

  @override
  String get parentPin => 'Parent PIN';

  @override
  String get enterParentPin => 'Enter the parent PIN to continue.';

  @override
  String get enterPin => 'Enter a 4-digit PIN';

  @override
  String get pinWriteDown => 'Write it down somewhere safe. Paladin can\'t reset it.';

  @override
  String get stricterAtOnce => 'Blocking is instant. Unblocking waits this long.';

  @override
  String get whatToBlock => 'What to block';

  @override
  String get protectApps => 'Protect apps';

  @override
  String get pickApps => 'Pick apps';

  @override
  String get pickOtherApps => 'Pick other apps';

  @override
  String get whatPaladinHides => 'What Paladin hides';

  @override
  String get hidesBody => 'These could skip the adult filter. Uncheck one to allow it.';

  @override
  String get hidesBrowser => 'A browser Paladin can\'t set up';

  @override
  String get hidesVpn => 'A VPN app';

  @override
  String get hidesLater => 'Later, allowing one of these waits the time lock.';

  @override
  String get hidesLaterChild => 'Later, allowing one of these needs the PIN.';

  @override
  String get yourBrowser => 'Your browser';

  @override
  String get browserBody => 'Pick the browser that opens links. These keep the filter on.';

  @override
  String get browserBodyStandard => 'Pick one in Android\'s settings, with its own secure DNS off.';

  @override
  String get noBrowserHere => 'None installed (Quetta, Chrome, Brave, Vivaldi, Kiwi, Cromite). Allow one later in Apps.';

  @override
  String get chooseInAndroid => 'Choose in Android';

  @override
  String get readyTitle => 'Ready when you are';

  @override
  String get readyBody => 'You can change all of this later in Rules and More.';

  @override
  String get readyBodyChild => 'Next, pair it with your phone: More, then Pair with a parent\'s phone.';

  @override
  String get looserChanges => 'Unblocking';

  @override
  String get needPin => 'Need the parent PIN';

  @override
  String get turnPaladinOn => 'Turn Paladin on';

  @override
  String get pairIntro => 'Both phones on the same Wi-Fi.';

  @override
  String get addChildTitle => 'Add a child\'s phone';

  @override
  String get addChildStep1 => '1. On their phone, set up Paladin: For others, then Their phone.';

  @override
  String get addChildStep2 => '2. There, open More and tap Pair with a parent\'s phone.';

  @override
  String get addChildStep3 => '3. Tap it below and type the code it shows.';

  @override
  String get parentPairBody => 'On the parent\'s phone, tap Add a child\'s phone, then type this code.';

  @override
  String pairWithName(String name) {
    return 'Pair with $name';
  }

  @override
  String get codeHint => 'The 6-digit code it shows';

  @override
  String get pairing => 'Pairing…';

  @override
  String get phonesShowing => 'Phones showing a code';

  @override
  String get looking => 'Looking…';

  @override
  String get showCode => 'Show a code';

  @override
  String get newCode => 'New code';

  @override
  String get notPairedAnyMore => 'This phone isn\'t paired with this one any more.';

  @override
  String get managesThisPhone => 'Manages this phone';

  @override
  String get changeReaches => 'A change on either reaches the other over Wi-Fi.';

  @override
  String get blockAnAppTitle => 'Block an app';

  @override
  String get blockSiteTitle => 'Block a site';

  @override
  String blockAnAppFor(String who) {
    return 'Block an app for $who';
  }

  @override
  String blockSiteFor(String who) {
    return 'Block a site for $who';
  }

  @override
  String get appHint => 'App name, like Snapchat';

  @override
  String get pickAnApp => 'Pick an app';

  @override
  String get ruleNoteLock => 'Unblocking waits the time lock. Pausing lifts it.';

  @override
  String get searchApps => 'Search apps';

  @override
  String get noApps => 'No apps to pick.';

  @override
  String get noAppMatch => 'No app matches that.';

  @override
  String get searchOrType => 'Search, or type a package name or Play link';

  @override
  String typedApp(String pkg) {
    return 'Use $pkg';
  }

  @override
  String get searchOrWord => 'Search apps or type a word';

  @override
  String anyAppWith(String word) {
    return 'Any app with \"$word\" in its name';
  }

  @override
  String get unitInstant => 'instant';

  @override
  String get unitMinutes => 'minutes';

  @override
  String get unitHours => 'hours';

  @override
  String get unitDays => 'days';

  @override
  String get instant => 'Instant';

  @override
  String minutes(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n minutes', one: '1 minute');
    return '$_temp0';
  }

  @override
  String hours(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n hours', one: '1 hour');
    return '$_temp0';
  }

  @override
  String days(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n days', one: '1 day');
    return '$_temp0';
  }

  @override
  String weeks(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n weeks', one: '1 week');
    return '$_temp0';
  }

  @override
  String minShort(int n) {
    return '$n min';
  }

  @override
  String twoParts(String a, String b) {
    return '$a $b';
  }

  @override
  String inTime(String time) {
    return 'in $time';
  }

  @override
  String get now => 'now';

  @override
  String get notSynced => 'Not synced since Paladin started';

  @override
  String get syncedNow => 'Synced just now';

  @override
  String syncedAgo(String time) {
    return 'Synced $time ago';
  }

  @override
  String get notHeard => 'Not heard from yet';

  @override
  String get heardNow => 'Heard from just now';

  @override
  String heardAgo(String time) {
    return 'Heard from $time ago';
  }

  @override
  String reqUnblock(String name) {
    return 'Unblock $name';
  }

  @override
  String reqRule(String name, String wait) {
    return '$name rule: $wait';
  }

  @override
  String reqReadNote(String title) {
    return 'Read note: $title';
  }

  @override
  String reqTimeLock(String time) {
    return 'Time lock: $time';
  }

  @override
  String get reqRemove => 'Remove Paladin';

  @override
  String get reqPair => 'Pair another phone of yours';

  @override
  String get reqPause => 'Pause';

  @override
  String get reqStopBlockingNew => 'Stop blocking new apps';

  @override
  String reqStopProtecting(String name) {
    return 'Stop protecting $name';
  }

  @override
  String get reqSiteFilterOff => 'Site filter off';

  @override
  String get reqSiteFilterOn => 'Site filter on';

  @override
  String reqAllowList(String name) {
    return 'Add $name to allowed apps';
  }

  @override
  String reqDns(String host) {
    return 'DNS filter: $host';
  }

  @override
  String get helpBlocksTitle => 'What Paladin blocks';

  @override
  String get helpBlocksBody => 'Adult sites on the whole phone, through a DNS filter. On Strong, also your blocked sites and apps, and SafeSearch.';

  @override
  String get helpLockBody => 'Blocking is instant. Unblocking, switching things off and pausing wait the time lock. Set it in Rules.';

  @override
  String get helpPendingBody => 'What\'s waiting and the time left. Cancel anything before it happens, or it applies by itself.';

  @override
  String get helpPauseTitle => 'Pause and remove';

  @override
  String get helpPauseBody => 'Pause in More. Once paused, Home shows Remove Paladin. Resuming is instant.';

  @override
  String get helpAppsBody => 'New apps stay hidden until allowed. Protected apps can\'t be uninstalled or reset. These need Strong.';

  @override
  String get helpNotesBody => 'Lock away something like a password. Reading it waits the time you picked. It stays on this phone.';

  @override
  String get helpFamilyBody => 'Set up their phone with For others and a PIN, then pair it from Children\'s phones.';

  @override
  String get helpTierBody => 'Standard sets up in a minute, but is easier to get around. Strong needs a computer once.';

  @override
  String get helpPrivacyTitle => 'Your privacy';

  @override
  String get helpPrivacyBody =>
      'Paladin never sees what you browse. The DNS filter sees site names, under its own policy. A child\'s phone shows its apps to its parents. No account, no server.';

  @override
  String get rOn => 'Paladin is on.';

  @override
  String get rPinDigits => 'Choose a PIN of at least 4 digits.';

  @override
  String get rAlreadyProtected => 'This phone is already protected.';

  @override
  String get rPauseFirstStop => 'Pause Paladin first. Once it\'s paused, this phone can stop protecting itself.';

  @override
  String get rNotProtectedAnyMore => 'This phone isn\'t protected any more. It still manages your children\'s phones.';

  @override
  String rAllowed(String name) {
    return '$name is allowed.';
  }

  @override
  String rAllowedSync(String name) {
    return '$name is allowed. It shows on that phone when the two sync.';
  }

  @override
  String rNoLongerAllowed(String name) {
    return '$name is no longer allowed.';
  }

  @override
  String get rParentPairsChildren => 'A parent\'s phone pairs with children\'s phones only.';

  @override
  String get rPairOpenHour => 'Pairing is open for the next hour.';

  @override
  String get rPairOwnOpenHour => 'Pairing your own phones is open for the next hour.';

  @override
  String rPairOwnOpenFor(String time) {
    return 'Pairing your own phones is open for $time.';
  }

  @override
  String get rNeedsPin => 'That needs the parent PIN.';

  @override
  String rWaitingHappens(String time) {
    return 'Waiting: this happens in $time. You can cancel it until then.';
  }

  @override
  String rAlreadyWaitingNoReset(String time) {
    return 'Already waiting, in $time. Asking again doesn\'t reset the clock.';
  }

  @override
  String get rUnknownSetting => 'Unknown setting.';

  @override
  String get rNothingToChange => 'Nothing to change.';

  @override
  String get rNewAppsBlocked => 'New apps are blocked until you allow them.';

  @override
  String get rNewAppsNotBlocked => 'New apps aren\'t blocked any more.';

  @override
  String rProtected(String name) {
    return '$name is protected.';
  }

  @override
  String rNoLongerProtected(String name) {
    return '$name is no longer protected.';
  }

  @override
  String get rPauseFirstRemove => 'Pause Paladin first. Once it\'s paused, you can remove it.';

  @override
  String get rLetGo => 'Paladin stopped protecting this phone. You can uninstall it now.';

  @override
  String get rLetGoNotes =>
      'Paladin stopped protecting this phone. You can uninstall it now. Uninstalling deletes your locked notes, so open any you still need first.';

  @override
  String rNeverUnblocks(String name) {
    return 'No. Your own rule says $name never unblocks.';
  }

  @override
  String get rAppRulesHere => 'On this phone\'s setup, app rules follow your other devices but can\'t block apps here.';

  @override
  String get rCancelled => 'Cancelled.';

  @override
  String rNotYetIn(String time) {
    return 'Not yet: in $time.';
  }

  @override
  String get rLapsed => 'That request sat ready for over a day, so it lapsed. Ask again if you still want it.';

  @override
  String get rDone => 'Done.';

  @override
  String get rNoSuchRequest => 'No such request.';

  @override
  String rRuleWaitsLonger(String name, String time) {
    return 'Not yet: your own rule for $name makes it wait longer, in $time.';
  }

  @override
  String get rSharedRulesBroken => 'Paladin\'s shared rules didn\'t open, so it uses its strictest settings until they do.';

  @override
  String get rGuardNotRunning => 'Paladin\'s guard isn\'t running. It restarts by itself within 15 minutes, or when you reopen Paladin.';

  @override
  String get rNewerPeer => 'Another phone runs a newer Paladin. Update this one so they keep syncing.';

  @override
  String get rStdProtectionOff => 'Uninstall protection is off, so Paladin can be uninstalled at once.';

  @override
  String get rNothingToResume => 'Nothing to resume: Paladin is on.';

  @override
  String get rBackOn => 'Everything is back on.';

  @override
  String get rRuleName => 'A rule is for an app or a site, named with plain letters, digits, dots or dashes.';

  @override
  String get rNoRule => 'There\'s no rule for that.';

  @override
  String get rAlreadyBlocked => 'That\'s already blocked.';

  @override
  String rRuleRemoved(String name) {
    return 'Your $name rule is removed.';
  }

  @override
  String rRuleNowWaits(String name, String time) {
    return '$name now waits $time to unblock.';
  }

  @override
  String rRuleNever(String name) {
    return '$name now never unblocks.';
  }

  @override
  String rAlreadyWaitingApplies(String time) {
    return 'Already waiting, applies in $time.';
  }

  @override
  String rAlreadyWaitingLeft(String time) {
    return 'Already waiting, $time left.';
  }

  @override
  String rRemovingRuleWaits(String name, String time) {
    return 'Removing your $name rule waits $time. You can cancel it in Pending.';
  }

  @override
  String rThatWaits(String time) {
    return 'That waits $time. You can cancel it in Pending.';
  }

  @override
  String rSettingNow(String setting, String value) {
    return '$setting is now $value.';
  }

  @override
  String rSettingAlready(String setting, String value) {
    return '$setting is already $value.';
  }

  @override
  String rSettingGoes(String setting, String from, String to, String time) {
    return '$setting goes from $from to $to in $time, by itself. You can cancel it in Pending.';
  }

  @override
  String rRuleAlready(String wait) {
    return 'That rule is already $wait.';
  }

  @override
  String rShorteningRuleWaits(String name, String wait, String time) {
    return 'Shortening your $name rule to $wait waits $time. Cancel it in Pending.';
  }

  @override
  String rCancelledWhat(String what) {
    return 'Cancelled: $what.';
  }

  @override
  String get rAlreadyPaused => 'Already paused.';

  @override
  String get rPausedNow => 'Paused: everything is off until resumed.';

  @override
  String rAlreadyWaitingReady(String time) {
    return 'Already waiting, ready in $time.';
  }

  @override
  String rPauseWaiting(String time) {
    return 'Pause is waiting, ready in $time. It starts by itself and tells you.';
  }

  @override
  String rNotYetReady(String time) {
    return 'Not yet. Ready in $time.';
  }

  @override
  String get rAppliesByItself => 'That one applies by itself.';

  @override
  String get rUpdateBoth => 'Update Paladin on both phones, then pair them again.';

  @override
  String get rBothChild => 'Both phones are set up for a child. Pair each one with a parent\'s phone instead.';

  @override
  String get rPairOwnWaits => 'Only a child\'s phone can pair with this one.';

  @override
  String rPairedShareWith(String name) {
    return 'Paired with $name. The two phones now share their rules.';
  }

  @override
  String get rPairedShare => 'Paired. The two phones now share their rules.';

  @override
  String rPairedManagedBy(String name) {
    return 'Paired. $name can now manage this phone\'s rules.';
  }

  @override
  String rPairedYouManage(String name) {
    return 'Paired. You now manage $name from this phone.';
  }

  @override
  String get rCodeNoMatch => 'That code didn\'t match. Check it and try again.';

  @override
  String get rPairFailed => 'That didn\'t work. Try pairing again.';

  @override
  String get rUpdateOther => 'Update Paladin on the other phone, then pair them again.';

  @override
  String get rCoreNotOpen => 'Paladin\'s core isn\'t open.';

  @override
  String get rNoLongerManages => 'This phone doesn\'t manage that phone any more.';

  @override
  String get rSharedNoAnswer => 'Paladin\'s shared rules didn\'t answer. Nothing was changed.';

  @override
  String get rStoppedSyncing => 'This device stopped syncing. Its rules stay as they are.';

  @override
  String get rNoteNeedsText => 'A note needs some text.';

  @override
  String get rNoteTooLong => 'A note holds 4000 characters at most.';

  @override
  String get rKeystore => 'The phone\'s keystore didn\'t answer, so nothing was locked. Try again in a moment.';

  @override
  String get rLockCheck => 'Locking didn\'t check out, so nothing was locked. Try again.';

  @override
  String rNoteLocked(String time) {
    return 'Locked. Reading it waits $time from when you ask.';
  }

  @override
  String get rNoteOpenNow => 'It\'s open now.';

  @override
  String get rNoteAsked => 'Asked. It opens when the wait is over. You can cancel it in Pending.';

  @override
  String get rNoteIsLocked => 'The note is locked.';

  @override
  String get rNoteKeyGone => 'This note can\'t be read on this phone anymore: the key that locked it is gone. Use your paper copy, then delete this note.';

  @override
  String get rRenamed => 'Renamed.';

  @override
  String get rNotPairedAnyMore => 'That phone isn\'t paired with this one any more.';

  @override
  String get rDidntWork => 'That didn\'t work. Nothing was changed.';

  @override
  String get rUnmanaged => 'This phone no longer manages it. Its rules stay as they are.';

  @override
  String get rAlreadyDone => 'Already done.';

  @override
  String get rWentWrong => 'Something went wrong.';

  @override
  String rBlockedAgain(String name) {
    return '$name is blocked again.';
  }

  @override
  String rBlocked(String name) {
    return '$name is blocked.';
  }

  @override
  String rListed(String name) {
    return '$name is on your allowed list.';
  }

  @override
  String rUnlisted(String name) {
    return '$name is off your allowed list.';
  }

  @override
  String rDnsNow(String host) {
    return 'The DNS filter is $host now.';
  }

  @override
  String get rDnsNoFilter => 'That DNS doesn\'t block adult sites, so it can\'t be the adult filter. Pick one from the list, or another DNS that blocks them.';

  @override
  String get rDnsUnreachable => 'Paladin couldn\'t reach that DNS to check it. Check the name and the connection, then try again.';

  @override
  String rBrowserSet(String name) {
    return '$name opens links now.';
  }

  @override
  String get rNotDns => 'That isn\'t a DNS address. It looks like dns.example.com.';

  @override
  String rDnsNotYet(String host) {
    return 'Private DNS isn\'t on $host yet, so adult sites aren\'t filtered. Paladin keeps trying; if this stays, check the address in Rules.';
  }

  @override
  String rStdDnsUnset(String host) {
    return 'Private DNS isn\'t set to $host, so adult sites aren\'t filtered. Set it in Android\'s settings.';
  }

  @override
  String get rGuardOff => 'Paladin\'s guard is off in Android\'s accessibility settings, so Paladin can be switched off in Settings.';

  @override
  String get rAlreadySetUp => 'Paladin is already set up.';

  @override
  String get rOnlySelf => 'Only a phone set up for yourself can do that.';

  @override
  String get rPinChanged => 'The parent PIN is changed.';
}
