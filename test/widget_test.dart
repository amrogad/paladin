import 'package:flutter_test/flutter_test.dart';
import 'package:paladin/main.dart';

void main() {
  test('wait text reads in days and hours', () {
    final now = DateTime.now().millisecondsSinceEpoch;
    expect(whenText(now - 1000), 'now');
    expect(whenText(now + const Duration(days: 7, minutes: 1).inMilliseconds), startsWith('in 7d'));
    expect(whenText(now + const Duration(hours: 23, minutes: 30).inMilliseconds), startsWith('in 23h'));
  });
}
