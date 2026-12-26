const _bnDigits = '০১২৩৪৫৬৭৮৯';

String localDigits(String s, String lang) => lang == 'bn'
    ? s.replaceAllMapped(RegExp(r'\d'), (m) => _bnDigits[int.parse(m[0]!)])
    : s;

/// 12-hour "h:mm" from minutes of the day.
String clock12(int minutes, [String sep = ':']) {
  final m = minutes % 1440;
  final h = (m ~/ 60) % 12;
  return '${h == 0 ? 12 : h}$sep${(m % 60).toString().padLeft(2, '0')}';
}

const _weekdays = {
  'bn': ['সোমবার', 'মঙ্গলবার', 'বুধবার', 'বৃহস্পতিবার', 'শুক্রবার', 'শনিবার', 'রবিবার'],
  'en': ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'],
};
const _months = {
  'bn': ['জানুয়ারি', 'ফেব্রুয়ারি', 'মার্চ', 'এপ্রিল', 'মে', 'জুন', 'জুলাই', 'আগস্ট', 'সেপ্টেম্বর', 'অক্টোবর', 'নভেম্বর', 'ডিসেম্বর'],
  'en': ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'],
};
const _hijriMonths = {
  'bn': ['মহররম', 'সফর', 'রবিউল আউয়াল', 'রবিউস সানি', 'জমাদিউল আউয়াল', 'জমাদিউস সানি', 'রজব', 'শাবান', 'রমজান', 'শাওয়াল', 'জিলকদ', 'জিলহজ'],
  'en': ['Muharram', 'Safar', 'Rabi al-Awwal', 'Rabi al-Thani', 'Jumada al-Ula', 'Jumada al-Akhirah', 'Rajab', 'Shaban', 'Ramadan', 'Shawwal', 'Dhul Qadah', 'Dhul Hijjah'],
};

/// Tabular Islamic calendar; the committee can shift it by a few days.
(int, int, int) toHijri(DateTime date) {
  final jd = DateTime.utc(date.year, date.month, date.day)
          .difference(DateTime.utc(1970))
          .inDays +
      2440588;
  var l = jd - 1948440 + 10632;
  final n = (l - 1) ~/ 10631;
  l = l - 10631 * n + 354;
  final j = ((10985 - l) ~/ 5316) * ((50 * l) ~/ 17719) +
      (l ~/ 5670) * ((43 * l) ~/ 15238);
  l = l -
      ((30 - j) ~/ 15) * ((17719 * j) ~/ 50) -
      (j ~/ 16) * ((15238 * j) ~/ 43) +
      29;
  final month = (24 * l) ~/ 709;
  return (l - (709 * month) ~/ 24, month, 30 * n + j - 30);
}

String dateLine(DateTime now, int hijriOffset, String lang) {
  final (d, m, y) = toHijri(now.add(Duration(days: hijriOffset)));
  final g = '${_weekdays[lang]![now.weekday - 1]}, ${now.day} '
      '${_months[lang]![now.month - 1]} ${now.year}';
  return localDigits('$g · $d ${_hijriMonths[lang]![m - 1]} $y', lang);
}
