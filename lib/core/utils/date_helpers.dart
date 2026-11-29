/// Strips the time, so two dates on the same day compare as equal.
DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// Safe day arithmetic (handles month ends and daylight saving).
DateTime addDays(DateTime d, int days) =>
    DateTime(d.year, d.month, d.day + days);

/// "2026-11-21", the form we store dates in.
String dateKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

DateTime parseDateKey(String key) => dateOnly(DateTime.parse(key));
