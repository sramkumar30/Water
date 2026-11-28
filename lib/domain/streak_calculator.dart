class StreakCalculator {
  const StreakCalculator();

  int currentStreak({
    required DateTime today,
    required int dailyGoal,
    required Map<DateTime, int> countsByDay,
  }) {
    var cursor = DateTime(today.year, today.month, today.day);
    var streak = 0;
    while (countsByDay[cursor] != null && countsByDay[cursor]! >= dailyGoal) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int longestStreak({
    required int dailyGoal,
    required Map<DateTime, int> countsByDay,
  }) {
    if (countsByDay.isEmpty) {
      return 0;
    }
    final days = countsByDay.keys.toList()..sort();
    var longest = 0;
    var running = 0;
    DateTime? previous;
    for (final day in days) {
      final isConsecutive =
          previous == null || day.difference(previous).inDays == 1;
      if (isConsecutive && countsByDay[day]! >= dailyGoal) {
        running++;
      } else if (countsByDay[day]! >= dailyGoal) {
        running = 1;
      } else {
        running = 0;
      }
      longest = running > longest ? running : longest;
      previous = day;
    }
    return longest;
  }

  Map<DateTime, int> countEventsByDay(Iterable<DateTime> eventUtcTimes) {
    final counts = <DateTime, int>{};
    for (final event in eventUtcTimes) {
      final local = event.toLocal();
      final day = DateTime(local.year, local.month, local.day);
      counts.update(day, (value) => value + 1, ifAbsent: () => 1);
    }
    return counts;
  }
}
