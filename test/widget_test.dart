import 'package:flutter_test/flutter_test.dart';
import 'package:paladin/paladin.dart';

void main() {
  test('wait text reads in days, hours and minutes', () {
    final now = DateTime.now().millisecondsSinceEpoch;
    expect(waitText(now - 1000), 'now');
    expect(waitText(now + const Duration(days: 7, minutes: 1).inMilliseconds), startsWith('in 7d'));
    expect(waitText(now + const Duration(hours: 23, minutes: 30).inMilliseconds), startsWith('in 23h'));
  });

  test('delays read as hours or days', () {
    expect(delayText(1), '1 hour');
    expect(delayText(24), '24 hours');
    expect(delayText(72), '3 days');
    expect(delayText(168), '7 days');
  });
}
