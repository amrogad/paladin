// Renders every screen in both themes to build/shots/*.png, so the look can be checked against the design
// without installing the app. Run: flutter test test/screens_test.dart --update-goldens --tags shots
@Tags(['shots'])
library;

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paladin/screens/home.dart';
import 'package:paladin/screens/tour.dart';
import 'package:paladin/widgets/widgets.dart';

Future<void> loadFont(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final f in files) {
    loader.addFont(Future.value(ByteData.sublistView(File(f).readAsBytesSync())));
  }
  await loader.load();
}

Map<String, Object?> fakeState() {
  final now = DateTime.now().millisecondsSinceEpoch;
  return {
    'owner': true,
    'setupDone': true,
    'mode': 'self',
    'on': true,
    'paused': false,
    'passUntil': 0,
    'passesLeft': 2,
    'rules': {'blockInstalls': true, 'dnsFilter': true, 'passesPerWeek': 4, 'passMinutes': 120, 'delayHours': 168, 'weekStart': 152},
    'protected': [
      {'pkg': 'net.quetta.browser', 'label': 'Quetta'},
      {'pkg': 'org.cygnusx1.continuum', 'label': 'Continuum'},
    ],
    'blocked': [
      {'pkg': 'com.example.photo', 'label': 'Photo editor'},
    ],
    'customRules': [
      {'kind': 'app', 'name': 'reddit', 'hours': 168},
      {'kind': 'app', 'name': 'snapchat', 'hours': 168, 'keep': true},
      {'kind': 'site', 'name': 'example.com', 'hours': 100000},
    ],
    'requests': [
      {'id': '1', 'what': 'Allow Instapay', 'ready': now - 1000, 'created': now - 90000000, 'auto': false},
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
  };
}

void main() {
  setUpAll(() async {
    const fonts = 'assets/fonts';
    await loadFont('Nunito', ['$fonts/Nunito-Regular.ttf', '$fonts/Nunito-SemiBold.ttf', '$fonts/Nunito-Bold.ttf', '$fonts/Nunito-ExtraBold.ttf']);
    final flutterRoot = File(Platform.resolvedExecutable).parent.parent.parent.parent.parent.parent.path;
    await loadFont('MaterialIcons', ['$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf']);
  });

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('paladin'), (call) async {
      if (call.method == 'state') return fakeState();
      return '';
    });
  });

  Future<void> shoot(WidgetTester tester, String name, Widget screen, Brightness b, {double height = 2400, List<String> taps = const []}) async {
    tester.view.physicalSize = Size(390 * 2, height * 2);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(debugShowCheckedModeBanner: false, theme: paladinTheme(b), home: screen));
    await tester.runAsync(() async {
      for (final e in find.byType(Image).evaluate()) {
        await precacheImage((e.widget as Image).image, e);
      }
    });
    await tester.pumpAndSettle();
    for (final t in taps) {
      await tester.tap(t.startsWith('nav:') ? find.descendant(of: find.byType(NavigationBar), matching: find.text(t.substring(4))) : find.text(t));
      await tester.pumpAndSettle();
    }
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('../build/shots/$name-${b.name}.png'));
  }

  for (final b in Brightness.values) {
    for (final (i, tab) in ['Home', 'Rules', 'Apps', 'Pending', 'More'].indexed) {
      testWidgets('home $tab ${b.name}', (tester) async {
        await shoot(tester, 'home-${i + 1}-${tab.toLowerCase()}', const Home(), b, height: 844, taps: i == 0 ? [] : ['nav:$tab']);
      });
    }

    for (final (i, label) in ['welcome', 'guard', 'block', 'ready'].indexed) {
      testWidgets('tour $label ${b.name}', (tester) async {
        await shoot(tester, 'tour-${i + 1}-$label', Tour(owner: true, onDone: () {}), b, height: 844, taps: ['Me', 'Continue', 'Continue'].take(i).toList());
      });
    }

    testWidgets('rule sheet ${b.name}', (tester) async {
      await shoot(tester, 'home-3b-rule-sheet', const Home(), b, height: 844, taps: ['nav:Apps', '+  Add a rule', 'A site']);
    });

    testWidgets('rules tall ${b.name}', (tester) async {
      await shoot(tester, 'home-2c-rules-notes', const Home(), b, height: 1900, taps: ['nav:Rules']);
    });

    testWidgets('apps tall ${b.name}', (tester) async {
      await shoot(tester, 'home-3c-apps-rules', const Home(), b, height: 1200, taps: ['nav:Apps']);
    });

    testWidgets('note sheet ${b.name}', (tester) async {
      await shoot(tester, 'home-2d-note-sheet', const Home(), b, height: 1900, taps: ['nav:Rules', '+  Seal a note']);
    });

    testWidgets('length sheet ${b.name}', (tester) async {
      await shoot(tester, 'home-2b-length-sheet', const Home(), b, height: 844, taps: ['nav:Rules', 'Length']);
    });

    testWidgets('pin ${b.name}', (tester) async {
      await shoot(tester, 'tour-2-pin', Tour(owner: true, onDone: () {}), b, height: 844, taps: ['My child', '1', '2']);
    });
  }
}
