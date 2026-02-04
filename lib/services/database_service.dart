import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/reminder_model.dart';

class DatabaseService {
  final String _baseUrl =
      'https://classmate-reminder-default-rtdb.firebaseio.com/';

  Stream<List<ReminderModel>> getReminders() async* {
    while (true) {
      try {
        final response = await http.get(Uri.parse('$_baseUrl/reminders.json'));
        if (response.statusCode == 200) {
          final Map<String, dynamic>? data = json.decode(response.body);
          if (data == null) {
            yield [];
          } else {
            final reminders = data.entries.map((entry) {
              return ReminderModel.fromJson(
                Map<String, dynamic>.from(entry.value),
                entry.key,
              );
            }).toList();

            // Auto-cleanup logic (requested by USER)
            final now = DateTime.now();
            final expiredIds = reminders
                .where((r) => r.dateTime.isBefore(now))
                .map((r) => r.id)
                .toList();

            if (expiredIds.isNotEmpty) {
              for (final id in expiredIds) {
                // Delete from DB in background
                deleteReminder(
                  id,
                ).catchError((e) => print('Auto-cleanup error: $e'));
              }
              // Return filtered list immediately
              yield reminders.where((r) => !expiredIds.contains(r.id)).toList()
                ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
            } else {
              yield reminders..sort((a, b) => a.dateTime.compareTo(b.dateTime));
            }
          }
        }
      } catch (e) {
        print('Error fetching reminders: $e');
      }
      await Future.delayed(const Duration(seconds: 5));
    }
  }

  Future<void> addReminder(ReminderModel reminder) async {
    await http.post(
      Uri.parse('$_baseUrl/reminders.json'),
      body: json.encode(reminder.toJson()),
    );
  }

  Future<void> updateReminder(ReminderModel reminder) async {
    await http.patch(
      Uri.parse('$_baseUrl/reminders/${reminder.id}.json'),
      body: json.encode(reminder.toJson()),
    );
  }

  Future<void> deleteReminder(String id) async {
    await http.delete(Uri.parse('$_baseUrl/reminders/$id.json'));
  }

  Future<void> addComment(String reminderId, CommentModel comment) async {
    await http.post(
      Uri.parse('$_baseUrl/reminders/$reminderId/comments.json'),
      body: json.encode(comment.toJson()),
    );
  }

  Future<void> deleteComment(String reminderId, String commentId) async {
    await http.delete(
      Uri.parse('$_baseUrl/reminders/$reminderId/comments/$commentId.json'),
    );
  }

  Future<void> updateComment(
    String reminderId,
    String commentId,
    String text,
  ) async {
    await http.patch(
      Uri.parse('$_baseUrl/reminders/$reminderId/comments/$commentId.json'),
      body: json.encode({'text': text}),
    );
  }

  Future<void> updateReactions(
    String reminderId,
    Map<String, int> reactions,
  ) async {
    await http.patch(
      Uri.parse('$_baseUrl/reminders/$reminderId.json'),
      body: json.encode({'reactions': reactions}),
    );
  }

  // --- Admin Methods ---

  Stream<List<UserModel>> getUsers() {
    return Stream.periodic(const Duration(seconds: 5)).asyncMap((_) async {
      final response = await http.get(Uri.parse('$_baseUrl/users.json'));
      if (response.statusCode == 200 && response.body != 'null') {
        final Map<String, dynamic> data = json.decode(response.body);
        return data.entries
            .map((e) => UserModel.fromJson(e.value, e.key))
            .toList();
      }
      return [];
    });
  }

  Future<void> updateUserStatus(String uid, String status) async {
    await http.patch(
      Uri.parse('$_baseUrl/users/$uid.json'),
      body: json.encode({'status': status}),
    );
  }

  Future<void> updateUserClass(String uid, String className) async {
    await http.patch(
      Uri.parse('$_baseUrl/users/$uid.json'),
      body: json.encode({'class_name': className}),
    );
  }

  Future<void> deleteUser(String uid) async {
    final response = await http.get(Uri.parse('$_baseUrl/reminders.json'));
    if (response.statusCode == 200 && response.body != 'null') {
      final Map<String, dynamic> data = json.decode(response.body);
      for (var entry in data.entries) {
        if (entry.value['created_by'] == uid) {
          await deleteReminder(entry.key);
        }
      }
    }
    await http.delete(Uri.parse('$_baseUrl/users/$uid.json'));
  }
}
