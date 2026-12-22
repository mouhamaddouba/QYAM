abstract class AppDateUtils {
  /// Index of today in the school week list that starts on Saturday:
  /// [Saturday, Sunday, Monday, Tuesday, Wednesday, Thursday, Friday]
  static int get todayIndexInWeek => (DateTime.now().weekday + 1) % 7;

  /// Parses a class duration like "08:00 - 08:45" into today's start and end.
  /// Returns null when the text is not in that shape.
  static ({DateTime start, DateTime end})? parseDuration(
    String duration, {
    DateTime? day,
  }) {
    final match = RegExp(
      r'(\d{1,2}):(\d{2})\s*-\s*(\d{1,2}):(\d{2})',
    ).firstMatch(duration);

    if (match == null) {
      return null;
    }

    final base = day ?? DateTime.now();

    DateTime at(int hourGroup, int minuteGroup) => DateTime(
          base.year,
          base.month,
          base.day,
          int.parse(match.group(hourGroup)!),
          int.parse(match.group(minuteGroup)!),
        );

    return (
      start: at(1, 2),
      end: at(3, 4),
    );
  }
}
