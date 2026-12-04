import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paladin/platform/models.dart';
import 'package:paladin/widgets/widgets.dart';

void main() {
  test('wait text reads in days, hours and minutes', () {
    final now = DateTime.now().millisecondsSinceEpoch;
    expect(waitText(now - 1000), 'now');
    expect(waitText(now + const Duration(days: 7, minutes: 1).inMilliseconds), startsWith('in 7 days'));
    expect(waitText(now + const Duration(hours: 23, minutes: 30).inMilliseconds), startsWith('in 23 hours'));
    expect(waitText(now + const Duration(hours: 1).inMilliseconds), 'in 1 hour');
    expect(waitText(now + const Duration(minutes: 59, seconds: 30).inMilliseconds), 'in 1 hour');
  });

  test('pending changes get short titles', () {
    expect(requestTitle('Remove the rule for the app snapchat'), 'Unblock Snapchat');
    expect(requestTitle('remove the rule for the app Snapchat'), 'Unblock Snapchat');
    expect(requestTitle('Unblock InstaPay'), 'Unblock InstaPay');
    expect(requestTitle('the word casino never unblocks'), 'casino rule: never');
    expect(requestTitle('a 2-hour time lock'), 'Time lock: 2 hours');
    expect(requestTitle('passes of 120 minutes'), 'Pass length: 2 hours');
    expect(requestTitle('passes reset Saturday 08:00'), 'Passes reset: Saturday 08:00');
  });

  test('delays read as minutes, hours or days', () {
    expect(delayText(0), '0 minutes');
    expect(delayText(45), '45 minutes');
    expect(delayText(60), '1 hour');
    expect(delayText(24 * 60), '1 day');
    expect(delayText(72 * 60), '3 days');
    expect(lengthText(0, lockUnits), 'Instant');
    expect(lengthText(90, lockUnits), '90 minutes');
    expect(lengthText(120, lockUnits), '2 hours');
    expect(requestTitle('a time lock of 2 hours'), 'Time lock: 2 hours');
    expect(requestTitle('an instant time lock'), 'Time lock: instant');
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
    expect(ruleWait(168), '7 days');
    expect(ruleWait(24), '1 day');
    expect(ruleWait(36), '36 hours');
    expect(ruleWait(ruleNever), 'never');
  });

  testWidgets('the rule sheet hands back a clean site rule and its wait', (tester) async {
    (String, String)? got;
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: paladinTheme(Brightness.light),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async => got = await addRule(context, kinds: const ['site', 'word']),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('A site'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), ' https://www.Example.com/path ');
    await tester.tap(find.text('30 days'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Block'));
    await tester.pumpAndSettle();
    expect(got, ('site:example.com', '30d'));
    expect(find.text('Never'), findsNothing);
  });

  testWidgets('an empty name adds nothing', (tester) async {
    (String, String)? got;
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: paladinTheme(Brightness.light),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async => got = await addRule(context, kinds: const ['site', 'word']),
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
    expect(find.text('Block a site or word'), findsOneWidget);
    expect(got, isNull);
  });

  testWidgets('a word rule keeps the word as typed and takes no spaces', (tester) async {
    (String, String)? got;
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: paladinTheme(Brightness.light),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async => got = await addRule(context, kinds: const ['site', 'word']),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('A word'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'two words');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Block'));
    await tester.pumpAndSettle();
    expect(got, isNull);
    await tester.enterText(find.byType(TextField), ' Casino ');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Block'));
    await tester.pumpAndSettle();
    expect(got, ('word:casino', '7d'));
  });

  testWidgets('an app picked from the list blocks by its package, typing over it blocks by name', (tester) async {
    (String, String)? got;
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: paladinTheme(Brightness.light),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async => got = await addRule(context, kinds: const ['app'], apps: const [App('com.snapchat.android', 'Snapchat')]),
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
    expect(got, ('app:com.snapchat.android', '7d'));

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pick'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Snapchat'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Tik Tok');
    await tester.tap(find.text('Block'));
    await tester.pumpAndSettle();
    expect(got, ('app:tiktok', '7d'));
  });

  test('an app rule picked from the list reads by the app name', () {
    final r = Rule.from({'kind': 'app', 'name': 'com.snapchat.android', 'hours': 168, 'label': 'Snapchat'});
    expect(r.title, 'Snapchat');
    expect(Rule.from({'kind': 'app', 'name': 'tiktok', 'hours': 24}).title, 'Tiktok');
    expect(Rule.from({'kind': 'site', 'name': 'example.com', 'hours': 24}).title, 'example.com');
  });
}
