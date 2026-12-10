/// Formats an interval for study-button previews (for example `10m`, `2w`).
String durationLabel(Duration duration) {
  if (duration < const Duration(minutes: 1)) return '<1m';
  if (duration < const Duration(hours: 1)) return '${duration.inMinutes}m';
  if (duration < const Duration(days: 1)) return '${duration.inHours}h';
  if (duration < const Duration(days: 14)) return '${duration.inDays}d';
  if (duration < const Duration(days: 60)) {
    return '${(duration.inDays / 7).round()}w';
  }
  if (duration < const Duration(days: 365)) {
    return '${(duration.inDays / 30).round()}mo';
  }
  return '${(duration.inDays / 365).round()}y';
}
