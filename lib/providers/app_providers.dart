import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../models/reminder_model.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import '../services/notification_service.dart';

import 'package:shared_preferences/shared_preferences.dart';

final authServiceProvider = Provider<AuthService>((ref) => AuthService());
final databaseServiceProvider = Provider<DatabaseService>(
  (ref) => DatabaseService(),
);

final notificationServiceProvider = Provider<NotificationService>(
  (ref) => NotificationService(),
);
final activeNotificationsProvider = StateProvider<Set<String>>((ref) => {});

final authStateProvider = StreamProvider<UserModel?>((ref) {
  final service = ref.watch(authServiceProvider);
  return service.authStateChanges;
});

final userDataProvider = FutureProvider<UserModel?>((ref) {
  final user = ref.watch(authStateProvider).value;
  return user;
});

final remindersStreamProvider = StreamProvider<List<ReminderModel>>((ref) {
  return ref.watch(databaseServiceProvider).getReminders();
});

// Category filter provider
final categoryFilterProvider = StateProvider<ReminderCategory?>((ref) => null);

// Class filter provider
final classFilterProvider = StateProvider<String?>((ref) => null);

// Available classes provider
final availableClassesProvider = Provider<List<String>>((ref) {
  final reminders = ref.watch(remindersStreamProvider).value ?? [];
  final classes = reminders
      .map((r) => r.targetClassName)
      .where((c) => c != null && c.isNotEmpty)
      .cast<String>()
      .toSet()
      .toList();
  classes.sort();
  return classes;
});

// Theme provider
final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, ThemeMode>((
  ref,
) {
  return ThemeModeNotifier();
});

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier() : super(ThemeMode.system) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final index = prefs.getInt('theme_mode') ?? 0;
    state = ThemeMode.values[index];
  }

  Future<void> toggle() async {
    state = state == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('theme_mode', state.index);
  }
}

// Search query provider
final searchQueryProvider = StateProvider<String>((ref) => '');

// Done reminders provider
final doneRemindersProvider =
    StateNotifierProvider<DoneRemindersNotifier, Set<String>>((ref) {
      return DoneRemindersNotifier();
    });

class DoneRemindersNotifier extends StateNotifier<Set<String>> {
  DoneRemindersNotifier() : super({}) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList('done_reminders') ?? [];
    state = list.toSet();
  }

  Future<void> toggleDone(String id) async {
    final newState = Set<String>.from(state);
    if (newState.contains(id)) {
      newState.remove(id);
    } else {
      newState.add(id);
    }
    state = newState;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('done_reminders', state.toList());
  }
}

// Filtered reminders provider
// Filtered reminders provider (Standard reminders mainly)
// Dismissed announcements provider
final dismissedAnnouncementsProvider =
    StateNotifierProvider<DismissedAnnouncementsNotifier, Set<String>>((ref) {
      return DismissedAnnouncementsNotifier();
    });

class DismissedAnnouncementsNotifier extends StateNotifier<Set<String>> {
  DismissedAnnouncementsNotifier() : super({}) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList('dismissed_announcements') ?? [];
    state = list.toSet();
  }

  Future<void> dismiss(String id) async {
    final newState = Set<String>.from(state)..add(id);
    state = newState;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('dismissed_announcements', state.toList());
  }
}

final filteredRemindersProvider = Provider<List<ReminderModel>>((ref) {
  final reminders = ref.watch(remindersStreamProvider).value ?? [];
  final categoryFilter = ref.watch(categoryFilterProvider);
  final classFilter = ref.watch(classFilterProvider);
  final searchQuery = ref.watch(searchQueryProvider).toLowerCase();
  final doneIds = ref.watch(doneRemindersProvider);

  // If filtered by a specific category (e.g., Announcement on Alerts tab), confirm it matches.
  // If NO category filter is set (Dashboard Home), EXCLUDE Announcements. To see announcements, one must go to Alerts tab.

  return reminders.map((r) => r.copyWith(isDone: doneIds.contains(r.id))).where((
    r,
  ) {
    // Category Logic
    bool matchesCategory;
    if (categoryFilter != null) {
      // Explicit filter (e.g. clicking 'Test' or being on 'Alerts' tab)
      matchesCategory = r.category == categoryFilter;
    } else {
      // No explicit filter (Home Dashboard) -> Show everything EXCEPT Announcements
      matchesCategory = r.category != ReminderCategory.announcement;
    }

    final matchesClass =
        classFilter == null || r.targetClassName == classFilter;
    final matchesSearch =
        r.title.toLowerCase().contains(searchQuery) ||
        r.description.toLowerCase().contains(searchQuery);

    return matchesCategory && matchesClass && matchesSearch;
  }).toList();
});

// Latest Announcement Provider (For Home Screen Banner)
final latestAnnouncementProvider = Provider<ReminderModel?>((ref) {
  final reminders = ref.watch(remindersStreamProvider).value ?? [];
  // Get all announcements, sort by date descending
  final announcements =
      reminders
          .where((r) => r.category == ReminderCategory.announcement)
          .toList()
        ..sort((a, b) => b.dateTime.compareTo(a.dateTime)); // newest first

  if (announcements.isEmpty) return null;
  return announcements.first;
});
