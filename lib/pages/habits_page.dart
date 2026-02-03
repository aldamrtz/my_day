import 'package:flutter/material.dart';
import '../services/db_service.dart';

class HabitsPage extends StatefulWidget {
  const HabitsPage({Key? key}) : super(key: key);

  @override
  State<HabitsPage> createState() => _HabitsPageState();
}

class _HabitsPageState extends State<HabitsPage> {
  final DBService _db = DBService();
  final List<Map<String, dynamic>> _habits = [];
  final TextEditingController _habitController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadHabits();
  }

  Future<void> _loadHabits() async {
    final data = await _db.getHabits();
    setState(() {
      _habits
        ..clear()
        ..addAll(data);
    });
  }

  Future<void> _addHabit(String name) async {
    final habit = {
      'name': name,
      'doneToday': 0,
      'streak': 0,
      'date': DateTime.now().toIso8601String(),
    };

    final id = await _db.insertHabit(habit);

    setState(() {
      _habits.add({
        'id': id,
        ...habit,
      });
    });
  }

  Future<void> _markDoneToday(int index) async {
    if (_habits[index]['doneToday'] == 1) return;

    final updatedHabit = {
      'id': _habits[index]['id'],
      'name': _habits[index]['name'],
      'doneToday': 1,
      'streak': _habits[index]['streak'] + 1,
    };

    await _db.updateHabit(updatedHabit);

    setState(() {
      _habits[index] = updatedHabit;
    });
  }

  Future<void> _deleteHabit(int index) async {
    await _db.deleteHabit(_habits[index]['id']);
    setState(() => _habits.removeAt(index));
  }

  void _showAddHabitDialog() {
    _habitController.clear();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        scrollable: true,
        backgroundColor: Colors.white,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),

        title: const Text(
          'Add Habit',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
            color: Colors.black,
          ),
        ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 6),
            TextField(
              controller: _habitController,
              decoration: InputDecoration(
                hintText: 'e.g. Drink water',
                hintStyle: const TextStyle(color: Colors.grey),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Colors.black),
                ),
              ),
            ),
          ],
        ),
      ),
        actionsPadding:
        const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child:
            const Text('Cancel', style: TextStyle(color: Colors.black)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.black,
              foregroundColor: Colors.white,
              padding:
              const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            onPressed: () async {
              final text = _habitController.text.trim();
              if (text.isEmpty) return;

              await _addHabit(text);
              Navigator.pop(context);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _habitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[200],
      appBar: AppBar(
        toolbarHeight: 70,
        backgroundColor: Colors.grey[200],
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        title: const Padding(
          padding: EdgeInsets.only(top: 12),
          child: Text(
            'Habits',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 22,
              color: Colors.black,
            ),
          ),
        ),
      ),
      body: _habits.isEmpty
          ? const Center(
        child: Text(
          'No habits yet.\nTap + to add one!',
          textAlign: TextAlign.center,
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        itemCount: _habits.length,
        itemBuilder: (_, index) {
          final habit = _habits[index];

          return Dismissible(
            key: ValueKey(habit['id']),
            direction: DismissDirection.horizontal,
            background: _deleteBg(Alignment.centerLeft),
            secondaryBackground: _deleteBg(Alignment.centerRight),
            onDismissed: (_) => _deleteHabit(index),
            child: Card(
              color: Colors.white,
              elevation: 2,
              margin: const EdgeInsets.symmetric(vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                title: Text(
                  habit['name'],
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                subtitle:
                Text('🔥 ${habit['streak']} day streak'),
                trailing: habit['doneToday'] == 1
                    ? const Icon(
                  Icons.check_circle,
                  color: Colors.green,
                  size: 28,
                )
                    : ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () =>
                      _markDoneToday(index),
                  child: const Text('Done'),
                ),
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.black,
        onPressed: _showAddHabitDialog,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _deleteBg(Alignment alignment) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.red,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Icon(Icons.delete, color: Colors.white),
    );
  }
}
