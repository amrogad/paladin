import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('ar'), Locale('en'), Locale('es'), Locale('fr')];

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @continueButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @keepIt.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get keepIt;

  /// No description provided for @yesDoIt.
  ///
  /// In en, this message translates to:
  /// **'Yes, do it'**
  String get yesDoIt;

  /// No description provided for @stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stop;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @pair.
  ///
  /// In en, this message translates to:
  /// **'Pair'**
  String get pair;

  /// No description provided for @show.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get show;

  /// No description provided for @ask.
  ///
  /// In en, this message translates to:
  /// **'Ask'**
  String get ask;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copied;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @unblock.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get unblock;

  /// No description provided for @block.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get block;

  /// No description provided for @pick.
  ///
  /// In en, this message translates to:
  /// **'Pick'**
  String get pick;

  /// No description provided for @set.
  ///
  /// In en, this message translates to:
  /// **'Set'**
  String get set;

  /// No description provided for @rename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get rename;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get getStarted;

  /// No description provided for @help.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get help;

  /// No description provided for @wrongPin.
  ///
  /// In en, this message translates to:
  /// **'That PIN isn\'t right.'**
  String get wrongPin;

  /// No description provided for @didntWork.
  ///
  /// In en, this message translates to:
  /// **'That didn\'t work. Nothing was changed; try again.'**
  String get didntWork;

  /// No description provided for @on.
  ///
  /// In en, this message translates to:
  /// **'on'**
  String get on;

  /// No description provided for @off.
  ///
  /// In en, this message translates to:
  /// **'off'**
  String get off;

  /// No description provided for @never.
  ///
  /// In en, this message translates to:
  /// **'never'**
  String get never;

  /// No description provided for @thisPhone.
  ///
  /// In en, this message translates to:
  /// **'this phone'**
  String get thisPhone;

  /// No description provided for @cantReadSettings.
  ///
  /// In en, this message translates to:
  /// **'Paladin couldn\'t read its settings.'**
  String get cantReadSettings;

  /// No description provided for @starting.
  ///
  /// In en, this message translates to:
  /// **'Starting…'**
  String get starting;

  /// No description provided for @protectionStaysOn.
  ///
  /// In en, this message translates to:
  /// **'Protection stays on meanwhile. Try again, or restart the phone if this keeps happening.'**
  String get protectionStaysOn;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navRules.
  ///
  /// In en, this message translates to:
  /// **'Rules'**
  String get navRules;

  /// No description provided for @navApps.
  ///
  /// In en, this message translates to:
  /// **'Apps'**
  String get navApps;

  /// No description provided for @navPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get navPending;

  /// No description provided for @navMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get navMore;

  /// No description provided for @thisDevice.
  ///
  /// In en, this message translates to:
  /// **'This device'**
  String get thisDevice;

  /// No description provided for @otherDevices.
  ///
  /// In en, this message translates to:
  /// **'Other devices'**
  String get otherDevices;

  /// No description provided for @otherDevicesNote.
  ///
  /// In en, this message translates to:
  /// **'Pair another phone of yours, or a child\'s phone'**
  String get otherDevicesNote;

  /// No description provided for @stepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String stepOf(int step, int total);

  /// No description provided for @beta.
  ///
  /// In en, this message translates to:
  /// **'Beta'**
  String get beta;

  /// No description provided for @footer.
  ///
  /// In en, this message translates to:
  /// **'Works offline. No account needed.'**
  String get footer;

  /// No description provided for @protectionOn.
  ///
  /// In en, this message translates to:
  /// **'Protection is on'**
  String get protectionOn;

  /// No description provided for @looserWaitTime.
  ///
  /// In en, this message translates to:
  /// **'Less strict changes wait {time}.'**
  String looserWaitTime(String time);

  /// No description provided for @looseningNeedsPin.
  ///
  /// In en, this message translates to:
  /// **'Less strict changes need the parent PIN.'**
  String get looseningNeedsPin;

  /// No description provided for @paused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get paused;

  /// No description provided for @pausedNote.
  ///
  /// In en, this message translates to:
  /// **'Everything is off until you turn it back on.'**
  String get pausedNote;

  /// No description provided for @offForPass.
  ///
  /// In en, this message translates to:
  /// **'Off for a pass'**
  String get offForPass;

  /// No description provided for @passNote.
  ///
  /// In en, this message translates to:
  /// **'Everything comes back on {when}.'**
  String passNote(String when);

  /// No description provided for @somethingNeedsYou.
  ///
  /// In en, this message translates to:
  /// **'On, but something needs you'**
  String get somethingNeedsYou;

  /// No description provided for @turnBackOn.
  ///
  /// In en, this message translates to:
  /// **'Turn everything back on'**
  String get turnBackOn;

  /// No description provided for @stopProtectingPhone.
  ///
  /// In en, this message translates to:
  /// **'Stop protecting this phone'**
  String get stopProtectingPhone;

  /// No description provided for @removePaladin.
  ///
  /// In en, this message translates to:
  /// **'Remove Paladin'**
  String get removePaladin;

  /// No description provided for @turnOnProtection.
  ///
  /// In en, this message translates to:
  /// **'Turn on uninstall protection'**
  String get turnOnProtection;

  /// No description provided for @pendingChanges.
  ///
  /// In en, this message translates to:
  /// **'Pending changes'**
  String get pendingChanges;

  /// No description provided for @nothingWaiting.
  ///
  /// In en, this message translates to:
  /// **'Nothing is waiting.'**
  String get nothingWaiting;

  /// No description provided for @countingDown.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 change counting down.} other{{n} changes counting down.}}'**
  String countingDown(int n);

  /// No description provided for @pendingSummary.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 change waiting, {r} ready now.} other{{n} changes waiting, {r} ready now.}}'**
  String pendingSummary(int n, int r);

  /// No description provided for @seePending.
  ///
  /// In en, this message translates to:
  /// **'See pending changes'**
  String get seePending;

  /// No description provided for @areYouSure.
  ///
  /// In en, this message translates to:
  /// **'Are you sure?'**
  String get areYouSure;

  /// No description provided for @warnRemove.
  ///
  /// In en, this message translates to:
  /// **'This removes Paladin from this phone for good.'**
  String get warnRemove;

  /// No description provided for @warnRemoveNotes.
  ///
  /// In en, this message translates to:
  /// **'This removes Paladin from this phone for good. Uninstalling it deletes your locked notes.'**
  String get warnRemoveNotes;

  /// No description provided for @warnPause.
  ///
  /// In en, this message translates to:
  /// **'This switches everything off until you resume.'**
  String get warnPause;

  /// No description provided for @removeTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove Paladin?'**
  String get removeTitle;

  /// No description provided for @removeBody.
  ///
  /// In en, this message translates to:
  /// **'Paladin stops protecting this phone now, and you can uninstall it.'**
  String get removeBody;

  /// No description provided for @removeBodyNotes.
  ///
  /// In en, this message translates to:
  /// **'Paladin stops protecting this phone now, and you can uninstall it. Uninstalling it deletes your locked notes, so open any you still need first.'**
  String get removeBodyNotes;

  /// No description provided for @stopManagingTitle.
  ///
  /// In en, this message translates to:
  /// **'Stop managing {who}?'**
  String stopManagingTitle(String who);

  /// No description provided for @stopManagingBody.
  ///
  /// In en, this message translates to:
  /// **'That phone keeps its rules. To manage it again, pair the two phones again.'**
  String get stopManagingBody;

  /// No description provided for @pauseWho.
  ///
  /// In en, this message translates to:
  /// **'Pause {who}?'**
  String pauseWho(String who);

  /// No description provided for @childPausedNote.
  ///
  /// In en, this message translates to:
  /// **'Everything is off on that phone until you turn it back on.'**
  String get childPausedNote;

  /// No description provided for @stopProtectingTitle.
  ///
  /// In en, this message translates to:
  /// **'Stop protecting this phone?'**
  String get stopProtectingTitle;

  /// No description provided for @stopProtectingBody.
  ///
  /// In en, this message translates to:
  /// **'Paladin stops blocking on this phone and stops sharing rules with your other phones. It keeps managing your children\'s phones.'**
  String get stopProtectingBody;

  /// No description provided for @stopProtecting.
  ///
  /// In en, this message translates to:
  /// **'Stop protecting'**
  String get stopProtecting;

  /// No description provided for @yourPhone.
  ///
  /// In en, this message translates to:
  /// **'Your phone'**
  String get yourPhone;

  /// No description provided for @sharesYourRules.
  ///
  /// In en, this message translates to:
  /// **'Shares your rules'**
  String get sharesYourRules;

  /// No description provided for @childsPhone.
  ///
  /// In en, this message translates to:
  /// **'Child\'s phone'**
  String get childsPhone;

  /// No description provided for @nonePaired.
  ///
  /// In en, this message translates to:
  /// **'None paired yet.'**
  String get nonePaired;

  /// No description provided for @childrensPhones.
  ///
  /// In en, this message translates to:
  /// **'Children\'s phones'**
  String get childrensPhones;

  /// No description provided for @addChildPhone.
  ///
  /// In en, this message translates to:
  /// **'+  Add a child\'s phone'**
  String get addChildPhone;

  /// No description provided for @addOwnPhone.
  ///
  /// In en, this message translates to:
  /// **'+  Add another phone of yours'**
  String get addOwnPhone;

  /// No description provided for @unpair.
  ///
  /// In en, this message translates to:
  /// **'Unpair'**
  String get unpair;

  /// No description provided for @unpairTitle.
  ///
  /// In en, this message translates to:
  /// **'Unpair {name}?'**
  String unpairTitle(String name);

  /// No description provided for @unpairBody.
  ///
  /// In en, this message translates to:
  /// **'This phone stops sharing rules with it. Do the same on that phone. Both keep the rules they have now.'**
  String get unpairBody;

  /// No description provided for @changePin.
  ///
  /// In en, this message translates to:
  /// **'Change parent PIN'**
  String get changePin;

  /// No description provided for @newPinTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a new PIN'**
  String get newPinTitle;

  /// No description provided for @pinsDidntMatchNothing.
  ///
  /// In en, this message translates to:
  /// **'The two PINs didn\'t match. Nothing was changed.'**
  String get pinsDidntMatchNothing;

  /// No description provided for @protectThisToo.
  ///
  /// In en, this message translates to:
  /// **'Protect this device too'**
  String get protectThisToo;

  /// No description provided for @reportProblem.
  ///
  /// In en, this message translates to:
  /// **'Report a problem'**
  String get reportProblem;

  /// No description provided for @noBrowser.
  ///
  /// In en, this message translates to:
  /// **'No browser opened it. Go to github.com/amrogad/paladin/issues.'**
  String get noBrowser;

  /// No description provided for @parentsPhones.
  ///
  /// In en, this message translates to:
  /// **'Parents\' phones'**
  String get parentsPhones;

  /// No description provided for @pairWithParent.
  ///
  /// In en, this message translates to:
  /// **'Pair with a parent\'s phone'**
  String get pairWithParent;

  /// No description provided for @pausePaladin.
  ///
  /// In en, this message translates to:
  /// **'Pause Paladin'**
  String get pausePaladin;

  /// No description provided for @needsPin.
  ///
  /// In en, this message translates to:
  /// **'Needs the parent PIN'**
  String get needsPin;

  /// No description provided for @waitsTime.
  ///
  /// In en, this message translates to:
  /// **'Waits {time}'**
  String waitsTime(String time);

  /// No description provided for @stopManaging.
  ///
  /// In en, this message translates to:
  /// **'Stop managing this phone'**
  String get stopManaging;

  /// No description provided for @blocking.
  ///
  /// In en, this message translates to:
  /// **'Blocking'**
  String get blocking;

  /// No description provided for @blockNewApps.
  ///
  /// In en, this message translates to:
  /// **'Block new apps'**
  String get blockNewApps;

  /// No description provided for @filterAdultSites.
  ///
  /// In en, this message translates to:
  /// **'Filter adult sites'**
  String get filterAdultSites;

  /// No description provided for @adultFilter.
  ///
  /// In en, this message translates to:
  /// **'Adult filter'**
  String get adultFilter;

  /// No description provided for @dnsFilterRow.
  ///
  /// In en, this message translates to:
  /// **'DNS filter'**
  String get dnsFilterRow;

  /// No description provided for @filterBlocksNote.
  ///
  /// In en, this message translates to:
  /// **'While it\'s on, VPN apps and some browsers stay blocked until you allow them in Apps.'**
  String get filterBlocksNote;

  /// No description provided for @timeLock.
  ///
  /// In en, this message translates to:
  /// **'Time lock'**
  String get timeLock;

  /// No description provided for @looserWait.
  ///
  /// In en, this message translates to:
  /// **'Less strict changes wait'**
  String get looserWait;

  /// No description provided for @timeLockNote.
  ///
  /// In en, this message translates to:
  /// **'Raising it applies now. Lowering it waits {time}.'**
  String timeLockNote(String time);

  /// No description provided for @protectedApps.
  ///
  /// In en, this message translates to:
  /// **'Protected apps'**
  String get protectedApps;

  /// No description provided for @protectedNote.
  ///
  /// In en, this message translates to:
  /// **'Can\'t be uninstalled or reset.'**
  String get protectedNote;

  /// No description provided for @protectedNoteChild.
  ///
  /// In en, this message translates to:
  /// **'Can\'t be uninstalled or reset on that phone.'**
  String get protectedNoteChild;

  /// No description provided for @protectApp.
  ///
  /// In en, this message translates to:
  /// **'+  Protect an app'**
  String get protectApp;

  /// No description provided for @pickAppToProtect.
  ///
  /// In en, this message translates to:
  /// **'Pick an app to protect'**
  String get pickAppToProtect;

  /// No description provided for @allowedApps.
  ///
  /// In en, this message translates to:
  /// **'Allowed apps'**
  String get allowedApps;

  /// No description provided for @allowedNote.
  ///
  /// In en, this message translates to:
  /// **'These aren\'t blocked as new apps. While the adult filter is on, VPN apps and some browsers need to be here too.'**
  String get allowedNote;

  /// No description provided for @allowApp.
  ///
  /// In en, this message translates to:
  /// **'+  Allow an app'**
  String get allowApp;

  /// No description provided for @pickAppToAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow an app'**
  String get pickAppToAllow;

  /// No description provided for @stopAllowing.
  ///
  /// In en, this message translates to:
  /// **'Take it off the list'**
  String get stopAllowing;

  /// No description provided for @notInstalled.
  ///
  /// In en, this message translates to:
  /// **'Not installed yet'**
  String get notInstalled;

  /// No description provided for @blockedApps.
  ///
  /// In en, this message translates to:
  /// **'Blocked apps'**
  String get blockedApps;

  /// No description provided for @appsShowOnceSync.
  ///
  /// In en, this message translates to:
  /// **'Its apps show here once it syncs over your home Wi-Fi.'**
  String get appsShowOnceSync;

  /// No description provided for @nothingYet.
  ///
  /// In en, this message translates to:
  /// **'Nothing yet.'**
  String get nothingYet;

  /// No description provided for @browser.
  ///
  /// In en, this message translates to:
  /// **'Browser'**
  String get browser;

  /// No description provided for @vpnApp.
  ///
  /// In en, this message translates to:
  /// **'VPN app'**
  String get vpnApp;

  /// No description provided for @unblockNeedsPin.
  ///
  /// In en, this message translates to:
  /// **'Unblocking needs the parent PIN'**
  String get unblockNeedsPin;

  /// No description provided for @unblockWaits.
  ///
  /// In en, this message translates to:
  /// **'Unblocking waits {time}'**
  String unblockWaits(String time);

  /// No description provided for @blockAnApp.
  ///
  /// In en, this message translates to:
  /// **'+  Block an app'**
  String get blockAnApp;

  /// No description provided for @blockedSites.
  ///
  /// In en, this message translates to:
  /// **'Blocked sites'**
  String get blockedSites;

  /// No description provided for @blockSite.
  ///
  /// In en, this message translates to:
  /// **'+  Block a site'**
  String get blockSite;

  /// No description provided for @sitesNeedStrong.
  ///
  /// In en, this message translates to:
  /// **'Blocking sites needs Strong.'**
  String get sitesNeedStrong;

  /// No description provided for @removalPending.
  ///
  /// In en, this message translates to:
  /// **'Removal pending'**
  String get removalPending;

  /// No description provided for @lockedNotes.
  ///
  /// In en, this message translates to:
  /// **'Locked notes'**
  String get lockedNotes;

  /// No description provided for @lockedNotesNote.
  ///
  /// In en, this message translates to:
  /// **'Read only after a wait you pick.'**
  String get lockedNotesNote;

  /// No description provided for @notesBroken.
  ///
  /// In en, this message translates to:
  /// **'Your locked notes can\'t be read right now. Nothing was deleted; reopen Paladin to try again.'**
  String get notesBroken;

  /// No description provided for @noteOpensIn.
  ///
  /// In en, this message translates to:
  /// **'Opens in {time}'**
  String noteOpensIn(String time);

  /// No description provided for @noteOpenFor.
  ///
  /// In en, this message translates to:
  /// **'Open for {time}'**
  String noteOpenFor(String time);

  /// No description provided for @noteLockedWaits.
  ///
  /// In en, this message translates to:
  /// **'Locked · waits {time}'**
  String noteLockedWaits(String time);

  /// No description provided for @deleteNoteTip.
  ///
  /// In en, this message translates to:
  /// **'Delete note'**
  String get deleteNoteTip;

  /// No description provided for @lockNote.
  ///
  /// In en, this message translates to:
  /// **'+  Lock a note'**
  String get lockNote;

  /// No description provided for @deleteNoteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{title}\"?'**
  String deleteNoteTitle(String title);

  /// No description provided for @deleteNoteBody.
  ///
  /// In en, this message translates to:
  /// **'It\'s gone for good, and nobody can read it after. Keep a paper copy of anything you can\'t lose.'**
  String get deleteNoteBody;

  /// No description provided for @noteLockedAgain.
  ///
  /// In en, this message translates to:
  /// **'That note is locked again.'**
  String get noteLockedAgain;

  /// No description provided for @lockItAgain.
  ///
  /// In en, this message translates to:
  /// **'Lock it again'**
  String get lockItAgain;

  /// No description provided for @lockNoteTitle.
  ///
  /// In en, this message translates to:
  /// **'Lock a note'**
  String get lockNoteTitle;

  /// No description provided for @noteNameHint.
  ///
  /// In en, this message translates to:
  /// **'Name, like Instagram password'**
  String get noteNameHint;

  /// No description provided for @noteTextHint.
  ///
  /// In en, this message translates to:
  /// **'The text to lock'**
  String get noteTextHint;

  /// No description provided for @showTyping.
  ///
  /// In en, this message translates to:
  /// **'Show what you type'**
  String get showTyping;

  /// No description provided for @hideTyping.
  ///
  /// In en, this message translates to:
  /// **'Hide what you type'**
  String get hideTyping;

  /// No description provided for @readingWaits.
  ///
  /// In en, this message translates to:
  /// **'Reading it waits'**
  String get readingWaits;

  /// No description provided for @noteStays.
  ///
  /// In en, this message translates to:
  /// **'Stays on this phone only. Removing Paladin deletes it.'**
  String get noteStays;

  /// No description provided for @lockNoteButton.
  ///
  /// In en, this message translates to:
  /// **'Lock note'**
  String get lockNoteButton;

  /// No description provided for @readyNow.
  ///
  /// In en, this message translates to:
  /// **'Ready now'**
  String get readyNow;

  /// No description provided for @timeLeft.
  ///
  /// In en, this message translates to:
  /// **'{time} left'**
  String timeLeft(String time);

  /// No description provided for @doIt.
  ///
  /// In en, this message translates to:
  /// **'Do it'**
  String get doIt;

  /// No description provided for @notHeardYet.
  ///
  /// In en, this message translates to:
  /// **'Not heard from yet. Its apps show here once it syncs over your home Wi-Fi.'**
  String get notHeardYet;

  /// No description provided for @changesApplyAtOnce.
  ///
  /// In en, this message translates to:
  /// **'Changes you make here apply at once.'**
  String get changesApplyAtOnce;

  /// No description provided for @pauseThisPhone.
  ///
  /// In en, this message translates to:
  /// **'Pause this phone'**
  String get pauseThisPhone;

  /// No description provided for @siteFilter.
  ///
  /// In en, this message translates to:
  /// **'Site filter'**
  String get siteFilter;

  /// No description provided for @agreeTurnOn.
  ///
  /// In en, this message translates to:
  /// **'Agree and turn on'**
  String get agreeTurnOn;

  /// No description provided for @guardTitle.
  ///
  /// In en, this message translates to:
  /// **'Paladin\'s guard'**
  String get guardTitle;

  /// No description provided for @guardDisclosure.
  ///
  /// In en, this message translates to:
  /// **'Paladin uses Android\'s accessibility service only to stop Settings screens that would switch it off or change its Private DNS.'**
  String get guardDisclosure;

  /// No description provided for @guardIsOn.
  ///
  /// In en, this message translates to:
  /// **'The guard is on.'**
  String get guardIsOn;

  /// No description provided for @turnOnGuard.
  ///
  /// In en, this message translates to:
  /// **'Turn on Paladin\'s guard'**
  String get turnOnGuard;

  /// No description provided for @disclosurePrivacy.
  ///
  /// In en, this message translates to:
  /// **'It reads only those Settings screens, on this phone. Nothing is saved or sent.'**
  String get disclosurePrivacy;

  /// No description provided for @greyedOut.
  ///
  /// In en, this message translates to:
  /// **'Greyed out? In Paladin\'s app info, tap the three dots, then Allow restricted settings.'**
  String get greyedOut;

  /// No description provided for @dnsStrongBody.
  ///
  /// In en, this message translates to:
  /// **'Paladin points this phone\'s Private DNS at a DNS that blocks adult sites, and locks it there. It covers every browser and app.'**
  String get dnsStrongBody;

  /// No description provided for @dnsStandardBody.
  ///
  /// In en, this message translates to:
  /// **'The adult filter is Android\'s Private DNS, pointed at a DNS that blocks adult sites. Pick one, then set it in Android\'s settings.'**
  String get dnsStandardBody;

  /// No description provided for @dnsRecommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get dnsRecommended;

  /// No description provided for @dnsRecommendedNote.
  ///
  /// In en, this message translates to:
  /// **'Blocks adult sites, gambling, ads and trackers. Mullvad plans to shut it down.'**
  String get dnsRecommendedNote;

  /// No description provided for @dnsSafe.
  ///
  /// In en, this message translates to:
  /// **'Safe filters'**
  String get dnsSafe;

  /// No description provided for @dnsSafeNote.
  ///
  /// In en, this message translates to:
  /// **'All free. Switching between them applies at once.'**
  String get dnsSafeNote;

  /// No description provided for @dnsNoteCleanBrowsing.
  ///
  /// In en, this message translates to:
  /// **'Blocks adult sites. Also some piracy and streaming sites.'**
  String get dnsNoteCleanBrowsing;

  /// No description provided for @dnsNoteDns4eu.
  ///
  /// In en, this message translates to:
  /// **'Blocks adult sites and malware. Run by the EU.'**
  String get dnsNoteDns4eu;

  /// No description provided for @dnsNoteCloudflare.
  ///
  /// In en, this message translates to:
  /// **'Blocks adult sites and malware. Also some piracy sites.'**
  String get dnsNoteCloudflare;

  /// No description provided for @dnsNoteAdguard.
  ///
  /// In en, this message translates to:
  /// **'Blocks adult sites, ads and trackers. Also some piracy sites.'**
  String get dnsNoteAdguard;

  /// No description provided for @dnsOwn.
  ///
  /// In en, this message translates to:
  /// **'Type your own'**
  String get dnsOwn;

  /// No description provided for @dnsOwnNote.
  ///
  /// In en, this message translates to:
  /// **'It has to block adult sites itself. Paladin can\'t check that.'**
  String get dnsOwnNote;

  /// No description provided for @dnsHowTo.
  ///
  /// In en, this message translates to:
  /// **'In Android\'s settings, find Private DNS (search for DNS if you don\'t see it), pick Private DNS provider hostname, paste the address and save.'**
  String get dnsHowTo;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get openSettings;

  /// No description provided for @dnsIsSet.
  ///
  /// In en, this message translates to:
  /// **'Private DNS is set to {host}.'**
  String dnsIsSet(String host);

  /// No description provided for @setPrivateDns.
  ///
  /// In en, this message translates to:
  /// **'Set Private DNS'**
  String get setPrivateDns;

  /// No description provided for @privateDns.
  ///
  /// In en, this message translates to:
  /// **'Private DNS'**
  String get privateDns;

  /// No description provided for @howFirm.
  ///
  /// In en, this message translates to:
  /// **'How firm should Paladin be?'**
  String get howFirm;

  /// No description provided for @standard.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get standard;

  /// No description provided for @standardNote.
  ///
  /// In en, this message translates to:
  /// **'Set up here in a minute. Easier to get around.'**
  String get standardNote;

  /// No description provided for @strong.
  ///
  /// In en, this message translates to:
  /// **'Strong'**
  String get strong;

  /// No description provided for @strongNote.
  ///
  /// In en, this message translates to:
  /// **'Much harder to get around. Needs a computer once.'**
  String get strongNote;

  /// No description provided for @tierRow.
  ///
  /// In en, this message translates to:
  /// **'Standard or Strong'**
  String get tierRow;

  /// No description provided for @thisPhoneUses.
  ///
  /// In en, this message translates to:
  /// **'This phone uses {tier}.'**
  String thisPhoneUses(String tier);

  /// No description provided for @tierStandardNote.
  ///
  /// In en, this message translates to:
  /// **'Set up on this phone. Someone who knows how can get around it.'**
  String get tierStandardNote;

  /// No description provided for @switchToStrong.
  ///
  /// In en, this message translates to:
  /// **'To switch to Strong'**
  String get switchToStrong;

  /// No description provided for @inUse.
  ///
  /// In en, this message translates to:
  /// **'In use'**
  String get inUse;

  /// No description provided for @toStandard.
  ///
  /// In en, this message translates to:
  /// **'To go back to Standard, pause Paladin and remove it, then install it again and pick Standard.'**
  String get toStandard;

  /// No description provided for @uninstallProtection.
  ///
  /// In en, this message translates to:
  /// **'Uninstall protection'**
  String get uninstallProtection;

  /// No description provided for @uninstallBody.
  ///
  /// In en, this message translates to:
  /// **'Paladin can only be uninstalled after you pause it.'**
  String get uninstallBody;

  /// No description provided for @uninstallBodyChild.
  ///
  /// In en, this message translates to:
  /// **'Paladin can only be uninstalled with the parent PIN.'**
  String get uninstallBodyChild;

  /// No description provided for @uninstallOn.
  ///
  /// In en, this message translates to:
  /// **'Uninstall protection is on.'**
  String get uninstallOn;

  /// No description provided for @turnItOn.
  ///
  /// In en, this message translates to:
  /// **'Turn it on'**
  String get turnItOn;

  /// No description provided for @strongTitle.
  ///
  /// In en, this message translates to:
  /// **'Strong mode needs a computer once'**
  String get strongTitle;

  /// No description provided for @strongBody.
  ///
  /// In en, this message translates to:
  /// **'Android allows this only through a one-time setup.'**
  String get strongBody;

  /// No description provided for @fromComputer.
  ///
  /// In en, this message translates to:
  /// **'From a computer'**
  String get fromComputer;

  /// No description provided for @strongStep1.
  ///
  /// In en, this message translates to:
  /// **'1. Remove every account from this phone (Settings, Accounts). You can add them back after.'**
  String get strongStep1;

  /// No description provided for @strongStep2.
  ///
  /// In en, this message translates to:
  /// **'2. Turn on USB debugging (Settings, Developer options) and connect the phone.'**
  String get strongStep2;

  /// No description provided for @strongStepAdb.
  ///
  /// In en, this message translates to:
  /// **'3. Get adb, the tool that talks to the phone:'**
  String get strongStepAdb;

  /// No description provided for @adbWindows.
  ///
  /// In en, this message translates to:
  /// **'Windows: download Platform Tools from Google\'s page, unzip it, and open a terminal in that folder.'**
  String get adbWindows;

  /// No description provided for @adbMac.
  ///
  /// In en, this message translates to:
  /// **'Mac, with Homebrew:'**
  String get adbMac;

  /// No description provided for @adbLinux.
  ///
  /// In en, this message translates to:
  /// **'Linux (Ubuntu, Debian; on Fedora: sudo dnf install android-tools):'**
  String get adbLinux;

  /// No description provided for @strongStep3.
  ///
  /// In en, this message translates to:
  /// **'4. On the computer, run:'**
  String get strongStep3;

  /// No description provided for @adbFromFolder.
  ///
  /// In en, this message translates to:
  /// **'Running it from the unzipped folder? Start with ./adb on Mac or Linux, or .\\adb in PowerShell.'**
  String get adbFromFolder;

  /// No description provided for @strongStep4.
  ///
  /// In en, this message translates to:
  /// **'5. Open Paladin again to carry on.'**
  String get strongStep4;

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Paladin'**
  String get welcome;

  /// No description provided for @intro1Body.
  ///
  /// In en, this message translates to:
  /// **'Paladin blocks adult sites on this phone.'**
  String get intro1Body;

  /// No description provided for @intro1Limit.
  ///
  /// In en, this message translates to:
  /// **'No account needed. Paladin never sees what you browse.'**
  String get intro1Limit;

  /// No description provided for @intro2Title.
  ///
  /// In en, this message translates to:
  /// **'Stricter now, less strict later'**
  String get intro2Title;

  /// No description provided for @intro2Body.
  ///
  /// In en, this message translates to:
  /// **'Blocking more works right away. Unblocking waits a time you pick, like a day, so a weak moment can pass.'**
  String get intro2Body;

  /// No description provided for @intro2Limit.
  ///
  /// In en, this message translates to:
  /// **'On a phone set up for someone else, unblocking needs your PIN instead.'**
  String get intro2Limit;

  /// No description provided for @intro3Title.
  ///
  /// In en, this message translates to:
  /// **'Change your mind any time'**
  String get intro3Title;

  /// No description provided for @intro3Body.
  ///
  /// In en, this message translates to:
  /// **'Anything that waits shows in Pending, where you can cancel it. Pause switches Paladin off until you turn it back on, and it waits too.'**
  String get intro3Body;

  /// No description provided for @intro3Limit.
  ///
  /// In en, this message translates to:
  /// **'You can remove Paladin only while it\'s paused.'**
  String get intro3Limit;

  /// No description provided for @intro4Title.
  ///
  /// In en, this message translates to:
  /// **'Phones you look after too'**
  String get intro4Title;

  /// No description provided for @intro4Body.
  ///
  /// In en, this message translates to:
  /// **'Set up Paladin on their phone with For others, then pair it with yours. Then you change its rules from your phone.'**
  String get intro4Body;

  /// No description provided for @intro4Limit.
  ///
  /// In en, this message translates to:
  /// **'Both phones need the same Wi-Fi to stay in sync.'**
  String get intro4Limit;

  /// No description provided for @tourAtStart.
  ///
  /// In en, this message translates to:
  /// **'Show this tour when Paladin opens'**
  String get tourAtStart;

  /// No description provided for @showTour.
  ///
  /// In en, this message translates to:
  /// **'Show the tour'**
  String get showTour;

  /// No description provided for @howUse.
  ///
  /// In en, this message translates to:
  /// **'How will you use Paladin here?'**
  String get howUse;

  /// No description provided for @forMe.
  ///
  /// In en, this message translates to:
  /// **'For me'**
  String get forMe;

  /// No description provided for @forMeNote.
  ///
  /// In en, this message translates to:
  /// **'Less strict changes wait a time you pick.'**
  String get forMeNote;

  /// No description provided for @forOthers.
  ///
  /// In en, this message translates to:
  /// **'For others'**
  String get forOthers;

  /// No description provided for @forOthersNote.
  ///
  /// In en, this message translates to:
  /// **'Someone you look after.'**
  String get forOthersNote;

  /// No description provided for @whosePhone.
  ///
  /// In en, this message translates to:
  /// **'Is this their phone or yours?'**
  String get whosePhone;

  /// No description provided for @theirPhone.
  ///
  /// In en, this message translates to:
  /// **'Their phone'**
  String get theirPhone;

  /// No description provided for @theirPhoneNote.
  ///
  /// In en, this message translates to:
  /// **'Protected, and locked with a PIN you set.'**
  String get theirPhoneNote;

  /// No description provided for @myPhone.
  ///
  /// In en, this message translates to:
  /// **'My phone'**
  String get myPhone;

  /// No description provided for @myPhoneNote.
  ///
  /// In en, this message translates to:
  /// **'Nothing is blocked here. You look after their phones from it.'**
  String get myPhoneNote;

  /// No description provided for @setPin.
  ///
  /// In en, this message translates to:
  /// **'Set a parent PIN'**
  String get setPin;

  /// No description provided for @setPinNote.
  ///
  /// In en, this message translates to:
  /// **'Needed to unblock things or remove Paladin.'**
  String get setPinNote;

  /// No description provided for @samePinAgain.
  ///
  /// In en, this message translates to:
  /// **'Enter the same PIN again'**
  String get samePinAgain;

  /// No description provided for @pinsDidntMatch.
  ///
  /// In en, this message translates to:
  /// **'The two PINs didn\'t match. Start again.'**
  String get pinsDidntMatch;

  /// No description provided for @parentPin.
  ///
  /// In en, this message translates to:
  /// **'Parent PIN'**
  String get parentPin;

  /// No description provided for @enterParentPin.
  ///
  /// In en, this message translates to:
  /// **'Enter the parent PIN to continue.'**
  String get enterParentPin;

  /// No description provided for @enterPin.
  ///
  /// In en, this message translates to:
  /// **'Enter a 4-digit PIN'**
  String get enterPin;

  /// No description provided for @pinWriteDown.
  ///
  /// In en, this message translates to:
  /// **'Write it down somewhere safe. Paladin can\'t reset it.'**
  String get pinWriteDown;

  /// No description provided for @stricterAtOnce.
  ///
  /// In en, this message translates to:
  /// **'Making it stricter always works at once.'**
  String get stricterAtOnce;

  /// No description provided for @whatToBlock.
  ///
  /// In en, this message translates to:
  /// **'What to block'**
  String get whatToBlock;

  /// No description provided for @protectApps.
  ///
  /// In en, this message translates to:
  /// **'Protect apps'**
  String get protectApps;

  /// No description provided for @pickApps.
  ///
  /// In en, this message translates to:
  /// **'Pick apps'**
  String get pickApps;

  /// No description provided for @pickOtherApps.
  ///
  /// In en, this message translates to:
  /// **'Pick other apps'**
  String get pickOtherApps;

  /// No description provided for @whatPaladinHides.
  ///
  /// In en, this message translates to:
  /// **'What Paladin hides'**
  String get whatPaladinHides;

  /// No description provided for @hidesBody.
  ///
  /// In en, this message translates to:
  /// **'These apps could go around the adult filter, so Paladin hides them. Uncheck one you need and it goes on your allowed list.'**
  String get hidesBody;

  /// No description provided for @hidesBrowser.
  ///
  /// In en, this message translates to:
  /// **'A browser Paladin can\'t set up'**
  String get hidesBrowser;

  /// No description provided for @hidesVpn.
  ///
  /// In en, this message translates to:
  /// **'A VPN app'**
  String get hidesVpn;

  /// No description provided for @hidesLater.
  ///
  /// In en, this message translates to:
  /// **'Later, allowing one of these waits the time lock.'**
  String get hidesLater;

  /// No description provided for @hidesLaterChild.
  ///
  /// In en, this message translates to:
  /// **'Later, allowing one of these needs the PIN.'**
  String get hidesLaterChild;

  /// No description provided for @yourBrowser.
  ///
  /// In en, this message translates to:
  /// **'Your browser'**
  String get yourBrowser;

  /// No description provided for @browserBody.
  ///
  /// In en, this message translates to:
  /// **'Pick the browser that opens links. Paladin sets these up, so the adult filter can\'t be skipped in them.'**
  String get browserBody;

  /// No description provided for @browserBodyStandard.
  ///
  /// In en, this message translates to:
  /// **'Pick the browser that opens links in Android\'s settings. Keep its own secure DNS off, so the adult filter works in it.'**
  String get browserBodyStandard;

  /// No description provided for @noBrowserHere.
  ///
  /// In en, this message translates to:
  /// **'None of the browsers Paladin sets up is on this phone: Quetta, Chrome, Brave, Vivaldi, Kiwi or Cromite. After setup, you can allow one from Apps.'**
  String get noBrowserHere;

  /// No description provided for @chooseInAndroid.
  ///
  /// In en, this message translates to:
  /// **'Choose in Android'**
  String get chooseInAndroid;

  /// No description provided for @readyTitle.
  ///
  /// In en, this message translates to:
  /// **'Ready when you are'**
  String get readyTitle;

  /// No description provided for @readyBody.
  ///
  /// In en, this message translates to:
  /// **'You can change all of this later in Rules and More.'**
  String get readyBody;

  /// No description provided for @readyBodyChild.
  ///
  /// In en, this message translates to:
  /// **'Next, pair it with your phone: More, then Pair with a parent\'s phone.'**
  String get readyBodyChild;

  /// No description provided for @looserChanges.
  ///
  /// In en, this message translates to:
  /// **'Less strict changes'**
  String get looserChanges;

  /// No description provided for @needPin.
  ///
  /// In en, this message translates to:
  /// **'Need the parent PIN'**
  String get needPin;

  /// No description provided for @turnPaladinOn.
  ///
  /// In en, this message translates to:
  /// **'Turn Paladin on'**
  String get turnPaladinOn;

  /// No description provided for @pairIntro.
  ///
  /// In en, this message translates to:
  /// **'Both phones on the same Wi-Fi.'**
  String get pairIntro;

  /// No description provided for @addChildTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a child\'s phone'**
  String get addChildTitle;

  /// No description provided for @addChildStep1.
  ///
  /// In en, this message translates to:
  /// **'1. On their phone, set up Paladin and pick For others, then Their phone.'**
  String get addChildStep1;

  /// No description provided for @addChildStep2.
  ///
  /// In en, this message translates to:
  /// **'2. On that phone, open More and tap Pair with a parent\'s phone.'**
  String get addChildStep2;

  /// No description provided for @addChildStep3.
  ///
  /// In en, this message translates to:
  /// **'3. Tap it below and type the code it shows.'**
  String get addChildStep3;

  /// No description provided for @addOwnTitle.
  ///
  /// In en, this message translates to:
  /// **'Add another phone of yours'**
  String get addOwnTitle;

  /// No description provided for @addOwnBody.
  ///
  /// In en, this message translates to:
  /// **'Both phones will share the same rules.'**
  String get addOwnBody;

  /// No description provided for @addOwnWaits.
  ///
  /// In en, this message translates to:
  /// **'Pairing waits {time} first. Ask on both phones; pairing opens by itself when it\'s ready.'**
  String addOwnWaits(String time);

  /// No description provided for @addOwnAsk.
  ///
  /// In en, this message translates to:
  /// **'Ask on both phones, then tap Do it in Pending.'**
  String get addOwnAsk;

  /// No description provided for @addOwnOpen.
  ///
  /// In en, this message translates to:
  /// **'Show a code on one phone, then type it on the other.'**
  String get addOwnOpen;

  /// No description provided for @parentPairBody.
  ///
  /// In en, this message translates to:
  /// **'On the parent\'s phone, tap Add a child\'s phone, then type this code.'**
  String get parentPairBody;

  /// No description provided for @pairWithName.
  ///
  /// In en, this message translates to:
  /// **'Pair with {name}'**
  String pairWithName(String name);

  /// No description provided for @codeHint.
  ///
  /// In en, this message translates to:
  /// **'The 6-digit code it shows'**
  String get codeHint;

  /// No description provided for @pairing.
  ///
  /// In en, this message translates to:
  /// **'Pairing…'**
  String get pairing;

  /// No description provided for @phonesShowing.
  ///
  /// In en, this message translates to:
  /// **'Phones showing a code'**
  String get phonesShowing;

  /// No description provided for @looking.
  ///
  /// In en, this message translates to:
  /// **'Looking…'**
  String get looking;

  /// No description provided for @showCode.
  ///
  /// In en, this message translates to:
  /// **'Show a code'**
  String get showCode;

  /// No description provided for @newCode.
  ///
  /// In en, this message translates to:
  /// **'New code'**
  String get newCode;

  /// No description provided for @askPairOwn.
  ///
  /// In en, this message translates to:
  /// **'Ask to pair my own phone'**
  String get askPairOwn;

  /// No description provided for @notPairedAnyMore.
  ///
  /// In en, this message translates to:
  /// **'This phone isn\'t paired with this one any more.'**
  String get notPairedAnyMore;

  /// No description provided for @managesThisPhone.
  ///
  /// In en, this message translates to:
  /// **'Manages this phone'**
  String get managesThisPhone;

  /// No description provided for @changeReaches.
  ///
  /// In en, this message translates to:
  /// **'A change on either reaches the other over Wi-Fi.'**
  String get changeReaches;

  /// No description provided for @blockAnAppTitle.
  ///
  /// In en, this message translates to:
  /// **'Block an app'**
  String get blockAnAppTitle;

  /// No description provided for @blockSiteTitle.
  ///
  /// In en, this message translates to:
  /// **'Block a site'**
  String get blockSiteTitle;

  /// No description provided for @blockAnAppFor.
  ///
  /// In en, this message translates to:
  /// **'Block an app for {who}'**
  String blockAnAppFor(String who);

  /// No description provided for @blockSiteFor.
  ///
  /// In en, this message translates to:
  /// **'Block a site for {who}'**
  String blockSiteFor(String who);

  /// No description provided for @appHint.
  ///
  /// In en, this message translates to:
  /// **'App name, like Snapchat'**
  String get appHint;

  /// No description provided for @pickAnApp.
  ///
  /// In en, this message translates to:
  /// **'Pick an app'**
  String get pickAnApp;

  /// No description provided for @unblockingWaits.
  ///
  /// In en, this message translates to:
  /// **'Unblocking waits'**
  String get unblockingWaits;

  /// No description provided for @ruleNoteLock.
  ///
  /// In en, this message translates to:
  /// **'Unblocking waits your time lock. A pause lifts it too.'**
  String get ruleNoteLock;

  /// No description provided for @ruleNoteKept.
  ///
  /// In en, this message translates to:
  /// **'Stays on even while Paladin is paused. Only unblocking it, after its wait, lifts it.'**
  String get ruleNoteKept;

  /// No description provided for @onInPause.
  ///
  /// In en, this message translates to:
  /// **'Stays on in a pause'**
  String get onInPause;

  /// No description provided for @offInPause.
  ///
  /// In en, this message translates to:
  /// **'Off in a pause'**
  String get offInPause;

  /// No description provided for @searchApps.
  ///
  /// In en, this message translates to:
  /// **'Search apps'**
  String get searchApps;

  /// No description provided for @noApps.
  ///
  /// In en, this message translates to:
  /// **'No apps to pick.'**
  String get noApps;

  /// No description provided for @noAppMatch.
  ///
  /// In en, this message translates to:
  /// **'No app matches that.'**
  String get noAppMatch;

  /// No description provided for @searchOrType.
  ///
  /// In en, this message translates to:
  /// **'Search, or type a package name or Play link'**
  String get searchOrType;

  /// No description provided for @typedApp.
  ///
  /// In en, this message translates to:
  /// **'Use {pkg}'**
  String typedApp(String pkg);

  /// No description provided for @searchOrWord.
  ///
  /// In en, this message translates to:
  /// **'Search apps or type a word'**
  String get searchOrWord;

  /// No description provided for @anyAppWith.
  ///
  /// In en, this message translates to:
  /// **'Any app with \"{word}\" in its name'**
  String anyAppWith(String word);

  /// No description provided for @unitInstant.
  ///
  /// In en, this message translates to:
  /// **'instant'**
  String get unitInstant;

  /// No description provided for @unitMinutes.
  ///
  /// In en, this message translates to:
  /// **'minutes'**
  String get unitMinutes;

  /// No description provided for @unitHours.
  ///
  /// In en, this message translates to:
  /// **'hours'**
  String get unitHours;

  /// No description provided for @unitDays.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get unitDays;

  /// No description provided for @instant.
  ///
  /// In en, this message translates to:
  /// **'Instant'**
  String get instant;

  /// No description provided for @minutes.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 minute} other{{n} minutes}}'**
  String minutes(int n);

  /// No description provided for @hours.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 hour} other{{n} hours}}'**
  String hours(int n);

  /// No description provided for @days.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 day} other{{n} days}}'**
  String days(int n);

  /// No description provided for @weeks.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 week} other{{n} weeks}}'**
  String weeks(int n);

  /// No description provided for @minShort.
  ///
  /// In en, this message translates to:
  /// **'{n} min'**
  String minShort(int n);

  /// No description provided for @twoParts.
  ///
  /// In en, this message translates to:
  /// **'{a} {b}'**
  String twoParts(String a, String b);

  /// No description provided for @inTime.
  ///
  /// In en, this message translates to:
  /// **'in {time}'**
  String inTime(String time);

  /// No description provided for @now.
  ///
  /// In en, this message translates to:
  /// **'now'**
  String get now;

  /// No description provided for @notSynced.
  ///
  /// In en, this message translates to:
  /// **'Not synced since Paladin started'**
  String get notSynced;

  /// No description provided for @syncedNow.
  ///
  /// In en, this message translates to:
  /// **'Synced just now'**
  String get syncedNow;

  /// No description provided for @syncedAgo.
  ///
  /// In en, this message translates to:
  /// **'Synced {time} ago'**
  String syncedAgo(String time);

  /// No description provided for @notHeard.
  ///
  /// In en, this message translates to:
  /// **'Not heard from yet'**
  String get notHeard;

  /// No description provided for @heardNow.
  ///
  /// In en, this message translates to:
  /// **'Heard from just now'**
  String get heardNow;

  /// No description provided for @heardAgo.
  ///
  /// In en, this message translates to:
  /// **'Heard from {time} ago'**
  String heardAgo(String time);

  /// No description provided for @reqUnblock.
  ///
  /// In en, this message translates to:
  /// **'Unblock {name}'**
  String reqUnblock(String name);

  /// No description provided for @reqRule.
  ///
  /// In en, this message translates to:
  /// **'{name} rule: {wait}'**
  String reqRule(String name, String wait);

  /// No description provided for @reqReadNote.
  ///
  /// In en, this message translates to:
  /// **'Read note: {title}'**
  String reqReadNote(String title);

  /// No description provided for @reqTimeLock.
  ///
  /// In en, this message translates to:
  /// **'Time lock: {time}'**
  String reqTimeLock(String time);

  /// No description provided for @reqRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove Paladin'**
  String get reqRemove;

  /// No description provided for @reqPair.
  ///
  /// In en, this message translates to:
  /// **'Pair another phone of yours'**
  String get reqPair;

  /// No description provided for @reqPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get reqPause;

  /// No description provided for @reqStopBlockingNew.
  ///
  /// In en, this message translates to:
  /// **'Stop blocking new apps'**
  String get reqStopBlockingNew;

  /// No description provided for @reqStopProtecting.
  ///
  /// In en, this message translates to:
  /// **'Stop protecting {name}'**
  String reqStopProtecting(String name);

  /// No description provided for @reqSiteFilterOff.
  ///
  /// In en, this message translates to:
  /// **'Site filter off'**
  String get reqSiteFilterOff;

  /// No description provided for @reqSiteFilterOn.
  ///
  /// In en, this message translates to:
  /// **'Site filter on'**
  String get reqSiteFilterOn;

  /// No description provided for @reqAllowList.
  ///
  /// In en, this message translates to:
  /// **'Add {name} to allowed apps'**
  String reqAllowList(String name);

  /// No description provided for @reqDns.
  ///
  /// In en, this message translates to:
  /// **'DNS filter: {host}'**
  String reqDns(String host);

  /// No description provided for @helpBlocksTitle.
  ///
  /// In en, this message translates to:
  /// **'What Paladin blocks'**
  String get helpBlocksTitle;

  /// No description provided for @helpBlocksBody.
  ///
  /// In en, this message translates to:
  /// **'Adult sites, on the whole phone, through a DNS that filters them. On Strong, also the sites you add in Rules, Google SafeSearch in your browsers, and the apps you block.'**
  String get helpBlocksBody;

  /// No description provided for @helpLockBody.
  ///
  /// In en, this message translates to:
  /// **'Anything that makes Paladin less strict waits the time lock: unblocking, switching something off, pausing. Making it stricter works at once. Change the time lock in Rules.'**
  String get helpLockBody;

  /// No description provided for @helpPendingBody.
  ///
  /// In en, this message translates to:
  /// **'Everything that\'s waiting is listed there with the time left. Cancel anything before it happens. When its time comes, it happens by itself and you get a notification.'**
  String get helpPendingBody;

  /// No description provided for @helpPauseTitle.
  ///
  /// In en, this message translates to:
  /// **'Pause and remove'**
  String get helpPauseTitle;

  /// No description provided for @helpPauseBody.
  ///
  /// In en, this message translates to:
  /// **'Pause Paladin in More. Once it\'s paused, Home shows Remove Paladin. Turning everything back on works at once.'**
  String get helpPauseBody;

  /// No description provided for @helpAppsBody.
  ///
  /// In en, this message translates to:
  /// **'Block new apps keeps new apps hidden until you unblock them. Protected apps can\'t be uninstalled or reset. Allowed apps are never blocked as new, and while the adult filter is on, VPN apps and some browsers need to be allowed. These need Strong.'**
  String get helpAppsBody;

  /// No description provided for @helpNotesBody.
  ///
  /// In en, this message translates to:
  /// **'Lock away something you don\'t want to reach on impulse, like a password. Reading it waits the time you picked. It stays on this phone only.'**
  String get helpNotesBody;

  /// No description provided for @helpFamilyBody.
  ///
  /// In en, this message translates to:
  /// **'Set up their phone with For others, then Their phone, and pick a PIN. Pair it with your phone from Other devices. Changes from your phone apply at once; on their phone, less strict changes need the PIN.'**
  String get helpFamilyBody;

  /// No description provided for @helpTierBody.
  ///
  /// In en, this message translates to:
  /// **'Standard is set up on the phone in a minute, and someone who knows how can get around it. Strong needs a computer once and is much harder to get around. More, then Standard or Strong, shows how to switch.'**
  String get helpTierBody;

  /// No description provided for @helpPrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your privacy'**
  String get helpPrivacyTitle;

  /// No description provided for @helpPrivacyBody.
  ///
  /// In en, this message translates to:
  /// **'Paladin never sees what you browse. The adult filter is a DNS service: like any DNS, it sees the names of the sites the phone opens, under its own privacy policy. Paired phones share rules over your Wi-Fi, and a child\'s phone lists its apps for its parents. Paladin has no account and no server.'**
  String get helpPrivacyBody;

  /// No description provided for @rOn.
  ///
  /// In en, this message translates to:
  /// **'Paladin is on.'**
  String get rOn;

  /// No description provided for @rPinDigits.
  ///
  /// In en, this message translates to:
  /// **'Choose a PIN of at least 4 digits.'**
  String get rPinDigits;

  /// No description provided for @rAlreadyProtected.
  ///
  /// In en, this message translates to:
  /// **'This phone is already protected.'**
  String get rAlreadyProtected;

  /// No description provided for @rPauseFirstStop.
  ///
  /// In en, this message translates to:
  /// **'Pause Paladin first. Once it\'s paused, this phone can stop protecting itself.'**
  String get rPauseFirstStop;

  /// No description provided for @rNotProtectedAnyMore.
  ///
  /// In en, this message translates to:
  /// **'This phone isn\'t protected any more. It still manages your children\'s phones.'**
  String get rNotProtectedAnyMore;

  /// No description provided for @rAllowed.
  ///
  /// In en, this message translates to:
  /// **'{name} is allowed.'**
  String rAllowed(String name);

  /// No description provided for @rAllowedSync.
  ///
  /// In en, this message translates to:
  /// **'{name} is allowed. It shows on that phone when the two sync.'**
  String rAllowedSync(String name);

  /// No description provided for @rNoLongerAllowed.
  ///
  /// In en, this message translates to:
  /// **'{name} is no longer allowed.'**
  String rNoLongerAllowed(String name);

  /// No description provided for @rParentPairsChildren.
  ///
  /// In en, this message translates to:
  /// **'A parent\'s phone pairs with children\'s phones only.'**
  String get rParentPairsChildren;

  /// No description provided for @rPairOpenHour.
  ///
  /// In en, this message translates to:
  /// **'Pairing is open for the next hour.'**
  String get rPairOpenHour;

  /// No description provided for @rPairOwnOpenHour.
  ///
  /// In en, this message translates to:
  /// **'Pairing your own phones is open for the next hour.'**
  String get rPairOwnOpenHour;

  /// No description provided for @rPairOwnOpenFor.
  ///
  /// In en, this message translates to:
  /// **'Pairing your own phones is open for {time}.'**
  String rPairOwnOpenFor(String time);

  /// No description provided for @rNeedsPin.
  ///
  /// In en, this message translates to:
  /// **'That needs the parent PIN.'**
  String get rNeedsPin;

  /// No description provided for @rWaitingHappens.
  ///
  /// In en, this message translates to:
  /// **'Waiting: this happens in {time}. You can cancel it until then.'**
  String rWaitingHappens(String time);

  /// No description provided for @rAlreadyWaitingNoReset.
  ///
  /// In en, this message translates to:
  /// **'Already waiting, in {time}. Asking again doesn\'t reset the clock.'**
  String rAlreadyWaitingNoReset(String time);

  /// No description provided for @rUnknownSetting.
  ///
  /// In en, this message translates to:
  /// **'Unknown setting.'**
  String get rUnknownSetting;

  /// No description provided for @rNothingToChange.
  ///
  /// In en, this message translates to:
  /// **'Nothing to change.'**
  String get rNothingToChange;

  /// No description provided for @rNewAppsBlocked.
  ///
  /// In en, this message translates to:
  /// **'New apps are blocked until you allow them.'**
  String get rNewAppsBlocked;

  /// No description provided for @rNewAppsNotBlocked.
  ///
  /// In en, this message translates to:
  /// **'New apps aren\'t blocked any more.'**
  String get rNewAppsNotBlocked;

  /// No description provided for @rProtected.
  ///
  /// In en, this message translates to:
  /// **'{name} is protected.'**
  String rProtected(String name);

  /// No description provided for @rNoLongerProtected.
  ///
  /// In en, this message translates to:
  /// **'{name} is no longer protected.'**
  String rNoLongerProtected(String name);

  /// No description provided for @rPauseFirstRemove.
  ///
  /// In en, this message translates to:
  /// **'Pause Paladin first. Once it\'s paused, you can remove it.'**
  String get rPauseFirstRemove;

  /// No description provided for @rLetGo.
  ///
  /// In en, this message translates to:
  /// **'Paladin stopped protecting this phone. You can uninstall it now.'**
  String get rLetGo;

  /// No description provided for @rLetGoNotes.
  ///
  /// In en, this message translates to:
  /// **'Paladin stopped protecting this phone. You can uninstall it now. Uninstalling deletes your locked notes, so open any you still need first.'**
  String get rLetGoNotes;

  /// No description provided for @rNeverUnblocks.
  ///
  /// In en, this message translates to:
  /// **'No. Your own rule says {name} never unblocks.'**
  String rNeverUnblocks(String name);

  /// No description provided for @rAppRulesHere.
  ///
  /// In en, this message translates to:
  /// **'On this phone\'s setup, app rules follow your other devices but can\'t block apps here.'**
  String get rAppRulesHere;

  /// No description provided for @rCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled.'**
  String get rCancelled;

  /// No description provided for @rNotYetIn.
  ///
  /// In en, this message translates to:
  /// **'Not yet: in {time}.'**
  String rNotYetIn(String time);

  /// No description provided for @rLapsed.
  ///
  /// In en, this message translates to:
  /// **'That request sat ready for over a day, so it lapsed. Ask again if you still want it.'**
  String get rLapsed;

  /// No description provided for @rDone.
  ///
  /// In en, this message translates to:
  /// **'Done.'**
  String get rDone;

  /// No description provided for @rNoSuchRequest.
  ///
  /// In en, this message translates to:
  /// **'No such request.'**
  String get rNoSuchRequest;

  /// No description provided for @rRuleWaitsLonger.
  ///
  /// In en, this message translates to:
  /// **'Not yet: your own rule for {name} makes it wait longer, in {time}.'**
  String rRuleWaitsLonger(String name, String time);

  /// No description provided for @rSharedRulesBroken.
  ///
  /// In en, this message translates to:
  /// **'Paladin\'s shared rules didn\'t open, so it uses its strictest settings until they do.'**
  String get rSharedRulesBroken;

  /// No description provided for @rGuardNotRunning.
  ///
  /// In en, this message translates to:
  /// **'Paladin\'s guard isn\'t running. It restarts by itself within 15 minutes, or when you reopen Paladin.'**
  String get rGuardNotRunning;

  /// No description provided for @rNewerPeer.
  ///
  /// In en, this message translates to:
  /// **'Another phone runs a newer Paladin. Update this one so they keep syncing.'**
  String get rNewerPeer;

  /// No description provided for @rStdProtectionOff.
  ///
  /// In en, this message translates to:
  /// **'Uninstall protection is off, so Paladin can be uninstalled at once.'**
  String get rStdProtectionOff;

  /// No description provided for @rNothingToResume.
  ///
  /// In en, this message translates to:
  /// **'Nothing to resume: Paladin is on.'**
  String get rNothingToResume;

  /// No description provided for @rBackOn.
  ///
  /// In en, this message translates to:
  /// **'Everything is back on.'**
  String get rBackOn;

  /// No description provided for @rRuleName.
  ///
  /// In en, this message translates to:
  /// **'A rule is for an app or a site, named with plain letters, digits, dots or dashes.'**
  String get rRuleName;

  /// No description provided for @rNoRule.
  ///
  /// In en, this message translates to:
  /// **'There\'s no rule for that.'**
  String get rNoRule;

  /// No description provided for @rRuleRemoved.
  ///
  /// In en, this message translates to:
  /// **'Your {name} rule is removed.'**
  String rRuleRemoved(String name);

  /// No description provided for @rRuleNowWaits.
  ///
  /// In en, this message translates to:
  /// **'{name} now waits {time} to unblock.'**
  String rRuleNowWaits(String name, String time);

  /// No description provided for @rRuleNever.
  ///
  /// In en, this message translates to:
  /// **'{name} now never unblocks.'**
  String rRuleNever(String name);

  /// No description provided for @rAlreadyWaitingApplies.
  ///
  /// In en, this message translates to:
  /// **'Already waiting, applies in {time}.'**
  String rAlreadyWaitingApplies(String time);

  /// No description provided for @rAlreadyWaitingLeft.
  ///
  /// In en, this message translates to:
  /// **'Already waiting, {time} left.'**
  String rAlreadyWaitingLeft(String time);

  /// No description provided for @rRemovingRuleWaits.
  ///
  /// In en, this message translates to:
  /// **'Removing your {name} rule waits {time}. You can cancel it in Pending.'**
  String rRemovingRuleWaits(String name, String time);

  /// No description provided for @rThatWaits.
  ///
  /// In en, this message translates to:
  /// **'That waits {time}. You can cancel it in Pending.'**
  String rThatWaits(String time);

  /// No description provided for @rSettingNow.
  ///
  /// In en, this message translates to:
  /// **'{setting} is now {value}.'**
  String rSettingNow(String setting, String value);

  /// No description provided for @rSettingAlready.
  ///
  /// In en, this message translates to:
  /// **'{setting} is already {value}.'**
  String rSettingAlready(String setting, String value);

  /// No description provided for @rSettingGoes.
  ///
  /// In en, this message translates to:
  /// **'{setting} goes from {from} to {to} in {time}, by itself. You can cancel it in Pending.'**
  String rSettingGoes(String setting, String from, String to, String time);

  /// No description provided for @rRuleAlready.
  ///
  /// In en, this message translates to:
  /// **'That rule is already {wait}.'**
  String rRuleAlready(String wait);

  /// No description provided for @rShorteningRuleWaits.
  ///
  /// In en, this message translates to:
  /// **'Shortening your {name} rule to {wait} waits {time}. Cancel it in Pending.'**
  String rShorteningRuleWaits(String name, String wait, String time);

  /// No description provided for @rCancelledWhat.
  ///
  /// In en, this message translates to:
  /// **'Cancelled: {what}.'**
  String rCancelledWhat(String what);

  /// No description provided for @rAlreadyPaused.
  ///
  /// In en, this message translates to:
  /// **'Already paused.'**
  String get rAlreadyPaused;

  /// No description provided for @rPausedNow.
  ///
  /// In en, this message translates to:
  /// **'Paused: everything is off until resumed.'**
  String get rPausedNow;

  /// No description provided for @rAlreadyWaitingReady.
  ///
  /// In en, this message translates to:
  /// **'Already waiting, ready in {time}.'**
  String rAlreadyWaitingReady(String time);

  /// No description provided for @rPauseWaiting.
  ///
  /// In en, this message translates to:
  /// **'Pause is waiting, ready in {time}. It starts by itself and tells you.'**
  String rPauseWaiting(String time);

  /// No description provided for @rNotYetReady.
  ///
  /// In en, this message translates to:
  /// **'Not yet. Ready in {time}.'**
  String rNotYetReady(String time);

  /// No description provided for @rAppliesByItself.
  ///
  /// In en, this message translates to:
  /// **'That one applies by itself.'**
  String get rAppliesByItself;

  /// No description provided for @rUpdateBoth.
  ///
  /// In en, this message translates to:
  /// **'Update Paladin on both phones, then pair them again.'**
  String get rUpdateBoth;

  /// No description provided for @rBothChild.
  ///
  /// In en, this message translates to:
  /// **'Both phones are set up for a child. Pair each one with a parent\'s phone instead.'**
  String get rBothChild;

  /// No description provided for @rPairOwnWaits.
  ///
  /// In en, this message translates to:
  /// **'Pairing two of your own phones waits the time lock. On each phone, tap Ask to pair my own phone, then pair once both are ready.'**
  String get rPairOwnWaits;

  /// No description provided for @rPairedShareWith.
  ///
  /// In en, this message translates to:
  /// **'Paired with {name}. The two phones now share their rules.'**
  String rPairedShareWith(String name);

  /// No description provided for @rPairedShare.
  ///
  /// In en, this message translates to:
  /// **'Paired. The two phones now share their rules.'**
  String get rPairedShare;

  /// No description provided for @rPairedManagedBy.
  ///
  /// In en, this message translates to:
  /// **'Paired. {name} can now manage this phone\'s rules.'**
  String rPairedManagedBy(String name);

  /// No description provided for @rPairedYouManage.
  ///
  /// In en, this message translates to:
  /// **'Paired. You now manage {name} from this phone.'**
  String rPairedYouManage(String name);

  /// No description provided for @rCodeNoMatch.
  ///
  /// In en, this message translates to:
  /// **'That code didn\'t match. Check it and try again.'**
  String get rCodeNoMatch;

  /// No description provided for @rPairFailed.
  ///
  /// In en, this message translates to:
  /// **'That didn\'t work. Try pairing again.'**
  String get rPairFailed;

  /// No description provided for @rUpdateOther.
  ///
  /// In en, this message translates to:
  /// **'Update Paladin on the other phone, then pair them again.'**
  String get rUpdateOther;

  /// No description provided for @rCoreNotOpen.
  ///
  /// In en, this message translates to:
  /// **'Paladin\'s core isn\'t open.'**
  String get rCoreNotOpen;

  /// No description provided for @rNoLongerManages.
  ///
  /// In en, this message translates to:
  /// **'This phone doesn\'t manage that phone any more.'**
  String get rNoLongerManages;

  /// No description provided for @rSharedNoAnswer.
  ///
  /// In en, this message translates to:
  /// **'Paladin\'s shared rules didn\'t answer. Nothing was changed.'**
  String get rSharedNoAnswer;

  /// No description provided for @rStoppedSyncing.
  ///
  /// In en, this message translates to:
  /// **'This device stopped syncing. Its rules stay as they are.'**
  String get rStoppedSyncing;

  /// No description provided for @rNoteNeedsText.
  ///
  /// In en, this message translates to:
  /// **'A note needs some text.'**
  String get rNoteNeedsText;

  /// No description provided for @rNoteTooLong.
  ///
  /// In en, this message translates to:
  /// **'A note holds 4000 characters at most.'**
  String get rNoteTooLong;

  /// No description provided for @rKeystore.
  ///
  /// In en, this message translates to:
  /// **'The phone\'s keystore didn\'t answer, so nothing was locked. Try again in a moment.'**
  String get rKeystore;

  /// No description provided for @rLockCheck.
  ///
  /// In en, this message translates to:
  /// **'Locking didn\'t check out, so nothing was locked. Try again.'**
  String get rLockCheck;

  /// No description provided for @rNoteLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked. Reading it waits {time} from when you ask.'**
  String rNoteLocked(String time);

  /// No description provided for @rNoteOpenNow.
  ///
  /// In en, this message translates to:
  /// **'It\'s open now.'**
  String get rNoteOpenNow;

  /// No description provided for @rNoteAsked.
  ///
  /// In en, this message translates to:
  /// **'Asked. It opens when the wait is over. You can cancel it in Pending.'**
  String get rNoteAsked;

  /// No description provided for @rNoteIsLocked.
  ///
  /// In en, this message translates to:
  /// **'The note is locked.'**
  String get rNoteIsLocked;

  /// No description provided for @rNoteKeyGone.
  ///
  /// In en, this message translates to:
  /// **'This note can\'t be read on this phone anymore: the key that locked it is gone. Use your paper copy, then delete this note.'**
  String get rNoteKeyGone;

  /// No description provided for @rRenamed.
  ///
  /// In en, this message translates to:
  /// **'Renamed.'**
  String get rRenamed;

  /// No description provided for @rNotPairedAnyMore.
  ///
  /// In en, this message translates to:
  /// **'That phone isn\'t paired with this one any more.'**
  String get rNotPairedAnyMore;

  /// No description provided for @rDidntWork.
  ///
  /// In en, this message translates to:
  /// **'That didn\'t work. Nothing was changed.'**
  String get rDidntWork;

  /// No description provided for @rUnmanaged.
  ///
  /// In en, this message translates to:
  /// **'This phone no longer manages it. Its rules stay as they are.'**
  String get rUnmanaged;

  /// No description provided for @rAlreadyDone.
  ///
  /// In en, this message translates to:
  /// **'Already done.'**
  String get rAlreadyDone;

  /// No description provided for @rWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong.'**
  String get rWentWrong;

  /// No description provided for @rBlockedAgain.
  ///
  /// In en, this message translates to:
  /// **'{name} is blocked again.'**
  String rBlockedAgain(String name);

  /// No description provided for @rBlocked.
  ///
  /// In en, this message translates to:
  /// **'{name} is blocked.'**
  String rBlocked(String name);

  /// No description provided for @rListed.
  ///
  /// In en, this message translates to:
  /// **'{name} is on your allowed list.'**
  String rListed(String name);

  /// No description provided for @rUnlisted.
  ///
  /// In en, this message translates to:
  /// **'{name} is off your allowed list.'**
  String rUnlisted(String name);

  /// No description provided for @rDnsNow.
  ///
  /// In en, this message translates to:
  /// **'The DNS filter is {host} now.'**
  String rDnsNow(String host);

  /// No description provided for @rDnsNoFilter.
  ///
  /// In en, this message translates to:
  /// **'That DNS doesn\'t block adult sites, so it can\'t be the adult filter. Pick one from the list, or another DNS that blocks them.'**
  String get rDnsNoFilter;

  /// No description provided for @rDnsUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Paladin couldn\'t reach that DNS to check it. Check the name and the connection, then try again.'**
  String get rDnsUnreachable;

  /// No description provided for @rBrowserSet.
  ///
  /// In en, this message translates to:
  /// **'{name} opens links now.'**
  String rBrowserSet(String name);

  /// No description provided for @rNotDns.
  ///
  /// In en, this message translates to:
  /// **'That isn\'t a DNS address. It looks like dns.example.com.'**
  String get rNotDns;

  /// No description provided for @rDnsNotYet.
  ///
  /// In en, this message translates to:
  /// **'Private DNS isn\'t on {host} yet, so adult sites aren\'t filtered. Paladin keeps trying; if this stays, check the address in Rules.'**
  String rDnsNotYet(String host);

  /// No description provided for @rStdDnsUnset.
  ///
  /// In en, this message translates to:
  /// **'Private DNS isn\'t set to {host}, so adult sites aren\'t filtered. Set it in Android\'s settings.'**
  String rStdDnsUnset(String host);

  /// No description provided for @rGuardOff.
  ///
  /// In en, this message translates to:
  /// **'Paladin\'s guard is off in Android\'s accessibility settings, so Paladin can be switched off in Settings.'**
  String get rGuardOff;

  /// No description provided for @rAlreadySetUp.
  ///
  /// In en, this message translates to:
  /// **'Paladin is already set up.'**
  String get rAlreadySetUp;

  /// No description provided for @rOnlySelf.
  ///
  /// In en, this message translates to:
  /// **'Only a phone set up for yourself can do that.'**
  String get rOnlySelf;

  /// No description provided for @rPinChanged.
  ///
  /// In en, this message translates to:
  /// **'The parent PIN is changed.'**
  String get rPinChanged;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['ar', 'en', 'es', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
