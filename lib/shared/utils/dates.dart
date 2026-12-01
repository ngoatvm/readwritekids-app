const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

/// "Today", "Yesterday" or "3 Dec" (local time).
String friendlyDate(DateTime when, {DateTime? now}) {
  final t = (now ?? DateTime.now());
  final d = when.toLocal();
  final today = DateTime(t.year, t.month, t.day);
  final day = DateTime(d.year, d.month, d.day);
  final diff = today.difference(day).inDays;
  if (diff == 0) return 'Today';
  if (diff == 1) return 'Yesterday';
  return '${d.day} ${_months[d.month - 1]}';
}
