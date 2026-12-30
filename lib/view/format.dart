String _two(int n) => n.toString().padLeft(2, '0');

/// 2026/12/21
String formatDate(DateTime date) =>
    '${date.year}/${_two(date.month)}/${_two(date.day)}';

/// "اليوم", "غدًا" or "أمس" when close to today, otherwise the date.
String formatDay(DateTime date, {DateTime? now}) {
  final today = now ?? DateTime.now();
  final days = DateTime(
    date.year,
    date.month,
    date.day,
  ).difference(DateTime(today.year, today.month, today.day)).inDays;
  return switch (days) {
    0 => 'اليوم',
    1 => 'غدًا',
    -1 => 'أمس',
    _ => formatDate(date),
  };
}

const _months = [
  'يناير',
  'فبراير',
  'مارس',
  'أبريل',
  'مايو',
  'يونيو',
  'يوليو',
  'أغسطس',
  'سبتمبر',
  'أكتوبر',
  'نوفمبر',
  'ديسمبر',
];

const _weekdays = [
  'الاثنين',
  'الثلاثاء',
  'الأربعاء',
  'الخميس',
  'الجمعة',
  'السبت',
  'الأحد',
];

/// الاثنين، 21 ديسمبر
String formatLongDate(DateTime date) =>
    '${_weekdays[date.weekday - 1]}، ${date.day} ${_months[date.month - 1]}';

/// 14:05
String formatTime(DateTime time) => '${_two(time.hour)}:${_two(time.minute)}';

/// 2026/12/21 - 14:05
String formatDateTime(DateTime time) =>
    '${formatDate(time)} - ${_two(time.hour)}:${_two(time.minute)}';

/// 1.2 كم or 350 م
String formatDistance(double meters) => meters >= 1000
    ? '${(meters / 1000).toStringAsFixed(1)} كم'
    : '${meters.round()} م';

/// 8 د or 1 س 5 د
String formatDuration(Duration duration) {
  final minutes = (duration.inSeconds / 60).ceil();
  if (minutes < 60) return '$minutes د';
  return '${minutes ~/ 60} س ${minutes % 60} د';
}

/// The first letter of the name, for the avatar.
String initialOf(String name) {
  final trimmed = name.trim();
  return trimmed.isEmpty ? 'م' : String.fromCharCode(trimmed.runes.first);
}
