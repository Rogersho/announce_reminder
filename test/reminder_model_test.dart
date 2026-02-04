import 'package:flutter_test/flutter_test.dart';
import 'package:announce_and_reminder/models/reminder_model.dart';

void main() {
  group('ReminderModel Tests', () {
    test('should serialize to and from JSON correctly', () {
      final dateTime = DateTime(2025, 1, 15, 10, 0);
      final reminder = ReminderModel(
        id: '123',
        title: 'Math CAT',
        description: 'Covers chapters 1-3',
        category: ReminderCategory.cat,
        dateTime: dateTime,
        createdBy: 'uid_1',
      );

      final json = reminder.toJson();
      expect(json['title'], 'Math CAT');
      expect(json['category'], 'CAT');
      expect(json['date'], '2025-01-15');
      expect(json['time'], '10:00 AM');

      final fromJson = ReminderModel.fromJson(json, '123');
      expect(fromJson.title, reminder.title);
      expect(fromJson.category, reminder.category);
      expect(fromJson.dateTime, reminder.dateTime);
    });

    test('should copy with isDone flag correctly', () {
      final reminder = ReminderModel(
        id: '1',
        title: 'Test',
        description: 'Desc',
        category: ReminderCategory.test,
        dateTime: DateTime.now(),
        createdBy: 'user',
      );

      final updated = reminder.copyWith(isDone: true);
      expect(updated.isDone, true);
      expect(reminder.isDone, false);
    });
  });
}
