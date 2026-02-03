import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/user.dart';
import '../models/note.dart';
import 'package:hive/hive.dart';

class DBService {
  static final DBService _instance = DBService._internal();
  factory DBService() => _instance;
  DBService._internal();

  Database? _db;
  Box? _hiveBox;

  Future<void> init() async {
    if (kIsWeb) {
      await Hive.initFlutter();
      _hiveBox = await Hive.openBox('planner_web');
    } else {
      _db = await _initDB();
    }
  }

  Future<Database> get database async {
    if (kIsWeb) {
      throw Exception('Use Hive methods on web instead of sqflite.');
    }
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  Future<Database> _initDB() async {
    final path = join(await getDatabasesPath(), 'planner.db');
    return openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE users(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            email TEXT UNIQUE,
            username TEXT UNIQUE,
            password TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE notes(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            userId INTEGER,
            title TEXT,
            content TEXT,
            createdAt TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE habits(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT,
            doneToday INTEGER,
            streak INTEGER,
            date TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE tasks(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            task TEXT,
            done INTEGER,
            date TEXT
          )
        ''');
      },
    );
  }

  Future<int> insertUser(User user) async {
    if (kIsWeb) {
      user.id ??= DateTime.now().millisecondsSinceEpoch;
      return await _insertHive('users', user.toMap());
    }
    final db = await database;
    return await db.insert('users', user.toMap());
  }

  Future<User?> getUserByUsername(String username) async {
    if (kIsWeb) {
      final all = await _getHive('users');
      final map = all.firstWhere((e) => e['username'] == username, orElse: () => {});
      return map.isNotEmpty ? User.fromMap(map) : null;
    }
    final db = await database;
    final res = await db.query('users', where: 'username = ?', whereArgs: [username]);
    if (res.isNotEmpty) return User.fromMap(res.first);
    return null;
  }

  Future<User?> getUserByEmail(String email) async {
    if (kIsWeb) {
      final all = await _getHive('users');
      final map = all.firstWhere((e) => e['email'] == email, orElse: () => {});
      return map.isNotEmpty ? User.fromMap(map) : null;
    }
    final db = await database;
    final res = await db.query('users', where: 'email = ?', whereArgs: [email]);
    if (res.isNotEmpty) return User.fromMap(res.first);
    return null;
  }

  Future<int> insertNote(Note note) async {
    if (kIsWeb) {
      note.id ??= DateTime.now().millisecondsSinceEpoch;
      return await _insertHive('notes', note.toMap());
    }
    final db = await database;
    return await db.insert('notes', note.toMap());
  }

  Future<List<Note>> getNotesByUserId(int? userId) async {
    if (userId == null) return [];
    if (kIsWeb) {
      final all = await _getHive('notes');
      final userNotes = all.where((n) => n['userId'] == userId).toList();
      return userNotes.map((e) => Note.fromMap(e)).toList();
    }
    final db = await database;
    final res = await db.query('notes', where: 'userId = ?', whereArgs: [userId]);
    return res.map((e) => Note.fromMap(e)).toList();
  }

  Future<int> updateNote(Note note) async {
    if (kIsWeb) return await _updateHive('notes', note.id!, note.toMap());
    final db = await database;
    return await db.update('notes', note.toMap(), where: 'id = ?', whereArgs: [note.id]);
  }

  Future<int> deleteNote(int id) async {
    if (kIsWeb) return await _deleteHive('notes', id);
    final db = await database;
    return await db.delete('notes', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> insertHabit(Map<String, dynamic> habit) async {
    if (kIsWeb) return await _insertHive('habits', habit);
    final db = await database;
    return await db.insert('habits', habit);
  }

  Future<List<Map<String, dynamic>>> getHabits() async {
    if (kIsWeb) return await _getHive('habits');
    final db = await database;
    return await db.query('habits');
  }

  Future<int> updateHabit(Map<String, dynamic> habit) async {
    if (kIsWeb) return await _updateHive('habits', habit['id'], habit);
    final db = await database;
    return await db.update('habits', habit, where: 'id = ?', whereArgs: [habit['id']]);
  }

  Future<int> deleteHabit(int id) async {
    if (kIsWeb) return await _deleteHive('habits', id);
    final db = await database;
    return await db.delete('habits', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> insertTask(Map<String, dynamic> task) async {
    if (kIsWeb) return await _insertHive('tasks', task);
    final db = await database;
    return await db.insert('tasks', task);
  }

  Future<List<Map<String, dynamic>>> getTasksByDate(String date) async {
    if (kIsWeb) {
      final all = await _getHive('tasks');
      return all.where((t) => t['date'] == date).toList();
    }
    final db = await database;
    return await db.query('tasks', where: 'date = ?', whereArgs: [date]);
  }

  Future<void> updateTask(Map<String, dynamic> task) async {
    if (kIsWeb) {
      await _updateHive('tasks', task['id'], task);
      return;
    }
    final db = await database;
    await db.update('tasks', task, where: 'id = ?', whereArgs: [task['id']]);
  }

  Future<void> deleteTask(int id) async {
    if (kIsWeb) {
      await _deleteHive('tasks', id);
      return;
    }
    final db = await database;
    await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> _insertHive(String table, Map<String, dynamic> data) async {
    final key = data['id'] ?? DateTime.now().millisecondsSinceEpoch;
    await _hiveBox!.put('$table-$key', data);
    return key;
  }

  Future<List<Map<String, dynamic>>> _getHive(String table) async {
    if (_hiveBox == null) return [];
    return _hiveBox!.toMap().entries
        .where((e) => e.key.toString().startsWith('$table-'))
        .map((e) => e.value as Map<String, dynamic>)
        .toList();
  }

  Future<int> _updateHive(String table, dynamic id, Map<String, dynamic> data) async {
    await _hiveBox!.put('$table-$id', data);
    return id;
  }

  Future<int> _deleteHive(String table, dynamic id) async {
    await _hiveBox!.delete('$table-$id');
    return id;
  }
}
