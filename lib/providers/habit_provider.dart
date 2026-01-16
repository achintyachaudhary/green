import 'package:flutter/foundation.dart';
import '../models/habit.dart';
import '../services/database_service.dart';

class HabitProvider with ChangeNotifier {
  final DatabaseService _dbService = DatabaseService();
  List<Habit> _habits = [];
  String? _currentUserId;

  List<Habit> get habits => _habits;
  List<Habit> get activeHabits => _habits.where((h) => h.isActive).toList();

  void setUserId(String userId) {
    _currentUserId = userId;
    loadHabits();
  }

  Future<void> loadHabits() async {
    if (_currentUserId == null) return;
    try {
      _habits = await _dbService.getActiveHabitsByUser(_currentUserId!);
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading habits: $e');
      _habits = [];
      notifyListeners();
    }
  }

  Future<void> addHabit(Habit habit) async {
    await _dbService.insertHabit(habit);
    _habits.add(habit);
    notifyListeners();
  }

  Future<void> updateHabit(Habit habit) async {
    await _dbService.updateHabit(habit);
    final index = _habits.indexWhere((h) => h.id == habit.id);
    if (index != -1) {
      _habits[index] = habit;
      notifyListeners();
    }
  }

  Future<void> completeHabit(String habitId) async {
    final habit = _habits.firstWhere((h) => h.id == habitId);
    final now = DateTime.now();
    final lastDate = habit.lastCompletedDate;
    
    int newStreak = habit.streakCount;
    if (lastDate == null || 
        now.difference(lastDate).inDays == 1 ||
        (now.difference(lastDate).inDays == 0 && now.day != lastDate.day)) {
      newStreak++;
    } else if (now.difference(lastDate).inDays > 1) {
      newStreak = 1;
    }

    final updatedHabit = habit.copyWith(
      streakCount: newStreak,
      lastCompletedDate: now,
    );

    await _dbService.insertHabitCompletion(habitId, now);
    await updateHabit(updatedHabit);
  }
}

