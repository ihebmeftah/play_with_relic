/// "just now", "5 min ago", "3 h ago", "2 days ago", then "Mar 3, 2026".
String timeAgo(DateTime at, {DateTime? now}) {
  final current = now ?? DateTime.now();
  final diff = current.difference(at);
  if (diff.inSeconds < 60) return 'just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
  if (diff.inHours < 24) return '${diff.inHours} h ago';
  if (diff.inDays < 7) {
    return diff.inDays == 1 ? 'yesterday' : '${diff.inDays} days ago';
  }
  return formatDate(at);
}

/// "Mar 3, 2026" (local time).
String formatDate(DateTime at) {
  final d = at.toLocal();
  return '${_months[d.month - 1]} ${d.day}, ${d.year}';
}

const _months = [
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
