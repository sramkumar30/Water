import 'package:flutter_test/flutter_test.dart';
import 'package:water_app/domain/streak_calculator.dart';

void main() {
  const calculator = StreakCalculator();

  test('calculates current streak from completed days', () {
    final counts = <DateTime, int>{
      DateTime(2026, 1, 13): 8,
      DateTime(2026, 1, 14): 8,
      DateTime(2026, 1, 15): 8,
    };
    expect(
      calculator.currentStreak(
        today: DateTime(2026, 1, 15),
        dailyGoal: 8,
        countsByDay: counts,
      ),
      3,
    );
  });

  test('a missed day resets the streak', () {
    final counts = <DateTime, int>{
      DateTime(2026, 1, 13): 8,
      DateTime(2026, 1, 14): 7,
      DateTime(2026, 1, 15): 8,
    };
    expect(
      calculator.currentStreak(
        today: DateTime(2026, 1, 15),
        dailyGoal: 8,
        countsByDay: counts,
      ),
      1,
    );
  });

  test('calculates longest streak across gaps', () {
    final counts = <DateTime, int>{
      DateTime(2026, 1, 10): 8,
      DateTime(2026, 1, 11): 8,
      DateTime(2026, 1, 13): 8,
      DateTime(2026, 1, 14): 8,
      DateTime(2026, 1, 15): 8,
    };
    expect(calculator.longestStreak(dailyGoal: 8, countsByDay: counts), 3);
  });
}
