import 'package:flutter_test/flutter_test.dart';
import 'package:mosque_clock/core/format.dart';
import 'package:mosque_clock/domain/sun_times.dart';

void main() {
  test('Dhaka sun times on 24 Dec 2026', () {
    final sun = SunTimes.of(DateTime(2026, 12, 24), 23.8103, 90.4125, const Duration(hours: 6));
    expect(sun.sunrise, closeTo(6 * 60 + 38, 2));
    expect(sun.noon, closeTo(11 * 60 + 58, 2));
    expect(sun.sunset, closeTo(17 * 60 + 18, 2));
  });

  test('formats time and Hijri date', () {
    expect(clock12(795), '1:15');
    expect(localDigits('1:15', 'bn'), '১:১৫');
    expect(toHijri(DateTime(2026, 12, 24)), (14, 7, 1448));
  });
}
