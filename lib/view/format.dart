String _two(int n) => n.toString().padLeft(2, '0');

/// 2026/12/21
String formatDate(DateTime date) =>
    '${date.year}/${_two(date.month)}/${_two(date.day)}';

/// 2026/12/21 - 14:05
String formatDateTime(DateTime time) =>
    '${formatDate(time)} - ${_two(time.hour)}:${_two(time.minute)}';

/// 1.2 كم or 350 م
String formatDistance(double meters) => meters >= 1000
    ? '${(meters / 1000).toStringAsFixed(1)} كم'
    : '${meters.round()} م';

/// The first letter of the name, for the avatar.
String initialOf(String name) {
  final trimmed = name.trim();
  return trimmed.isEmpty ? 'م' : String.fromCharCode(trimmed.runes.first);
}
