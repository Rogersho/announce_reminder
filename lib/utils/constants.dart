import 'package:flutter/material.dart';
import '../models/reminder_model.dart';

class AppConstants {
  static const Color catColor = Colors.blue;
  static const Color quizColor = Colors.green;
  static const Color testColor = Colors.red;
  static const Color assignmentColor = Colors.orange;
  static const Color announcementColor = Colors.deepPurple;

  static Color getCategoryColor(ReminderCategory category) {
    switch (category) {
      case ReminderCategory.cat:
        return catColor;
      case ReminderCategory.quiz:
        return quizColor;
      case ReminderCategory.test:
        return testColor;
      case ReminderCategory.assignment:
        return assignmentColor;
      case ReminderCategory.announcement:
        return announcementColor;
    }
  }

  static String getCategoryName(ReminderCategory category) {
    switch (category) {
      case ReminderCategory.cat:
        return 'CAT';
      case ReminderCategory.quiz:
        return 'Quiz';
      case ReminderCategory.test:
        return 'Test';
      case ReminderCategory.assignment:
        return 'Assignment';
      case ReminderCategory.announcement:
        return 'Announcement';
    }
  }
}
