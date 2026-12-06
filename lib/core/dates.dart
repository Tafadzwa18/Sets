// Calendar arithmetic is done on year/month/day fields, never with
// `Duration(days: n)`: a Duration is a fixed 24 h, so across a daylight-saving
// change "minus 7 days" lands on 23:00 or 01:00 and can slip into the wrong day.

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// Local midnight [days] calendar days after [d] (negative goes back).
DateTime addDays(DateTime d, int days) => DateTime(d.year, d.month, d.day + days);

/// Whole calendar days from [from] to [to], ignoring time of day and DST.
int daysBetween(DateTime from, DateTime to) =>
    DateTime.utc(to.year, to.month, to.day)
        .difference(DateTime.utc(from.year, from.month, from.day))
        .inDays;

/// Monday 00:00 of the week containing [d].
DateTime startOfWeek(DateTime d) =>
    addDays(d, -(d.weekday - DateTime.monday));

/// 1-based training week number relative to [programmeStart].
int trainingWeek(DateTime programmeStart, DateTime now) {
  final days = daysBetween(startOfWeek(programmeStart), now);
  if (days < 0) return 1;
  return days ~/ 7 + 1;
}

String formatDuration(Duration d) {
  final h = d.inHours;
  final m = d.inMinutes.remainder(60);
  final s = d.inSeconds.remainder(60);
  if (h > 0) return '${h}h ${m.toString().padLeft(2, '0')}m';
  return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
}

String formatClock(int totalSeconds) {
  final m = totalSeconds ~/ 60;
  final s = totalSeconds % 60;
  return '$m:${s.toString().padLeft(2, '0')}';
}

String formatKg(double? kg) {
  if (kg == null) return '–';
  final v = kg == kg.roundToDouble() ? kg.toStringAsFixed(0) : kg.toStringAsFixed(1);
  return '$v kg';
}

String formatVolume(double kg) {
  if (kg >= 1000) return '${(kg / 1000).toStringAsFixed(1)}k kg';
  return '${kg.toStringAsFixed(0)} kg';
}
