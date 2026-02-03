import '../models/user.dart';
import 'db_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  final DBService _db = DBService();

  Future<String?> getLastLoggedInUsername() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('logged_in_username');
  }

  Future<String?> register(String email, String username, String password) async {
    if (await _db.getUserByEmail(email) != null) return 'Email sudah terdaftar';
    if (await _db.getUserByUsername(username) != null) return 'Username sudah digunakan';
    await _db.insertUser(User(email: email, username: username, password: password));
    return null;
  }

  Future<String?> login(String username, String password) async {
    final user = await _db.getUserByUsername(username);
    if (user == null) return 'Username tidak ditemukan';
    if (user.password != password) return 'Password salah';

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('logged_in_username', username);
    return null;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('logged_in_username');
  }

  Future<User?> getLoggedInUser() async {
    final username = await getLastLoggedInUsername();
    if (username == null) return null;
    return await _db.getUserByUsername(username);
  }
}
