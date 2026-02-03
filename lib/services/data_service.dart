import 'package:flutter/material.dart';

class Note {
  String title;
  String content;
  Note({required this.title, required this.content});
}

class DataService extends ChangeNotifier {
  static final DataService _instance = DataService._internal();
  factory DataService() => _instance;
  DataService._internal();

  final List<Map<String, dynamic>> tasks = [];
  final List<Map<String, dynamic>> habits = [];
  final List<Note> notes = [];

  void addTask(String task) {
    tasks.add({'task': task, 'done': false});
    notifyListeners();
  }

  void toggleTaskDone(int index) {
    tasks[index]['done'] = !tasks[index]['done'];
    notifyListeners();
  }

  void deleteTask(int index) {
    tasks.removeAt(index);
    notifyListeners();
  }

  void addHabit(String name) {
    habits.add({'name': name, 'done': false, 'streak': 0});
    notifyListeners();
  }

  void toggleHabit(int index) {
    habits[index]['done'] = !habits[index]['done'];
    if (habits[index]['done']) {
      habits[index]['streak'] += 1;
    } else {
      habits[index]['streak'] =
      (habits[index]['streak'] > 0) ? habits[index]['streak'] - 1 : 0;
    }
    notifyListeners();
  }

  void addNote(Note note) {
    notes.add(note);
    notifyListeners();
  }

  void deleteNote(int index) {
    notes.removeAt(index);
    notifyListeners();
  }

  int get totalTasks => tasks.length;
  int get completedTasks => tasks.where((t) => t['done'] == true).length;
  int get habitsStreak =>
      habits.isEmpty ? 0 : habits.map((h) => h['streak'] as int).reduce((a, b) => a + b);
  int get totalAchievements =>
      habits.where((h) => h['streak'] >= 7).length + notes.length;
}
