import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/db_service.dart';

class PlannerPage extends StatefulWidget {
  const PlannerPage({Key? key}) : super(key: key);

  @override
  State<PlannerPage> createState() => _PlannerPageState();
}

class _PlannerPageState extends State<PlannerPage> {
  final DBService _db = DBService();
  final List<Map<String, dynamic>> _tasks = [];
  final TextEditingController _taskController = TextEditingController();

  late String todayKey;
  late String todayFormatted;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    todayKey = DateFormat('yyyy-MM-dd').format(now);
    todayFormatted = DateFormat('EEEE, dd MMMM yyyy').format(now);
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    final data = await _db.getTasksByDate(todayKey);
    setState(() {
      _tasks
        ..clear()
        ..addAll(data);
    });
  }

  Future<void> _addTask(String text) async {
    if (text.trim().isEmpty) return;

    final task = {
      'task': text,
      'done': 0,
      'date': todayKey,
    };

    final id = await _db.insertTask(task);

    setState(() {
      _tasks.add({
        'id': id,
        ...task,
      });
      _taskController.clear();
    });
  }

  Future<void> _toggleDone(int index) async {
    final updatedTask = {
      'id': _tasks[index]['id'],
      'task': _tasks[index]['task'],
      'done': _tasks[index]['done'] == 1 ? 0 : 1,
      'date': todayKey,
    };

    await _db.updateTask(updatedTask);

    setState(() {
      _tasks[index] = updatedTask;
    });
  }

  Future<void> _deleteTask(int index) async {
    await _db.deleteTask(_tasks[index]['id']);
    setState(() {
      _tasks.removeAt(index);
    });
  }

  @override
  void dispose() {
    _taskController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: Colors.grey[200],
      appBar: AppBar(
        toolbarHeight: 70,
        title: const Padding(
          padding: EdgeInsets.only(top: 12),
          child: Text(
            'Planner',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 22,
              color: Colors.black,
            ),
          ),
        ),
        backgroundColor: Colors.grey[200],
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          child: Column(

          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              todayFormatted,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _taskController,
                    decoration: InputDecoration(
                      hintText: 'Add new task',
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide:
                        const BorderSide(color: Colors.black),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () =>
                      _addTask(_taskController.text),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      vertical: 14,
                      horizontal: 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Icon(Icons.add),
                ),
              ],
            ),
            const SizedBox(height: 16),

            SizedBox(
              height: MediaQuery.of(context).size.height * 0.5,
              child: _tasks.isEmpty
                  ? const Center(
                child: Text(
                  'No tasks yet.\nAdd one above!',
                  textAlign: TextAlign.center,
                ),
              )
                  : ListView.builder(
                itemCount: _tasks.length,
                itemBuilder: (_, index) {
                  final task = _tasks[index];

                  return Card(
                    color: Colors.white,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius:
                      BorderRadius.circular(12),
                    ),
                    margin: const EdgeInsets.symmetric(
                        vertical: 6),
                    child: ListTile(
                      leading: Checkbox(
                        value: task['done'] == 1,
                        activeColor: Colors.black,
                        onChanged: (_) =>
                            _toggleDone(index),
                      ),
                      title: Text(
                        task['task'],
                        style: TextStyle(
                          fontSize: 16,
                          decoration: task['done'] == 1
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete,
                            color: Colors.red),
                        onPressed: () =>
                            _deleteTask(index),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }
}
