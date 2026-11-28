/// Date helpers, so the app does not need an extra package for two formats.
class Dates {
  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  /// For people: "7 Mar 2026".
  static String display(DateTime date) =>
      '${date.day} ${_months[date.month - 1]} ${date.year}';

  /// For people, with the time: "7 Mar 2026, 14:05" (local time).
  static String displayDateTime(DateTime date) {
    final d = date.toLocal();
    final hh = d.hour.toString().padLeft(2, '0');
    final mm = d.minute.toString().padLeft(2, '0');
    return '${display(d)}, $hh:$mm';
  }

  /// For the API: "2026-03-07", the format FastAPI expects for a `date`.
  static String toApi(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}
