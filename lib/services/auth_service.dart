import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/reminder_model.dart';

class AuthService {
  final String _baseUrl =
      'https://classmate-reminder-default-rtdb.firebaseio.com/';
  final _authStateController = StreamController<UserModel?>.broadcast();
  Stream<UserModel?> get authStateChanges => _authStateController.stream;

  AuthService() {
    _loadUser();
  }

  Future<void> _loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString('current_user');
    if (userJson != null) {
      final user = UserModel.fromJson(json.decode(userJson), 'local');
      _authStateController.add(user);
    } else {
      _authStateController.add(null);
    }
  }

  Future<UserModel> signUp(
    String email,
    String password,
    String className,
  ) async {
    // 1. Create user in database
    final user = UserModel(
      uid: '', // Will be assigned by Firebase or local push
      email: email,
      role: 'chief',
      className: className,
      status: 'pending', // Chiefs start as pending
    );

    final response = await http.post(
      Uri.parse('$_baseUrl/users.json'),
      body: json.encode({
        ...user.toJson(),
        'password': password, // Storing for simple demo purposes
      }),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final newUser = user.copyWith(uid: data['name']);

      // 2. Persist locally
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('current_user', json.encode(newUser.toJson()));

      _authStateController.add(newUser);
      return newUser;
    } else {
      throw 'Failed to sign up';
    }
  }

  Future<UserModel?> signIn(String email, String password) async {
    final response = await http.get(Uri.parse('$_baseUrl/users.json'));

    if (response.statusCode == 200) {
      final Map<String, dynamic>? users = json.decode(response.body);
      if (users != null) {
        for (var entry in users.entries) {
          final userData = entry.value as Map<String, dynamic>;
          if (userData['email'] == email && userData['password'] == password) {
            final user = UserModel.fromJson(userData, entry.key);

            if (user.isPending) throw 'PENDING_APPROVAL';
            if (user.isSuspended) throw 'ACCOUNT_SUSPENDED';

            final prefs = await SharedPreferences.getInstance();
            await prefs.setString('current_user', json.encode(user.toJson()));

            _authStateController.add(user);
            return user;
          }
        }
      }
    }
    throw 'Invalid email or password';
  }

  Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('current_user');
    _authStateController.add(null);
  }
}
