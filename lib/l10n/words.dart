import 'package:flutter/widgets.dart';

import '../platform/models.dart';
import 'app_localizations.dart';

export 'app_localizations.dart';

extension Words on BuildContext {
  AppLocalizations get l => AppLocalizations.of(this);
}

/// A length of time in whole minutes: "5 minutes", "2 hours 5 min", "3 days 4 hours".
String spanText(AppLocalizations l, int mins) {
  final (d, h, m) = (mins ~/ 1440, mins ~/ 60 % 24, mins % 60);
  if (d > 0) return h > 0 ? l.twoParts(l.days(d), l.hours(h)) : l.days(d);
  if (mins >= 60) return m > 0 ? l.twoParts(l.hours(mins ~/ 60), l.minShort(m)) : l.hours(mins ~/ 60);
  return l.minutes(m);
}

/// How long until [readyMs], in whole minutes rounded up, so the last minute shows as "1 minute" and an hour
/// never as "60 min". Null once it's passed.
String? leftText(AppLocalizations l, int readyMs) {
  final left = Duration(milliseconds: readyMs - DateTime.now().millisecondsSinceEpoch);
  if (left.isNegative) return null;
  return spanText(l, (left.inSeconds + 59) ~/ 60);
}

/// "in 2 hours", or "now" once it's passed.
String waitText(AppLocalizations l, int readyMs) {
  final left = leftText(l, readyMs);
  return left == null ? l.now : l.inTime(left);
}

/// The time lock inside a sentence ("waits 2 hours"); an instant lock reads "0 minutes".
String delayText(AppLocalizations l, int minutes) => switch (minutes) {
  <= 0 => l.minutes(0),
  _ when minutes % 1440 == 0 => l.days(minutes ~/ 1440),
  _ when minutes % 60 == 0 => l.hours(minutes ~/ 60),
  _ => l.minutes(minutes),
};

/// "7 days", "36 hours", "never".
String ruleWait(AppLocalizations l, int hours) => switch (hours) {
  >= ruleNever => l.never,
  _ when hours % 24 == 0 => l.days(hours ~/ 24),
  _ => l.hours(hours),
};

String _ago(AppLocalizations l, int s) => switch (s) {
  < 3600 => l.minShort(s ~/ 60),
  < 86400 => l.hours(s ~/ 3600),
  _ => l.days(s ~/ 86400),
};

/// When another device last synced, from seconds ago.
String syncedText(AppLocalizations l, int? ago) => switch (ago) {
  null => l.notSynced,
  < 90 => l.syncedNow,
  _ => l.syncedAgo(_ago(l, ago)),
};

/// When a managed child's phone last reported, from its time in milliseconds.
String heardText(AppLocalizations l, int? ms) {
  if (ms == null) return l.notHeard;
  final s = (DateTime.now().millisecondsSinceEpoch - ms) ~/ 1000;
  return s < 90 ? l.heardNow : l.heardAgo(_ago(l, s));
}

String _target(String kind, String name) => kind == 'app' ? capitalized(name) : name;

/// A short title for a pending change: "Unblock Snapchat", "Time lock: 2 hours", "Snapchat rule: 7 days".
String requestTitle(AppLocalizations l, String what) {
  final w = what.trim();
  final low = w.toLowerCase();
  RegExpMatch? m = RegExp(r'^remove the rule for the (app|site|word) (\S+)$').firstMatch(low);
  if (m != null) return l.reqUnblock(_target(m[1]!, RegExp(r'(\S+)$').firstMatch(w)![1]!));
  m = RegExp(r'^unblock (.+)$').firstMatch(low);
  if (m != null) return l.reqUnblock(w.substring(8));
  m = RegExp(r'^the (app|site|word) (\S+) waits (.+) to unblock$').firstMatch(low);
  if (m != null) return l.reqRule(_target(m[1]!, m[2]!), _span(l, m[3]!));
  m = RegExp(r'^the (app|site|word) (\S+) never unblocks$').firstMatch(low);
  if (m != null) return l.reqRule(_target(m[1]!, m[2]!), l.never);
  m = RegExp(r'^read the note "(.+)"$').firstMatch(low);
  if (m != null) return l.reqReadNote(RegExp(r'"(.+)"$').firstMatch(w)![1]!);
  m = RegExp(r'^a time lock of (.+)$').firstMatch(low);
  if (m != null) return l.reqTimeLock(_span(l, m[1]!));
  if (low == 'an instant time lock') return l.reqTimeLock(l.unitInstant);
  m = RegExp(r'^stop protecting (.+)$').firstMatch(low);
  if (m != null) return l.reqStopProtecting(w.substring(16));
  m = RegExp(r'^add (.+) to your allowed list$').firstMatch(low);
  if (m != null) return l.reqAllowList(w.substring(4, w.length - ' to your allowed list'.length));
  m = RegExp(r'^use (\S+) as the dns filter$').firstMatch(low);
  if (m != null) return l.reqDns(m[1]!);
  return switch (low) {
    'remove paladin' => l.reqRemove,
    'pair another phone of yours' => l.reqPair,
    'pause' => l.reqPause,
    'stop blocking new apps' => l.reqStopBlockingNew,
    'site filter off' => l.reqSiteFilterOff,
    'site filter on' => l.reqSiteFilterOn,
    _ => capitalized(w),
  };
}

/// A length of time as the Android side writes it ("2 hours 30 min", "in 3 days", "now"), in this language.
String _span(AppLocalizations l, String en) {
  final t = en.trim();
  if (t == 'now') return l.now;
  if (t == 'instant') return l.unitInstant;
  if (t == 'never') return l.never;
  if (t == 'on') return l.on;
  if (t == 'off') return l.off;
  if (t.startsWith('in ')) return l.inTime(_span(l, t.substring(3)));
  final m = RegExp(r'^(\d+) (day|days|hour|hours|minute|minutes|min)(?: (\d+) (hour|hours|min))?$').firstMatch(t);
  if (m == null) return t;
  String unit(int n, String u) => switch (u) {
    'day' || 'days' => l.days(n),
    'hour' || 'hours' => l.hours(n),
    'min' => l.minShort(n),
    _ => l.minutes(n),
  };
  final first = unit(int.parse(m[1]!), m[2]!);
  return m[3] == null ? first : l.twoParts(first, unit(int.parse(m[3]!), m[4]!));
}

String _setting(AppLocalizations l, String en) => switch (en) {
  'Time lock' => l.timeLock,
  'Site filter' => l.siteFilter,
  'Block new apps' => l.blockNewApps,
  _ => en,
};

/// What the Android side answers is English; this says it in the app's language. A reply it doesn't know stays
/// in English, which is still right, just not translated.
String said(AppLocalizations l, String en) {
  if (l.localeName == 'en') return en;
  final t = en.trim();
  const appRulesHere = "On this phone's setup, app rules follow your other devices but can't block apps here.";
  if (t.endsWith(appRulesHere) && t.length > appRulesHere.length) {
    return '${said(l, t.substring(0, t.length - appRulesHere.length).trim())} ${l.rAppRulesHere}';
  }
  const pairWaits = 'Pairing waits the time lock. ';
  if (t.startsWith(pairWaits)) return said(l, t.substring(pairWaits.length));
  final fixed = <String, String>{
    'Paladin is on.': l.rOn,
    'Choose a PIN of at least 4 digits.': l.rPinDigits,
    'This phone is already protected.': l.rAlreadyProtected,
    "Pause Paladin first. Once it's paused, this phone can stop protecting itself.": l.rPauseFirstStop,
    "This phone isn't protected any more. It still manages your children's phones.": l.rNotProtectedAnyMore,
    "A parent's phone pairs with children's phones only.": l.rParentPairsChildren,
    'Pairing is open for the next hour.': l.rPairOpenHour,
    'Pairing your own phones is open for the next hour.': l.rPairOwnOpenHour,
    'That needs the parent PIN.': l.rNeedsPin,
    'Unknown setting.': l.rUnknownSetting,
    'Nothing to change.': l.rNothingToChange,
    'New apps are blocked until you allow them.': l.rNewAppsBlocked,
    "New apps aren't blocked any more.": l.rNewAppsNotBlocked,
    "Pause Paladin first. Once it's paused, you can remove it.": l.rPauseFirstRemove,
    'Paladin stopped protecting this phone. You can uninstall it now.': l.rLetGo,
    'Paladin stopped protecting this phone. You can uninstall it now. Uninstalling deletes your locked notes, so open any you still need first.': l.rLetGoNotes,
    'The parent PIN is changed.': l.rPinChanged,
    "On this phone's setup, app rules follow your other devices but can't block apps here.": l.rAppRulesHere,
    'Cancelled.': l.rCancelled,
    'That request sat ready for over a day, so it lapsed. Ask again if you still want it.': l.rLapsed,
    'Done.': l.rDone,
    'No such request.': l.rNoSuchRequest,
    "Paladin's shared rules didn't open, so it uses its strictest settings until they do.": l.rSharedRulesBroken,
    "Paladin's guard isn't running. It restarts by itself within 15 minutes, or when you reopen Paladin.": l.rGuardNotRunning,
    'Another phone runs a newer Paladin. Update this one so they keep syncing.': l.rNewerPeer,
    "Paladin's guard is off in Android's accessibility settings, so Paladin can be switched off in Settings.": l.rGuardOff,
    "That isn't a DNS address. It looks like dns.example.com.": l.rNotDns,
    "That DNS doesn't block adult sites, so it can't be the adult filter. Pick one from the list, or another DNS that blocks them.": l.rDnsNoFilter,
    "Paladin couldn't reach that DNS to check it. Check the name and the connection, then try again.": l.rDnsUnreachable,
    'Uninstall protection is off, so Paladin can be uninstalled at once.': l.rStdProtectionOff,
    'Nothing to resume: Paladin is on.': l.rNothingToResume,
    'Everything is back on.': l.rBackOn,
    'A rule is for an app or a site, named with plain letters, digits, dots or dashes.': l.rRuleName,
    "There's no rule for that.": l.rNoRule,
    "That's already blocked.": l.rAlreadyBlocked,
    'Already paused.': l.rAlreadyPaused,
    'Paused: everything is off until resumed.': l.rPausedNow,
    'That one applies by itself.': l.rAppliesByItself,
    'Update Paladin on both phones, then pair them again.': l.rUpdateBoth,
    "Both phones are set up for a child. Pair each one with a parent's phone instead.": l.rBothChild,
    'Pairing two of your own phones waits the time lock. On each phone, tap Ask to pair my own phone, then pair once both are ready.': l.rPairOwnWaits,
    'Paired. The two phones now share their rules.': l.rPairedShare,
    "That code didn't match. Check it and try again.": l.rCodeNoMatch,
    "That didn't work. Try pairing again.": l.rPairFailed,
    'Update Paladin on the other phone, then pair them again.': l.rUpdateOther,
    "Paladin's core isn't open.": l.rCoreNotOpen,
    "This phone doesn't manage that phone any more.": l.rNoLongerManages,
    "Paladin's shared rules didn't answer. Nothing was changed.": l.rSharedNoAnswer,
    'This device stopped syncing. Its rules stay as they are.': l.rStoppedSyncing,
    'A note needs some text.': l.rNoteNeedsText,
    'A note holds 4000 characters at most.': l.rNoteTooLong,
    "The phone's keystore didn't answer, so nothing was locked. Try again in a moment.": l.rKeystore,
    "Locking didn't check out, so nothing was locked. Try again.": l.rLockCheck,
    "It's open now.": l.rNoteOpenNow,
    'Asked. It opens when the wait is over. You can cancel it in Pending.': l.rNoteAsked,
    'The note is locked.': l.rNoteIsLocked,
    "This note can't be read on this phone anymore: the key that locked it is gone. Use your paper copy, then delete this note.": l.rNoteKeyGone,
    'Renamed.': l.rRenamed,
    "That phone isn't paired with this one any more.": l.rNotPairedAnyMore,
    "That didn't work. Nothing was changed.": l.rDidntWork,
    'This phone no longer manages it. Its rules stay as they are.': l.rUnmanaged,
    'Already done.': l.rAlreadyDone,
    'Something went wrong.': l.rWentWrong,
    'Paladin is already set up.': l.rAlreadySetUp,
    'Only a phone set up for yourself can do that.': l.rOnlySelf,
  };
  final hit = fixed[t];
  if (hit != null) return hit;
  final patterns = <(String, String Function(RegExpMatch))>[
    (r'^(.+) is allowed\. It shows on that phone when the two sync\.$', (m) => l.rAllowedSync(m[1]!)),
    (r'^(.+) is allowed\.$', (m) => l.rAllowed(m[1]!)),
    (r'^(.+) is no longer allowed\.$', (m) => l.rNoLongerAllowed(m[1]!)),
    (r'^(.+) is protected\.$', (m) => l.rProtected(m[1]!)),
    (r'^(.+) is no longer protected\.$', (m) => l.rNoLongerProtected(m[1]!)),
    (r'^(.+) is on your allowed list\.$', (m) => l.rListed(m[1]!)),
    (r'^(.+) is off your allowed list\.$', (m) => l.rUnlisted(m[1]!)),
    (r'^The DNS filter is (\S+) now\.$', (m) => l.rDnsNow(m[1]!)),
    (r'^(.+) opens links now\.$', (m) => l.rBrowserSet(m[1]!)),
    (
      r"^Private DNS isn't on (\S+) yet, so adult sites aren't filtered\. Paladin keeps trying; if this stays, check the address in Rules\.$",
      (m) => l.rDnsNotYet(m[1]!),
    ),
    (r"^Private DNS isn't set to (\S+), so adult sites aren't filtered\. Set it in Android's settings\.$", (m) => l.rStdDnsUnset(m[1]!)),
    (r'^(.+) is blocked again\.$', (m) => l.rBlockedAgain(m[1]!)),
    (r'^(.+) is blocked\.$', (m) => l.rBlocked(m[1]!)),
    (r'^Pairing your own phones is open for (.+)\.$', (m) => l.rPairOwnOpenFor(_span(l, m[1]!))),
    (r'^Waiting: this happens (?:in )?(.+)\. You can cancel it until then\.$', (m) => l.rWaitingHappens(_span(l, m[1]!))),
    (r"^Already waiting, (?:in )?(.+)\. Asking again doesn't reset the clock\.$", (m) => l.rAlreadyWaitingNoReset(_span(l, m[1]!))),
    (r'^No\. Your own rule says (.+) never unblocks\.$', (m) => l.rNeverUnblocks(m[1]!)),
    (r'^Not yet: your own rule for (.+) makes it wait longer, (?:in )?(.+)\.$', (m) => l.rRuleWaitsLonger(m[1]!, _span(l, m[2]!))),
    (r'^Not yet: (?:in )?(.+)\.$', (m) => l.rNotYetIn(_span(l, m[1]!))),
    (r'^Not yet\. Ready in (.+)\.$', (m) => l.rNotYetReady(_span(l, m[1]!))),
    (r'^Your (.+) rule is removed\.$', (m) => l.rRuleRemoved(m[1]!)),
    (r'^(.+) now never unblocks\.$', (m) => l.rRuleNever(m[1]!)),
    (r'^(.+) now waits (.+) to unblock\.$', (m) => l.rRuleNowWaits(m[1]!, _span(l, m[2]!))),
    (r'^That rule is already (.+)\.$', (m) => l.rRuleAlready(_span(l, m[1]!))),
    (r'^Already waiting, applies in (.+)\.$', (m) => l.rAlreadyWaitingApplies(_span(l, m[1]!))),
    (r'^Already waiting, (.+) left\.$', (m) => l.rAlreadyWaitingLeft(_span(l, m[1]!))),
    (r'^Already waiting, ready in (.+)\.$', (m) => l.rAlreadyWaitingReady(_span(l, m[1]!))),
    (r'^Removing your (.+) rule waits (.+)\. (?:You can cancel|Cancel) it in Pending\.$', (m) => l.rRemovingRuleWaits(m[1]!, _span(l, m[2]!))),
    (
      r'^Shortening your (.+) rule to (.+) waits (.+)\. (?:You can cancel|Cancel) it in Pending\.$',
      (m) => l.rShorteningRuleWaits(m[1]!, _span(l, m[2]!), _span(l, m[3]!)),
    ),
    (r'^That waits (.+)\. (?:You can cancel|Cancel) it in Pending\.$', (m) => l.rThatWaits(_span(l, m[1]!))),
    (r'^Pause is waiting, ready in (.+)\. (?:Then start it from Pending|It starts by itself)\.$', (m) => l.rPauseWaiting(_span(l, m[1]!))),
    (
      r'^(Time lock|Site filter|Block new apps) goes from (.+) to (.+) in (.+), by itself\. (?:You can cancel|Cancel) it in Pending\.$',
      (m) => l.rSettingGoes(_setting(l, m[1]!), _span(l, m[2]!), _span(l, m[3]!), _span(l, m[4]!)),
    ),
    (r'^(Time lock|Site filter|Block new apps) is now (.+)\.$', (m) => l.rSettingNow(_setting(l, m[1]!), _span(l, m[2]!))),
    (r'^(Time lock|Site filter|Block new apps) is already (.+)\.$', (m) => l.rSettingAlready(_setting(l, m[1]!), _span(l, m[2]!))),
    (r'^Cancelled: (.+)\.$', (m) => l.rCancelledWhat(requestTitle(l, m[1]!))),
    (r'^Paired with (.+)\. The two phones now share their rules\.$', (m) => l.rPairedShareWith(m[1]!)),
    (r"^Paired\. (.+) can now manage this phone's rules\.$", (m) => l.rPairedManagedBy(m[1]!)),
    (r'^Paired\. You now manage (.+) from this phone\.$', (m) => l.rPairedYouManage(m[1]!)),
    (r'^Locked\. Reading it waits (.+) from when you ask\.$', (m) => l.rNoteLocked(_span(l, m[1]!))),
  ];
  for (final (p, out) in patterns) {
    final m = RegExp(p).firstMatch(t);
    if (m != null) return out(m);
  }
  return en;
}
