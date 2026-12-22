import 'package:flutter_riverpod/flutter_riverpod.dart';

class Habit {
  const Habit(this.title, {this.isDone = false});

  final String title;
  final bool isDone;
}

/// The habits. They are gone when the app closes, because nothing saves them.
final habitProvider = NotifierProvider<HabitNotifier, List<Habit>>(
  HabitNotifier.new,
);

class HabitNotifier extends Notifier<List<Habit>> {
  @override
  List<Habit> build() => const [];

  void add(String title) => state = [...state, Habit(title)];

  void toggle(Habit changed) => state = [
    for (final habit in state)
      identical(habit, changed)
          ? Habit(habit.title, isDone: !habit.isDone)
          : habit,
  ];
}
