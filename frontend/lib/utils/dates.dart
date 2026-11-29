import '../l10n/l10n.dart';

/// Date helpers, so the app does not need an extra package for a few
/// formats. Month and day names follow the language in use (NFR-13);
/// numbers stay as 0-9, which is how Urdu dates are usually written.
class Dates {
  static const _monthsEn = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  static const _monthsUr = [
    'جنوری',
    'فروری',
    'مارچ',
    'اپریل',
    'مئی',
    'جون',
    'جولائی',
    'اگست',
    'ستمبر',
    'اکتوبر',
    'نومبر',
    'دسمبر',
  ];
  static const _daysEn = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const _daysUr = [
    'پیر',
    'منگل',
    'بدھ',
    'جمعرات',
    'جمعہ',
    'ہفتہ',
    'اتوار',
  ];

  static String _month(int month) =>
      (L10n.isUrdu ? _monthsUr : _monthsEn)[month - 1];

  /// "Nov" / "نومبر" for the date tiles on appointment cards.
  static String shortMonth(DateTime date) => _month(date.toLocal().month);

  /// Full weekday name for 1 (Monday) to 7 (Sunday), in the language in use.
  static String weekdayName(int weekday) => L10n.isUrdu
      ? _daysUr[weekday - 1]
      : const [
          'Monday',
          'Tuesday',
          'Wednesday',
          'Thursday',
          'Friday',
          'Saturday',
          'Sunday',
        ][weekday - 1];

  /// "Mon" in English; Urdu day names are short already ("پیر").
  static String shortWeekdayName(int weekday) =>
      L10n.isUrdu ? _daysUr[weekday - 1] : _daysEn[weekday - 1];

  /// For people: "7 Mar 2026" / "7 مارچ 2026".
  static String display(DateTime date) =>
      '${date.day} ${_month(date.month)} ${date.year}';

  /// For people, with the time: "7 Mar 2026, 14:05" (local time).
  static String displayDateTime(DateTime date) {
    final d = date.toLocal();
    return '${display(d)}${L10n.isUrdu ? '،' : ','} ${time(d)}';
  }

  /// Just the time: "09:30" (local time).
  static String time(DateTime date) {
    final d = date.toLocal();
    return '${d.hour.toString().padLeft(2, '0')}:'
        '${d.minute.toString().padLeft(2, '0')}';
  }

  /// "Mon 30 Nov 2026" / "پیر 30 نومبر 2026" (local time).
  static String displayWithWeekday(DateTime date) {
    final d = date.toLocal();
    final day = (L10n.isUrdu ? _daysUr : _daysEn)[d.weekday - 1];
    return '$day ${display(d)}';
  }

  /// For the API: "2026-03-07", the format FastAPI expects for a `date`.
  static String toApi(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}
