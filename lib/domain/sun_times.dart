import 'dart:math' as math;

/// Offline sunrise, solar noon and sunset (NOAA approximation).
class SunTimes {
  const SunTimes(this.sunrise, this.noon, this.sunset);

  /// Minutes of the local day.
  final int sunrise, noon, sunset;

  factory SunTimes.of(DateTime date, double lat, double lon, Duration utcOffset) {
    final day = DateTime.utc(date.year, date.month, date.day)
            .difference(DateTime.utc(date.year))
            .inDays +
        1;
    final g = 2 * math.pi / 365 * (day - 0.5);
    final eq = 229.18 *
        (0.000075 +
            0.001868 * math.cos(g) -
            0.032077 * math.sin(g) -
            0.014615 * math.cos(2 * g) -
            0.040849 * math.sin(2 * g));
    final dec = 0.006918 -
        0.399912 * math.cos(g) +
        0.070257 * math.sin(g) -
        0.006758 * math.cos(2 * g) +
        0.000907 * math.sin(2 * g) -
        0.002697 * math.cos(3 * g) +
        0.00148 * math.sin(3 * g);
    final la = lat * math.pi / 180;
    final cosH = math.cos(90.833 * math.pi / 180) / (math.cos(la) * math.cos(dec)) -
        math.tan(la) * math.tan(dec);
    final half = math.acos(cosH.clamp(-1.0, 1.0)) * 180 / math.pi * 4;
    final noon = 720 - 4 * lon - eq + utcOffset.inMinutes;
    return SunTimes((noon - half).round(), noon.round(), (noon + half).round());
  }
}
