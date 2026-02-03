import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import '../services/auth_service.dart';
import '../services/db_service.dart';
import 'login_page.dart';
import 'planner_page.dart';
import 'habits_page.dart';
import 'notes_page.dart';

class HomePage extends StatefulWidget {
  final AuthService authService;

  const HomePage({Key? key, required this.authService}) : super(key: key);

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;
  late List<Widget> _pages;

  final DBService _db = DBService();

  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  Map<DateTime, Map<String, bool>> _habits = {};
  Map<DateTime, List<Map<String, dynamic>>> _tasks = {};

  int totalTasks = 0;
  int completedTasks = 0;
  int totalNotes = 0;

  @override
  void initState() {
    super.initState();
    _pages = [
      Container(),
      PlannerPage(),
      HabitsPage(),
      NotesPage(),
    ];
    _loadHomeData();
    _loadHabitsFromDB();
    _loadTasksFromDB();
  }

  Future<void> _loadHomeData() async {
    final todayKey = DateTime.now().toIso8601String().split('T')[0];
    final tasks = await _db.getTasksByDate(todayKey);
    totalTasks = tasks.length;
    completedTasks = tasks.where((t) => t['done'] == 1).length;

    final username = await widget.authService.getLastLoggedInUsername();
    if (username != null) {
      final user = await _db.getUserByUsername(username);
      if (user != null) {
        final notes = await _db.getNotesByUserId(user.id!);
        totalNotes = notes.length;
      }
    }

    setState(() {});
  }

  Future<void> _loadHabitsFromDB() async {
    final data = await _db.getHabits();
    Map<DateTime, Map<String, bool>> loaded = {};

    for (var h in data) {
      DateTime date;
      try {
        date = DateTime.parse(h['date']);
        date = DateTime(date.year, date.month, date.day);
      } catch (_) {
        date = DateTime.now();
      }

      if (!loaded.containsKey(date)) loaded[date] = {};
      loaded[date]![h['name']] = h['doneToday'] == 1;
    }

    setState(() {
      _habits = loaded;
    });
  }

  Future<void> _loadTasksFromDB() async {
    final todayKey = DateTime.now().toIso8601String().split('T')[0];
    final tasksData = await _db.getTasksByDate(todayKey);

    Map<DateTime, List<Map<String, dynamic>>> loadedTasks = {};
    for (var t in tasksData) {
      DateTime date;
      try {
        date = DateTime.parse(t['date']);
        date = DateTime(date.year, date.month, date.day);
      } catch (_) {
        date = DateTime.now();
      }

      if (!loadedTasks.containsKey(date)) loadedTasks[date] = [];
      loadedTasks[date]!.add(t);
    }

    setState(() {
      _tasks = loadedTasks;
    });
  }

  Map<String, bool> _getHabitsForDay(DateTime day) {
    final key = DateTime(day.year, day.month, day.day);
    return _habits[key] ?? {};
  }

  List<Map<String, dynamic>> _getTasksForDay(DateTime day) {
    final key = DateTime(day.year, day.month, day.day);
    return _tasks[key] ?? [];
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _logout() async {
    await widget.authService.logout();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => LoginPage(authService: widget.authService),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final habitsToday = _getHabitsForDay(DateTime.now());
    final doneHabits = habitsToday.values.where((v) => v).length;
    final totalHabits = habitsToday.length;

    final tasksToday = _getTasksForDay(DateTime.now());
    final doneTasks = tasksToday.where((t) => t['done'] == 1).length;
    final totalTasksToday = tasksToday.length;

    return Scaffold(
      backgroundColor: Colors.grey[200],
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'MyDay',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            tooltip: 'Logout',
            onPressed: _logout,
          )
        ],
      ),
      body: _selectedIndex == 0
          ? SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FutureBuilder<String?>(
              future: widget.authService.getLastLoggedInUsername(),
              builder: (context, snapshot) {
                final username = snapshot.data ?? 'User';
                return Text(
                  'Welcome, $username!',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                );
              },
            ),
            const SizedBox(height: 16),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Card(
                    color: Colors.blue[100],
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          const Icon(Icons.task, color: Colors.blue, size: 32),
                          const SizedBox(height: 8),
                          Text(
                            '$doneTasks / $totalTasksToday',
                            style: const TextStyle(
                                fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                          const Text('Tasks'),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Card(
                    color: Colors.green[100],
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          const Icon(Icons.track_changes, color: Colors.green, size: 32),
                          const SizedBox(height: 8),
                          Text(
                            '$doneHabits / $totalHabits',
                            style: const TextStyle(
                                fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                          const Text('Habits'),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Card(
                    color: Colors.red[100],
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          const Icon(Icons.note, color: Colors.red, size: 32),
                          const SizedBox(height: 8),
                          Text(
                            '$totalNotes',
                            style: const TextStyle(
                                fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                          const Text('Notes'),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            TableCalendar(
              firstDay: DateTime.utc(2023, 1, 1),
              lastDay: DateTime.utc(2030, 12, 31),
              focusedDay: _focusedDay,
              selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
              onDaySelected: (selectedDay, focusedDay) {
                setState(() {
                  _selectedDay = selectedDay;
                  _focusedDay = focusedDay;
                });
              },
              eventLoader: (day) {
                return [];
              },
              calendarStyle: const CalendarStyle(
                todayDecoration: BoxDecoration(
                  color: Colors.blueGrey,
                  shape: BoxShape.circle,
                ),
                selectedDecoration: BoxDecoration(
                  color: Colors.black,
                  shape: BoxShape.circle,
                ),
                markerDecoration: BoxDecoration(
                  color: Colors.green,
                  shape: BoxShape.circle,
                ),
                defaultTextStyle: TextStyle(color: Colors.black),
                weekendTextStyle: TextStyle(color: Colors.black87),
              ),
              headerStyle: const HeaderStyle(
                formatButtonVisible: false,
                titleCentered: true,
                leftChevronIcon: Icon(Icons.chevron_left, color: Colors.black),
                rightChevronIcon: Icon(Icons.chevron_right, color: Colors.black),
              ),
            ),

            const SizedBox(height: 16),

            _selectedDay == null
                ? const Center(child: Text('Select a date to view tasks & habits'))
                : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_getTasksForDay(_selectedDay!).isNotEmpty) ...[
                  const Text(
                    'Planner',
                    style: TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  ..._getTasksForDay(_selectedDay!).map(
                        (task) => Card(
                      color: task['done'] == 1 ? Colors.blue[100] : Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      child: ListTile(
                        title: Text(task['task']),
                        leading: task['done'] == 1
                            ? const Icon(Icons.task, color: Colors.blue)
                            : null,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                if (_getHabitsForDay(_selectedDay!).isNotEmpty) ...[
                  const Text(
                    'Habit',
                    style: TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  ..._getHabitsForDay(_selectedDay!).entries.map(
                        (entry) => Card(
                      color: entry.value ? Colors.green[100] : Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      child: ListTile(
                        title: Text(entry.key),
                        trailing: entry.value
                            ? const Icon(Icons.check_circle, color: Colors.green)
                            : null,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      )
          : _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        backgroundColor: Colors.black,
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.white54,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.checklist), label: 'Planner'),
          BottomNavigationBarItem(icon: Icon(Icons.track_changes), label: 'Habits'),
          BottomNavigationBarItem(icon: Icon(Icons.note), label: 'Notes'),
        ],
      ),
    );
  }
}
