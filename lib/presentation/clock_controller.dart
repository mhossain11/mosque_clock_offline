import 'dart:async';
import 'dart:convert';
import 'dart:ui';

import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/settings.dart';
import '../domain/sun_times.dart';

const prayerKeys = ['fajr', 'dhuhr', 'asr', 'maghrib', 'isha', 'jumuah'];

class ClockController extends GetxController {
  ClockController(this._prefs);

  static const _key = 'settings';
  final SharedPreferences _prefs;
  late Settings settings;
  DateTime now = DateTime.now();
  Timer? _timer;

  @override
  void onInit() {
    super.onInit();
    settings = _load();
    _tick();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  Settings _load() {
    final raw = _prefs.getString(_key);
    if (raw == null) return Settings();
    try {
      return Settings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return Settings();
    }
  }

  void _tick() {
    now = DateTime.now().add(Duration(minutes: settings.clockOffset));
    update();
  }

  Future<void> save(Settings next) async {
    settings = next;
    await _prefs.setString(_key, jsonEncode(next.toJson()));
    await Get.updateLocale(Locale(next.lang));
    _tick();
  }

  SunTimes get sun => SunTimes.of(
      now, settings.latitude, settings.longitude, now.timeZoneOffset);

  int jamaatOf(int index) => index == 3 && settings.maghribAuto
      ? sun.sunset + settings.maghribOffset
      : settings.jamaat[index];

  /// Prayer index and seconds left when a jamaat is about to start.
  (int, int)? get countdown {
    final seconds = now.hour * 3600 + now.minute * 60 + now.second;
    final friday = now.weekday == DateTime.friday;
    for (var i = 0; i < prayerKeys.length; i++) {
      // Jumuah replaces Dhuhr on Friday.
      if (i == (friday ? 1 : 5)) continue;
      final left = jamaatOf(i) * 60 - seconds;
      if (left > 0 && left <= settings.countdownMinutes * 60) return (i, left);
    }
    return null;
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }
}
