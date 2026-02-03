class Habit {
  int? id;
  String name;
  DateTime date;
  bool doneToday;
  int streak;

  Habit({this.id, required this.name, required this.date, this.doneToday=false, this.streak=0});

  Map<String,dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'date': date.toIso8601String(),
      'doneToday': doneToday ? 1 : 0,
      'streak': streak,
    };
  }

  factory Habit.fromMap(Map<String,dynamic> map) {
    return Habit(
      id: map['id'],
      name: map['name'],
      date: DateTime.parse(map['date']),
      doneToday: map['doneToday']==1,
      streak: map['streak'],
    );
  }
}
