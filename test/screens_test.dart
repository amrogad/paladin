// Renders every screen in both themes to build/shots/*.png, so the look can be checked against the design
// without installing the app. Run: flutter test test/screens_test.dart --update-goldens --tags shots
@Tags(['shots'])
library;

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paladin/l10n/words.dart';
import 'package:paladin/platform/models.dart';
import 'package:paladin/screens/help.dart';
import 'package:paladin/screens/home.dart';
import 'package:paladin/screens/pair.dart';
import 'package:paladin/screens/phone.dart';
import 'package:paladin/screens/tier.dart';
import 'package:paladin/screens/tour.dart';
import 'package:paladin/widgets/widgets.dart';

Future<void> loadFont(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final f in files) {
    loader.addFont(Future.value(ByteData.sublistView(File(f).readAsBytesSync())));
  }
  await loader.load();
}

/// Set by a test that needs the paused Home.
var paused = false;

/// Set by a test that needs Paladin's guard switched off in Android's settings (Standard).
var filterOff = false;

/// Set by a test that needs Android's Private DNS not set to the filter (Standard).
var dnsMissing = false;

/// What the phone is for: self, child or parent.
var mode = 'self';

/// Strong (device owner) or, when false, Standard.
var strong = true;

/// Set by a test that needs a phone with no other devices paired.
var unpaired = false;

Map<String, Object?> fakeState() {
  final now = DateTime.now().millisecondsSinceEpoch;
  return {
    'owner': strong,
    'standard': {'shield': false, 'protection': true, 'released': false, 'dnsSet': !dnsMissing, 'dnsMissing': dnsMissing},
    'tourAtStart': false,
    'setupDone': true,
    'mode': mode,
    'on': !paused,
    'paused': paused,
    'shieldOff': filterOff,
    'problems': [
      if (dnsMissing) "Private DNS isn't set to $recommendedDns, so adult sites aren't filtered. Set it in Android's settings.",
      if (filterOff) "Paladin's guard is off in Android's accessibility settings, so Paladin can be switched off in Settings.",
    ],
    'passUntil': 0,
    'rules': {'blockInstalls': true, 'dnsFilter': true, 'delayMinutes': 168 * 60, 'dnsHost': recommendedDns},
    'protected': [
      {'pkg': 'net.quetta.browser', 'label': 'Quetta'},
      {'pkg': 'org.cygnusx1.continuum', 'label': 'Continuum'},
    ],
    'blocked': [
      {'pkg': 'com.example.photo', 'label': 'Photo editor'},
      {'pkg': 'org.mozilla.firefox', 'label': 'Firefox', 'browser': true},
      {'pkg': 'com.example.vpn', 'label': 'Free VPN', 'vpn': true},
      {'pkg': 'com.snapchat.android', 'label': 'Snapchat', 'ruled': true},
    ],
    'allowList': [
      {'pkg': 'com.tailscale.ipn', 'label': 'Tailscale', 'installed': true},
      {'pkg': 'com.example.bank', 'label': 'com.example.bank', 'installed': false},
    ],
    'customRules': [
      {'kind': 'app', 'name': 'com.zhiliaoapp.musically', 'hours': 720, 'label': 'TikTok'},
      {'kind': 'app', 'name': 'reddit', 'hours': 168},
      {'kind': 'app', 'name': 'snapchat', 'hours': 168},
      {'kind': 'site', 'name': 'example.com', 'hours': 100000},
    ],
    'requests': [
      {'id': '1', 'what': 'Unblock Instapay', 'ready': now - 1000, 'created': now - 90000000, 'auto': false},
      {'id': '2', 'what': 'a 2-hour time lock', 'ready': now + 76440000, 'created': now - 9960000, 'auto': true},
      {'id': 'h3a1', 'what': 'Remove the rule for the app snapchat', 'ready': now + 500000000, 'auto': true},
      {'id': 'note:2', 'what': 'Read the note "Wifi at work"', 'ready': now + 7200000, 'created': now - 3600000, 'auto': true},
    ],
    'notes': [
      {'id': 1, 'title': 'Signing key', 'hours': 168, 'state': 'sealed', 'until': 0},
      {'id': 2, 'title': 'Wifi at work', 'hours': 3, 'state': 'waiting', 'until': now + 7200000},
      {'id': 3, 'title': 'Old router', 'hours': 24, 'state': 'open', 'until': now + 80000000},
    ],
    'paired': true,
    'peers': 1,
    'devices': [
      if (mode == 'self' && !unpaired) {'id': 'a1', 'name': 'Galaxy Tab A9', 'label': null, 'role': 'self', 'ago': 120},
      if (mode == 'child') {'id': 'p1', 'name': 'Redmi Note 14 Pro', 'label': 'Dad', 'role': 'parent', 'ago': 300},
    ],
    'children': [
      if (mode != 'child' && !unpaired)
        {
          'group': 'g1',
          'id': 'c1',
          'name': 'Redmi 13C',
          'label': 'Omar',
          'role': 'child',
          'ago': 40,
          'paused': false,
          'siteFilter': true,
          'rules': [
            {'kind': 'app', 'name': 'tiktok', 'hours': 100000},
            {'kind': 'site', 'name': 'roblox.com', 'hours': 100000},
          ],
        },
    ],
  };
}

/// A child's phone managed from this one, as the Kotlin side describes it.
Map<String, Object?> kidState() => {
  'group': 'g1',
  'phone': {'id': 'c1', 'name': 'Redmi 13C', 'label': 'Omar', 'role': 'child', 'ago': 40},
  'heard': DateTime.now().millisecondsSinceEpoch - 300000,
  'apps': [
    {'pkg': 'com.example.roblox', 'label': 'Roblox'},
    {'pkg': 'com.example.youtube', 'label': 'YouTube'},
    {'pkg': 'com.example.whatsapp', 'label': 'WhatsApp'},
  ],
  'setupDone': true,
  'mode': 'managed',
  'owner': true,
  'problems': <String>[],
  'shieldOff': false,
  'on': true,
  'paused': false,
  'passUntil': 0,
  'paired': true,
  'peers': 1,
  'devices': <Object>[],
  'children': <Object>[],
  'pairOpen': false,
  'rules': {'blockInstalls': true, 'dnsFilter': true, 'delayMinutes': 0},
  'protected': [
    {'pkg': 'com.example.whatsapp', 'label': 'WhatsApp'},
  ],
  'allowList': <Object>[],
  'customRules': [
    {'kind': 'app', 'name': 'tiktok', 'hours': 100000},
    {'kind': 'site', 'name': 'roblox.com', 'hours': 100000},
  ],
  'blocked': [
    {'pkg': 'com.example.discord', 'label': 'Discord'},
  ],
  'notesBroken': false,
  'notes': <Object>[],
  'requests': <Object>[],
};

void main() {
  setUpAll(() async {
    const fonts = 'assets/fonts';
    await loadFont('Inter', ['$fonts/Inter-Regular.ttf', '$fonts/Inter-SemiBold.ttf']);
    final flutterRoot = File(Platform.resolvedExecutable).parent.parent.parent.parent.parent.parent.path;
    await loadFont('MaterialIcons', ['$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf']);
    // Inter has no Arabic letters. Phones fill them in from Android's own fonts; here Windows' Segoe UI does.
    await loadFont('Segoe UI', ['C:/Windows/Fonts/segoeui.ttf', 'C:/Windows/Fonts/segoeuib.ttf']);
  });

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('paladin'), (call) async {
      if (call.method == 'state') return (call.arguments as Map?)?['group'] == null ? fakeState() : kidState();
      if (call.method == 'apps') {
        return [
          for (final n in [
            'Calculator',
            'Camera',
            'Chrome',
            'Clock',
            'Contacts',
            'Drive',
            'Files',
            'Gmail',
            'Maps',
            'Messages',
            'Photos',
            'Play Store',
            'Settings',
            'Spotify',
            'Steam',
            'WhatsApp',
            'YouTube',
          ])
            {'pkg': 'com.example.${n.toLowerCase().replaceAll(' ', '')}', 'label': n},
        ];
      }
      if (call.method == 'bypassApps') {
        return [
          {'pkg': 'com.mi.globalbrowser', 'label': 'Mi Browser', 'vpn': false},
          {'pkg': 'com.tailscale.ipn', 'label': 'Tailscale', 'vpn': true},
        ];
      }
      if (call.method == 'browsers') {
        return {
          'apps': [
            {'pkg': 'com.android.chrome', 'label': 'Chrome'},
            {'pkg': 'net.quetta.browser', 'label': 'Quetta'},
          ],
          'current': 'net.quetta.browser',
        };
      }
      if (call.method == 'checkDns') return 'ok';
      if (call.method == 'noteText') return 'Tr0ub4dor&3-horse-battery';
      if (call.method == 'pairOffers') return '{"offers": [{"name": "Redmi 13C", "ip": "192.168.1.9", "port": 48763, "role": "child"}], "news": null}';
      if (call.method == 'pairShow') return '493027';
      return '';
    });
  });

  // A Redmi Note 14 Pro: 1220 x 2712 pixels at about 2.75 per point, with a status bar and the
  // gesture bar at the bottom, so anything the bars would cover shows up here.
  const dpr = 2.75;
  Future<void> shoot(
    WidgetTester tester,
    String name,
    Widget screen,
    Brightness b, {
    double height = 986,
    List<String> taps = const [],
    Locale locale = const Locale('en'),
  }) async {
    final theme = paladinTheme(b);
    tester.view.physicalSize = Size(443 * dpr, height * dpr);
    tester.view.devicePixelRatio = dpr;
    tester.view.padding = const FakeViewPadding(top: 32 * dpr, bottom: 24 * dpr);
    tester.view.viewPadding = const FakeViewPadding(top: 32 * dpr, bottom: 24 * dpr);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: theme.copyWith(textTheme: theme.textTheme.apply(fontFamilyFallback: const ['Segoe UI'])),
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: screen,
      ),
    );
    await tester.runAsync(() async {
      for (final e in find.byType(Image).evaluate()) {
        await precacheImage((e.widget as Image).image, e);
      }
    });
    await tester.pumpAndSettle();
    for (final t in taps) {
      final target = t.startsWith('nav:')
          ? find.descendant(of: find.byType(NavigationBar), matching: find.text(t.substring(4)))
          : t.startsWith('tip:')
          ? find.byTooltip(t.substring(4)).first
          : find.text(t).first;
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pumpAndSettle();
    }
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('../build/shots/$name-${b.name}.png'));
  }

  for (final b in Brightness.values) {
    for (final (i, tab) in ['Home', 'Rules', 'Apps', 'Pending', 'More'].indexed) {
      testWidgets('home $tab ${b.name}', (tester) async {
        await shoot(tester, 'home-${i + 1}-${tab.toLowerCase()}', const Home(), b, taps: i == 0 ? [] : ['nav:$tab']);
      });
    }

    for (final (i, label) in ['hello', 'waiting', 'mind', 'children'].indexed) {
      testWidgets('intro $label ${b.name}', (tester) async {
        await shoot(tester, 'tour-0${'abcd'[i]}-$label', Tour(owner: true, onDone: () {}), b, taps: List.filled(i, 'Next'));
      });
    }

    for (final (i, label) in ['who', 'guard', 'block', 'dns', 'hides', 'browser', 'ready'].indexed) {
      testWidgets('tour $label ${b.name}', (tester) async {
        await shoot(
          tester,
          'tour-${i + 1}-$label',
          Tour(owner: true, onDone: () {}),
          b,
          taps: ['Skip', 'For me', 'Continue', 'Continue', 'Continue', 'Continue', 'Continue'].take(i + 1).toList(),
        );
      });
    }

    testWidgets('tour whose phone ${b.name}', (tester) async {
      await shoot(tester, 'tour-1b-whose', Tour(owner: true, onDone: () {}), b, taps: ['Skip', 'For others']);
    });

    testWidgets('tour hides one unchecked ${b.name}', (tester) async {
      await shoot(
        tester,
        'tour-7b-ready-allowed',
        Tour(owner: true, onDone: () {}),
        b,
        taps: ['Skip', 'For me', 'Continue', 'Continue', 'Continue', 'Tailscale', 'Continue', 'Chrome', 'Continue'],
      );
    });

    testWidgets('tour dns typed ${b.name}', (tester) async {
      await shoot(tester, 'tour-4b-dns-own', Tour(owner: true, onDone: () {}), b, taps: ['Skip', 'For me', 'Continue', 'Continue', 'Type your own']);
    });

    for (final (i, label) in ['choose', 'dns', 'guard', 'protection'].indexed) {
      testWidgets('standard $label ${b.name}', (tester) async {
        await shoot(
          tester,
          'standard-${i + 1}-$label',
          Tour(owner: false, onDone: () {}),
          b,
          height: 1100,
          taps: ['Skip', 'For me', 'Standard', 'Not now', 'Not now'].take(i + 2).toList(),
        );
      });
    }

    testWidgets('standard dns missing ${b.name}', (tester) async {
      strong = false;
      dnsMissing = true;
      addTearDown(() {
        strong = true;
        dnsMissing = false;
      });
      await shoot(tester, 'standard-home-0-dns-missing', const Home(), b);
    });

    testWidgets('standard dns help ${b.name}', (tester) async {
      strong = false;
      dnsMissing = true;
      addTearDown(() {
        strong = true;
        dnsMissing = false;
      });
      await shoot(tester, 'standard-home-0b-dns-help', const Home(), b, taps: ['Set Private DNS']);
    });

    testWidgets('dns sheet ${b.name}', (tester) async {
      await shoot(tester, 'home-2g-dns-sheet', const Home(), b, taps: ['nav:Rules', 'DNS filter']);
    });

    testWidgets('allow picker ${b.name}', (tester) async {
      await shoot(tester, 'home-3f-allow-picker', const Home(), b, height: 1500, taps: ['nav:Apps', '+  Allow an app']);
    });

    for (final (i, tab) in ['Home', 'Rules', 'Pending', 'More'].indexed) {
      testWidgets('standard home $tab ${b.name}', (tester) async {
        strong = false;
        addTearDown(() => strong = true);
        await shoot(tester, 'standard-home-${i + 1}-${tab.toLowerCase()}', const Home(), b, height: 1200, taps: i == 0 ? [] : ['nav:$tab']);
      });
    }

    testWidgets('tier standard ${b.name}', (tester) async {
      strong = false;
      addTearDown(() => strong = true);
      await shoot(tester, 'more-tier-standard', const TierScreen(), b, height: 1300);
    });

    testWidgets('tier strong ${b.name}', (tester) async {
      await shoot(tester, 'more-tier-strong', const TierScreen(), b);
    });

    testWidgets('help ${b.name}', (tester) async {
      await shoot(tester, 'more-help', const HelpScreen(), b, height: 1700);
    });

    testWidgets('guard off ${b.name}', (tester) async {
      strong = false;
      filterOff = true;
      addTearDown(() {
        strong = true;
        filterOff = false;
      });
      await shoot(tester, 'home-1d-guard-off', const Home(), b);
    });

    testWidgets('guard sheet ${b.name}', (tester) async {
      strong = false;
      filterOff = true;
      addTearDown(() {
        strong = true;
        filterOff = false;
      });
      await shoot(tester, 'home-1e-guard-sheet', const Home(), b, taps: ["Turn on Paladin's guard"]);
    });

    testWidgets('rule sheet ${b.name}', (tester) async {
      await shoot(tester, 'home-3b-rule-sheet', const Home(), b, taps: ['nav:Rules', '+  Block a site']);
    });

    testWidgets('app rule sheet ${b.name}', (tester) async {
      await shoot(tester, 'home-3e-block-app-sheet', const Home(), b, taps: ['nav:Apps', '+  Block an app']);
    });

    testWidgets('rules tab tall ${b.name}', (tester) async {
      await shoot(tester, 'home-2c-rules-tall', const Home(), b, height: 1200, taps: ['nav:Rules']);
    });

    testWidgets('rules tall ${b.name}', (tester) async {
      await shoot(tester, 'home-5b-more-notes', const Home(), b, height: 1400, taps: ['nav:More']);
    });

    testWidgets('apps tall ${b.name}', (tester) async {
      await shoot(tester, 'home-3c-apps-rules', const Home(), b, height: 1200, taps: ['nav:Apps']);
    });

    testWidgets('note sheet ${b.name}', (tester) async {
      await shoot(tester, 'home-2d-note-sheet', const Home(), b, taps: ['nav:More', '+  Lock a note']);
    });

    testWidgets('app picker ${b.name}', (tester) async {
      await shoot(tester, 'home-3d-app-picker', const Home(), b, taps: ['nav:Apps', '+  Protect an app']);
    });

    testWidgets('unpaired ${b.name}', (tester) async {
      unpaired = true;
      addTearDown(() => unpaired = false);
      await shoot(tester, 'home-1f-unpaired', const Home(), b);
    });

    testWidgets('unpaired more ${b.name}', (tester) async {
      unpaired = true;
      addTearDown(() => unpaired = false);
      await shoot(tester, 'home-5c-more-unpaired', const Home(), b, taps: ['nav:More']);
    });

    testWidgets('unpaired other devices ${b.name}', (tester) async {
      unpaired = true;
      addTearDown(() => unpaired = false);
      await shoot(tester, 'home-5d-other-devices', const Home(), b, taps: ['nav:More', 'Other devices']);
    });

    testWidgets('paused ${b.name}', (tester) async {
      paused = true;
      addTearDown(() => paused = false);
      await shoot(tester, 'home-1b-paused', const Home(), b);
    });

    testWidgets('remove dialog ${b.name}', (tester) async {
      paused = true;
      addTearDown(() => paused = false);
      await shoot(tester, 'home-1c-remove-dialog', const Home(), b, taps: ['Remove Paladin']);
    });

    testWidgets('note shown ${b.name}', (tester) async {
      await shoot(tester, 'home-2e-note-shown', const Home(), b, taps: ['nav:More', 'Show']);
    });

    testWidgets('note delete ${b.name}', (tester) async {
      await shoot(tester, 'home-2f-note-delete', const Home(), b, taps: ['nav:More', 'tip:Delete note']);
    });

    testWidgets('pair a child ${b.name}', (tester) async {
      await shoot(tester, 'pair-1-add-child', const PairScreen(), b);
    });

    testWidgets('own phone waits ${b.name}', (tester) async {
      await shoot(tester, 'pair-3-own-wait', const PairScreen(purpose: 'own', delayMinutes: 24 * 60), b);
    });

    testWidgets('own phone open ${b.name}', (tester) async {
      await shoot(tester, 'pair-4-own-open', const PairScreen(purpose: 'own', pairOpen: true), b, taps: ['Show a code']);
    });

    testWidgets('parent home ${b.name}', (tester) async {
      mode = 'parent';
      addTearDown(() => mode = 'self');
      await shoot(tester, 'parent-1-home', const Home(), b);
    });

    testWidgets('other devices ${b.name}', (tester) async {
      await shoot(tester, 'parent-0-other-devices', const Home(), b, taps: ['Other devices']);
    });

    for (final (i, tab) in ['Home', 'Rules', 'Apps', 'More'].indexed) {
      testWidgets('child $tab ${b.name}', (tester) async {
        await shoot(tester, 'parent-2${'abcd'[i]}-child-${tab.toLowerCase()}', const Home(group: 'g1'), b, height: 1200, taps: i == 0 ? [] : ['nav:$tab']);
      });
    }

    testWidgets('block for child ${b.name}', (tester) async {
      await shoot(tester, 'parent-3-block-sheet', const Home(group: 'g1'), b, taps: ['nav:Apps', '+  Block an app']);
    });

    testWidgets('child pairs with a parent ${b.name}', (tester) async {
      mode = 'child';
      addTearDown(() => mode = 'self');
      await shoot(tester, 'child-2-pair-parent', const PairScreen(purpose: 'parent'), b);
    });

    testWidgets('own phone ${b.name}', (tester) async {
      await shoot(tester, 'pair-2-own-phone', const PhoneScreen(id: 'a1'), b);
    });

    if (b == Brightness.light) {
      for (final lang in ['ar', 'es', 'fr']) {
        for (final (i, tab) in ['Home', 'Rules', 'Apps', 'Pending', 'More'].indexed) {
          testWidgets('$lang home $tab', (tester) async {
            final l = lookupAppLocalizations(Locale(lang));
            final label = [l.navHome, l.navRules, l.navApps, l.navPending, l.navMore][i];
            await shoot(
              tester,
              '$lang-home-${i + 1}-${tab.toLowerCase()}',
              const Home(),
              b,
              height: 1200,
              taps: i == 0 ? [] : ['nav:$label'],
              locale: Locale(lang),
            );
          });
        }
      }

      testWidgets('ar tour', (tester) async {
        await shoot(tester, 'ar-tour-0a-hello', Tour(owner: false, onDone: () {}), b, locale: const Locale('ar'));
      });

      testWidgets('ar tour waiting', (tester) async {
        final l = lookupAppLocalizations(const Locale('ar'));
        await shoot(
          tester,
          'ar-tour-0b-waiting',
          Tour(owner: false, onDone: () {}),
          b,
          taps: [l.next],
          locale: const Locale('ar'),
        );
      });

      testWidgets('ar standard dns', (tester) async {
        final l = lookupAppLocalizations(const Locale('ar'));
        await shoot(
          tester,
          'ar-standard-2-dns',
          Tour(owner: false, onDone: () {}),
          b,
          height: 1100,
          taps: [l.skip, l.forMe, l.standard],
          locale: const Locale('ar'),
        );
      });

      testWidgets('ar help', (tester) async {
        await shoot(tester, 'ar-more-help', const HelpScreen(), b, height: 1900, locale: const Locale('ar'));
      });

      testWidgets('ar rule sheet', (tester) async {
        final l = lookupAppLocalizations(const Locale('ar'));
        await shoot(tester, 'ar-home-3b-rule-sheet', const Home(), b, taps: ['nav:${l.navRules}', l.blockSite], locale: const Locale('ar'));
      });

      testWidgets('ar pair', (tester) async {
        await shoot(tester, 'ar-pair', const PairScreen(), b, locale: const Locale('ar'));
      });

      testWidgets('ar child more', (tester) async {
        mode = 'child';
        addTearDown(() => mode = 'self');
        final l = lookupAppLocalizations(const Locale('ar'));
        await shoot(tester, 'ar-child-1-more', const Home(), b, height: 1400, taps: ['nav:${l.navMore}'], locale: const Locale('ar'));
      });
    }

    testWidgets('child more ${b.name}', (tester) async {
      mode = 'child';
      addTearDown(() => mode = 'self');
      await shoot(tester, 'child-1-more', const Home(), b, height: 1400, taps: ['nav:More']);
    });

    testWidgets('child rule sheet ${b.name}', (tester) async {
      mode = 'child';
      addTearDown(() => mode = 'self');
      await shoot(tester, 'child-3-rule-sheet', const Home(), b, taps: ['nav:Rules', '+  Block a site']);
    });

    testWidgets('length sheet ${b.name}', (tester) async {
      await shoot(tester, 'home-2b-length-sheet', const Home(), b, taps: ['nav:Rules', 'Less strict changes wait']);
    });

    testWidgets('pin ${b.name}', (tester) async {
      await shoot(tester, 'tour-2-pin', Tour(owner: true, onDone: () {}), b, taps: ['Skip', 'For others', 'Their phone', '1', '2']);
    });
  }
}
