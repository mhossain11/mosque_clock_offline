class Settings {
  Settings({
    this.name = 'কদমতলা জামে মস্‌জিদ',
    this.nameEn = 'Kadamtala Jame Masjid',
    this.notice = 'নামাজের সময় মোবাইল বন্ধ রাখুন',
    this.noticeEn = 'Keep your mobile off during salat',
    List<int>? jamaat,
    this.maghribAuto = false,
    this.maghribOffset = 7,
    this.lang = 'bn',
    this.hijriOffset = 0,
    this.countdownMinutes = 2,
    this.afterSunrise = 15,
    this.beforeNoon = 6,
    this.beforeSunset = 15,
    this.clockOffset = 0,
    this.latitude = 23.8103,
    this.longitude = 90.4125,
    this.quarterTurns = 0,
    this.pin = '1234',
  }) : jamaat = jamaat ?? [365, 795, 975, 1045, 1185, 810];

  String name, nameEn, notice, noticeEn, lang, pin;

  /// Minutes of the day: Fajr, Dhuhr, Asr, Maghrib, Isha, Jumuah.
  final List<int> jamaat;
  bool maghribAuto;
  int maghribOffset, hijriOffset, countdownMinutes;
  int afterSunrise, beforeNoon, beforeSunset;
  int clockOffset, quarterTurns;
  double latitude, longitude;

  Map<String, dynamic> toJson() => {
        'name': name,
        'nameEn': nameEn,
        'notice': notice,
        'noticeEn': noticeEn,
        'jamaat': jamaat,
        'maghribAuto': maghribAuto,
        'maghribOffset': maghribOffset,
        'lang': lang,
        'hijriOffset': hijriOffset,
        'countdownMinutes': countdownMinutes,
        'afterSunrise': afterSunrise,
        'beforeNoon': beforeNoon,
        'beforeSunset': beforeSunset,
        'clockOffset': clockOffset,
        'latitude': latitude,
        'longitude': longitude,
        'quarterTurns': quarterTurns,
        'pin': pin,
      };

  factory Settings.fromJson(Map<String, dynamic> j) {
    final d = Settings();
    return Settings(
      name: j['name'] ?? d.name,
      nameEn: j['nameEn'] ?? d.nameEn,
      notice: j['notice'] ?? d.notice,
      noticeEn: j['noticeEn'] ?? d.noticeEn,
      jamaat: (j['jamaat'] as List?)?.cast<int>().toList(),
      maghribAuto: j['maghribAuto'] ?? d.maghribAuto,
      maghribOffset: j['maghribOffset'] ?? d.maghribOffset,
      lang: j['lang'] ?? d.lang,
      hijriOffset: j['hijriOffset'] ?? d.hijriOffset,
      countdownMinutes: j['countdownMinutes'] ?? d.countdownMinutes,
      afterSunrise: j['afterSunrise'] ?? d.afterSunrise,
      beforeNoon: j['beforeNoon'] ?? d.beforeNoon,
      beforeSunset: j['beforeSunset'] ?? d.beforeSunset,
      clockOffset: j['clockOffset'] ?? d.clockOffset,
      latitude: (j['latitude'] as num?)?.toDouble() ?? d.latitude,
      longitude: (j['longitude'] as num?)?.toDouble() ?? d.longitude,
      quarterTurns: j['quarterTurns'] ?? d.quarterTurns,
      pin: j['pin'] ?? d.pin,
    );
  }
}
