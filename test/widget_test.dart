import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paladin/l10n/words.dart';
import 'package:paladin/platform/models.dart';
import 'package:paladin/screens/dns.dart';
import 'package:paladin/screens/home.dart';
import 'package:paladin/screens/tour.dart';
import 'package:paladin/widgets/widgets.dart';

final en = lookupAppLocalizations(const Locale('en'));
final ar = lookupAppLocalizations(const Locale('ar'));
final es = lookupAppLocalizations(const Locale('es'));
final fr = lookupAppLocalizations(const Locale('fr'));

Widget app(Widget home, [Locale locale = const Locale('en')]) => MaterialApp(
  theme: paladinTheme(Brightness.light),
  locale: locale,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: home,
);

void main() {
  test('wait text reads in days, hours and minutes', () {
    final now = DateTime.now().millisecondsSinceEpoch;
    expect(waitText(en, now - 1000), 'now');
    expect(waitText(en, now + const Duration(days: 7, minutes: 1).inMilliseconds), startsWith('in 7 days'));
    expect(waitText(en, now + const Duration(hours: 23, minutes: 30).inMilliseconds), startsWith('in 23 hours'));
    expect(waitText(en, now + const Duration(hours: 1).inMilliseconds), 'in 1 hour');
    expect(waitText(en, now + const Duration(minutes: 59, seconds: 30).inMilliseconds), 'in 1 hour');
    expect(waitText(en, now + const Duration(hours: 2, minutes: 5).inMilliseconds), 'in 2 hours 5 min');
    expect(waitText(ar, now + const Duration(days: 2, hours: 3).inMilliseconds), startsWith('بعد يومان و3 ساعات'));
  });

  test('pending changes get short titles', () {
    expect(requestTitle(en, 'Remove the rule for the app snapchat'), 'Unblock Snapchat');
    expect(requestTitle(en, 'remove the rule for the app Snapchat'), 'Unblock Snapchat');
    expect(requestTitle(en, 'Unblock InstaPay'), 'Unblock InstaPay');
    expect(requestTitle(en, 'the site example.com never unblocks'), 'example.com rule: never');
    expect(requestTitle(en, 'Add Tailscale to your allowed list'), 'Add Tailscale to allowed apps');
    expect(requestTitle(fr, 'Use dns.example.com as the DNS filter'), 'Filtre DNS : dns.example.com');
    expect(requestTitle(en, 'the app reddit waits 7 days to unblock'), 'Reddit rule: 7 days');
    expect(requestTitle(en, 'Stop protecting Quetta'), 'Stop protecting Quetta');
    expect(requestTitle(es, 'Unblock InstaPay'), 'Desbloquear InstaPay');
    expect(requestTitle(fr, 'site filter off'), 'Filtre de sites désactivé');
    expect(requestTitle(ar, 'a time lock of 2 hours'), 'القفل الزمني: ساعتان');
  });

  test('delays read as minutes, hours or days', () {
    expect(delayText(en, 0), '0 minutes');
    expect(delayText(en, 45), '45 minutes');
    expect(delayText(en, 60), '1 hour');
    expect(delayText(en, 24 * 60), '1 day');
    expect(delayText(en, 72 * 60), '3 days');
    expect(lengthText(en, 0), 'Instant');
    expect(lengthText(en, 90), '90 minutes');
    expect(lengthText(en, 120), '2 hours');
    expect(requestTitle(en, 'a time lock of 2 hours'), 'Time lock: 2 hours');
    expect(requestTitle(en, 'an instant time lock'), 'Time lock: instant');
  });

  test('what the Android side says reads in the app language, and stays English when unknown', () {
    const reply = 'Waiting: this happens in 2 hours 30 min. You can cancel it until then.';
    expect(said(en, reply), reply);
    expect(said(es, reply), 'En espera: ocurrirá en 2 horas y 30 min. Puedes cancelarlo hasta entonces.');
    expect(said(fr, 'Snapchat is allowed.'), 'Snapchat est autorisée.');
    expect(said(ar, 'That needs the parent PIN.'), 'هذا يتطلب رمز PIN الخاص بالوالدين.');
    expect(said(es, 'Time lock is now 3 days.'), 'Bloqueo temporal: ahora 3 días.');
    expect(
      said(fr, "Your reddit rule is removed. On this phone's setup, app rules follow your other devices but can't block apps here."),
      startsWith('Ta règle pour reddit est retirée. Avec la configuration'),
    );
    expect(said(es, 'Pairing waits the time lock. That needs the parent PIN.'), 'Eso necesita el PIN parental.');
    expect(said(ar, 'Something new the app has not heard of.'), 'Something new the app has not heard of.');
  });

  test('replies about the parent PIN, blocking, removing and pairing read in every language', () {
    expect(said(es, 'The parent PIN is changed.'), 'El PIN parental se cambió.');
    expect(said(ar, 'Snapchat is blocked.'), 'محظور: Snapchat.');
    expect(said(fr, 'Snapchat is blocked again.'), fr.rBlockedAgain('Snapchat'));
    expect(said(es, 'Paladin stopped protecting this phone. You can uninstall it now.'), 'Paladin dejó de proteger este teléfono. Ya puedes desinstalarlo.');
    expect(requestTitle(fr, 'Pair another phone of yours'), fr.reqPair);
  });

  test('replies about the allowed list and the DNS filter read in every language', () {
    expect(said(es, 'Tailscale is on your allowed list.'), 'Tailscale está en tus apps permitidas.');
    expect(said(fr, 'Tailscale is off your allowed list.'), fr.rUnlisted('Tailscale'));
    expect(said(ar, 'The DNS filter is dns.example.com now.'), ar.rDnsNow('dns.example.com'));
    expect(said(es, "That isn't a DNS address. It looks like dns.example.com."), es.rNotDns);
    expect(
      said(fr, "Private DNS isn't on dns.example.com yet, so adult sites aren't filtered. Paladin keeps trying; if this stays, check the address in Rules."),
      fr.rDnsNotYet('dns.example.com'),
    );
    expect(
      said(ar, "Private DNS isn't set to dns.example.com, so adult sites aren't filtered. Set it in Android's settings."),
      ar.rStdDnsUnset('dns.example.com'),
    );
    expect(said(es, "Paladin's guard is off in Android's accessibility settings, so Paladin can be switched off in Settings."), es.rGuardOff);
  });

  test('a DNS filter address is a host name, like Android takes it', () {
    expect(validDns(recommendedDns), isTrue);
    expect(validDns('dns.example.com'), isTrue);
    expect(validDns('example'), isFalse);
    expect(validDns('1.1.1.1'), isFalse);
    expect(validDns('dns.example.com.'), isFalse);
    expect(validDns('https://dns.example.com'), isFalse);
    expect(validDns('DNS.example.com'), isFalse);
  });

  test('an app to allow can be typed by its package name or pasted as a Play link', () {
    expect(packageFrom(' com.tailscale.ipn '), 'com.tailscale.ipn');
    expect(packageFrom('https://play.google.com/store/apps/details?id=com.tailscale.ipn&hl=en'), 'com.tailscale.ipn');
    expect(packageFrom('Tailscale'), isNull);
    expect(packageFrom('https://play.google.com/store/apps/details'), isNull);
    expect(packageFrom('com.example.'), isNull);
  });

  test('every language has every message', () {
    for (final l in [ar, es, fr]) {
      expect(l.countingDown(3), isNotEmpty);
      expect(l.days(11), isNotEmpty);
    }
  });

  test('a child phone reads with its given name first', () {
    final k = ChildPhone.from({
      'group': 'g1',
      'id': 'c1',
      'name': 'Redmi 13C',
      'label': 'Omar',
      'role': 'child',
      'ago': null,
      'paused': true,
      'siteFilter': false,
      'rules': [
        {'kind': 'app', 'name': 'tiktok', 'hours': 100000},
      ],
    });
    expect(k.phone.title, 'Omar');
    expect(k.phone.name, 'Redmi 13C');
    expect(k.paused, isTrue);
    expect(k.siteFilter, isFalse);
    expect(k.rules.single.never, isTrue);
    expect(Device.from({'id': 'a', 'name': 'Pixel 8', 'label': null, 'ago': 30}).title, 'Pixel 8');
  });

  test('rule waits read as days, hours or never', () {
    expect(ruleWait(en, 168), '7 days');
    expect(ruleWait(en, 24), '1 day');
    expect(ruleWait(en, 36), '36 hours');
    expect(ruleWait(en, ruleNever), 'never');
  });

  testWidgets('the rule sheet hands back a clean site rule and its wait', (tester) async {
    (String, String, bool, String?)? got;
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      app(
        Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async => got = await addRule(context, kind: 'site'),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), ' https://www.Example.com/path ');
    await tester.tap(find.text('30 days'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Block'));
    await tester.pumpAndSettle();
    expect(got, ('site:example.com', '30d', true, null));
  });

  testWidgets('a rule on the time lock follows it and a pause lifts it', (tester) async {
    (String, String, bool, String?)? got;
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      app(
        Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async => got = await addRule(context, kind: 'site', lockMinutes: 12 * 60),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'example.com');
    expect(find.text('Stays on even while Paladin is paused. Only unblocking it, after its wait, lifts it.'), findsOneWidget);
    await tester.tap(find.text('Time lock'));
    await tester.pumpAndSettle();
    expect(find.text('Unblocking waits your time lock. A pause lifts it too.'), findsOneWidget);
    await tester.tap(find.text('Block'));
    await tester.pumpAndSettle();
    expect(got, ('site:example.com', '12', false, null));
    expect(find.text('Never'), findsNothing);
  });

  testWidgets('an empty name adds nothing', (tester) async {
    (String, String, bool, String?)? got;
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      app(
        Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async => got = await addRule(context, kind: 'site'),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Block'));
    await tester.pumpAndSettle();
    expect(find.text('Block a site'), findsOneWidget);
    expect(got, isNull);
  });

  testWidgets('an app picked from the list blocks by its package, typing over it blocks by name', (tester) async {
    (String, String, bool, String?)? got;
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      app(
        Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async => got = await addRule(context, kind: 'app', apps: const [App('com.snapchat.android', 'Snapchat')]),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Block an app'), findsOneWidget);
    expect(find.text('An app'), findsNothing);
    await tester.tap(find.text('Pick'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Snapchat'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextField, 'Snapchat'), findsOneWidget);
    await tester.tap(find.text('Block'));
    await tester.pumpAndSettle();
    expect(got, ('app:com.snapchat.android', '7d', true, null));

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pick'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Snapchat'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Tik Tok');
    await tester.tap(find.text('Block'));
    await tester.pumpAndSettle();
    expect(got, ('app:tiktok', '7d', true, 'Tik Tok'));
  });

  testWidgets("a typed name that is exactly a hidden app's name blocks that app", (tester) async {
    (String, String, bool, String?)? got;
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      app(
        Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async => got = await addRule(
                context,
                kind: 'app',
                apps: const [App('com.snapchat.android', 'Snapchat')],
                hidden: const [App('com.emeint.android.myservices', 'Ana Vodafone')],
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Ana Vodafone');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Block'));
    await tester.pumpAndSettle();
    expect(got, ('app:com.emeint.android.myservices', '7d', true, null));
  });

  testWidgets("on a child's phone a rule blocks for good, with no wait to pick", (tester) async {
    (String, String, bool, String?)? got;
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      app(
        Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async => got = await addRule(context, kind: 'site', noWait: true),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('7 days'), findsNothing);
    expect(find.text('30 days'), findsNothing);
    await tester.enterText(find.byType(TextField), 'example.com');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Block'));
    await tester.pumpAndSettle();
    expect(got, ('site:example.com', 'never', false, null));
  });

  testWidgets('the DNS picker hands back a safe filter, or a typed one once it is an address', (tester) async {
    final got = <String?>[];
    await tester.pumpWidget(
      app(
        Scaffold(
          body: SingleChildScrollView(
            child: DnsPicker(host: recommendedDns, onChanged: got.add),
          ),
        ),
      ),
    );
    expect(find.text(recommendedDns), findsOneWidget);
    expect(find.text('family.cloudflare-dns.com'), findsOneWidget);
    await tester.tap(find.text('CleanBrowsing Adult'));
    await tester.pumpAndSettle();
    expect(got.last, 'adult-filter-dns.cleanbrowsing.org');
    await tester.tap(find.text('Type your own'));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, isEmpty);
    expect(got.last, isNull);
    await tester.enterText(find.byType(TextField), 'dns');
    expect(got.last, isNull);
    await tester.enterText(find.byType(TextField), ' DNS.Example.com ');
    expect(got.last, 'dns.example.com');
    await tester.tap(find.text('Safe filters'));
    await tester.pumpAndSettle();
    expect(got.last, 'adult-filter-dns.cleanbrowsing.org');
  });

  testWidgets('the PIN pad says to write the PIN down only when choosing one', (tester) async {
    await tester.pumpWidget(app(PinPad(title: 'Parent PIN', note: '', onDone: (_) {})));
    expect(find.text(en.pinWriteDown), findsNothing);
    await tester.pumpWidget(app(PinPad(title: 'Choose a PIN', note: '', setting: true, onDone: (_) {})));
    expect(find.text(en.pinWriteDown), findsOneWidget);
  });

  group('the tabs fit the phone', () {
    Map<String, Object?> state({bool owner = true, String mode = 'self'}) => {
      'owner': owner,
      'setupDone': true,
      'mode': mode,
      'on': true,
      'standard': {'shield': true, 'protection': true},
      'rules': {'blockInstalls': false, 'dnsFilter': true, 'delayMinutes': 60},
      'protected': <Object>[],
      'blocked': <Object>[],
      'requests': <Object>[],
    };

    Future<List<String>> tabs(WidgetTester tester, Map<String, Object?> s) async {
      final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(const MethodChannel('paladin'), (call) async => call.method == 'state' ? s : '');
      addTearDown(() => messenger.setMockMethodCallHandler(const MethodChannel('paladin'), null));
      tester.view.physicalSize = const Size(390 * 3, 844 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(app(const Home()));
      await tester.pumpAndSettle();
      return [for (final d in tester.widgetList<NavigationDestination>(find.byType(NavigationDestination))) d.label];
    }

    testWidgets('Strong has every tab', (tester) async {
      expect(await tabs(tester, state()), ['Home', 'Rules', 'Apps', 'Pending', 'More']);
    });

    testWidgets("Standard has no Apps tab, since it can't hide or protect apps", (tester) async {
      expect(await tabs(tester, state(owner: false)), ['Home', 'Rules', 'Pending', 'More']);
    });

    testWidgets("a child's phone has no Pending tab, since less strict changes there need the PIN", (tester) async {
      expect(await tabs(tester, state(mode: 'child')), ['Home', 'Rules', 'Apps', 'More']);
    });
  });

  group('the setup', () {
    /// Runs the tour on a Strong phone, tapping [taps] in order, and hands back what it asked Android to set up.
    Future<Map<Object?, Object?>?> setup(WidgetTester tester, List<String> taps, {String? checkDns}) async {
      Map<Object?, Object?>? sent;
      final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(const MethodChannel('paladin'), (call) async {
        switch (call.method) {
          case 'bypassApps':
            return [
              {'pkg': 'com.mi.globalbrowser', 'label': 'Mi Browser', 'vpn': false},
              {'pkg': 'com.tailscale.ipn', 'label': 'Tailscale', 'vpn': true},
            ];
          case 'browsers':
            return {
              'apps': [
                {'pkg': 'com.android.chrome', 'label': 'Chrome'},
                {'pkg': 'net.quetta.browser', 'label': 'Quetta'},
              ],
              'current': null,
            };
          case 'checkDns':
            return checkDns ?? 'ok';
          case 'finishSetup':
            sent = call.arguments as Map<Object?, Object?>;
            return 'Paladin is on.';
        }
        return '';
      });
      addTearDown(() => messenger.setMockMethodCallHandler(const MethodChannel('paladin'), null));
      tester.view.physicalSize = const Size(600 * 3, 1000 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(app(Tour(key: UniqueKey(), owner: true, onDone: () {})));
      await tester.pumpAndSettle();
      for (final t in ['Skip', ...taps]) {
        final target = find.text(t).first;
        await tester.ensureVisible(target);
        await tester.pumpAndSettle();
        await tester.tap(target);
        await tester.pumpAndSettle();
      }
      return sent;
    }

    testWidgets("for others, on their phone, asks for a PIN; on the person's own phone it blocks nothing", (tester) async {
      await setup(tester, ['For others', 'Their phone']);
      expect(find.text(en.setPin), findsOneWidget);
      final sent = await setup(tester, ['For others', 'My phone']);
      expect(sent?['mode'], 'parent');
    });

    testWidgets('back from whose phone it is goes to the first question', (tester) async {
      await setup(tester, ['For others', 'Back']);
      expect(find.text(en.forMe), findsOneWidget);
      expect(find.text(en.theirPhone), findsNothing);
    });

    testWidgets('an app unchecked in the list is allowed, and the picked browser opens links', (tester) async {
      final sent = await setup(tester, ['For me', 'Continue', 'Continue', 'Continue', 'Tailscale', 'Continue', 'Chrome', 'Continue', 'Turn Paladin on']);
      expect(sent?['mode'], 'self');
      expect(sent?['allowApps'], ['com.tailscale.ipn']);
      expect(sent?['browser'], 'com.android.chrome');
    });

    testWidgets('with nothing unchecked nothing is allowed, and Quetta is suggested first', (tester) async {
      final sent = await setup(tester, ['For me', 'Continue', 'Continue', 'Continue', 'Continue', 'Continue', 'Turn Paladin on']);
      expect(sent?['allowApps'], isEmpty);
      expect(sent?['browser'], 'net.quetta.browser');
    });

    testWidgets("with the adult filter off there's no filter page and nothing to unhide", (tester) async {
      await setup(tester, ['For me', 'Continue']);
      await tester.tap(find.byType(PSwitch).last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text(en.yourBrowser), findsOneWidget);
    });

    testWidgets("a typed DNS that doesn't block adult sites keeps the setup on its page", (tester) async {
      const refused = "That DNS doesn't block adult sites, so it can't be the adult filter. Pick one from the list, or another DNS that blocks them.";
      await setup(tester, ['For me', 'Continue', 'Continue', 'Type your own'], checkDns: refused);
      await tester.enterText(find.byType(TextField), 'dns.google');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text(refused), findsOneWidget);
      expect(find.text(en.whatPaladinHides), findsNothing);
    });
  });

  test('an app rule picked from the list reads by the app name', () {
    final r = Rule.from({'kind': 'app', 'name': 'com.snapchat.android', 'hours': 168, 'label': 'Snapchat'});
    expect(r.title, 'Snapchat');
    expect(Rule.from({'kind': 'app', 'name': 'tiktok', 'hours': 24}).title, 'Tiktok');
    expect(Rule.from({'kind': 'site', 'name': 'example.com', 'hours': 24}).title, 'example.com');
  });
}
