# ClassMate Reminders - Project Technical Report

## 1. Project Overview
**ClassMate Reminders** is a Flutter-based cross-platform mobile/web application designed to streamline communication between class representatives ("Chiefs") and students. It facilitates the management of academic reminders (Assignments, Tests, CATs, Quizzes) and administrative announcements. The app features role-based access control, real-time updates, and a modern, theme-aware user interface.

## 2. Architecture & Tech Stack
*   **Framework**: Flutter (Dart)
*   **State Management**: `flutter_riverpod` (Providers, StreamProviders, StateNotifiers)
*   **Backend**: Firebase Realtime Database (via REST API)
*   **Authentication**: Custom logic integrated with Firebase Users.
*   **Local Storage**: `shared_preferences` (Theme settings, Dismissed announcements).
*   **Notifications**: `flutter_local_notifications`.

## 3. Key Features & Implementation

### 3.1 Role-Based Authentication
The app distinguishes between three user roles:
1.  **Student/Guest**: Read-only access to reminders/announcements.
2.  **Class Chief**: Can create/edit reminders for their class.
3.  **Admin**: Full system access, including User Management and Announcements.

**Code Snippet (Auth & Role Check):**
```dart
// lib/screens/main_screen.dart
final user = ref.watch(userDataProvider).value;
final isAdmin = user?.isAdmin ?? false;
final isChief = user?.isChief ?? false;

if (isAdmin) {
  tabs.add({'label': 'Admin', 'icon': Icons.admin_panel_settings_rounded, 'screen': const AdminPortalScreen()});
}
```

### 3.2 Dynamic Dashboard & Filtering
The dashboard is the central hub, featuring a smart filtering system.
*   **Home Tab**: Displays academic reminders (Tests, Assignments). Excludes generic announcements to reduce clutter.
*   **Alerts Tab**: Dedicated strictly to Announcements.
*   **Filters**: Users can filter by Category (CAT, Quiz, etc.) and Class Name.

**Code Snippet (Provider Filtering Logic):**
```dart
// lib/providers/app_providers.dart
final filteredRemindersProvider = Provider<List<ReminderModel>>((ref) {
  // ... fetch and parse data
  return reminders.where((r) {
    if (categoryFilter == null) {
      // Home Screen: Show everything EXCEPT Announcements
      return r.category != ReminderCategory.announcement; 
    }
    // Alerts Screen: Show ONLY selected category
    return r.category == categoryFilter;
  }).toList();
});
```

### 3.3 Announcement System
*   **Admin-Only Creation**: Only Admins can navigate to the "Announcement" category type.
*   **Persistent Visibility**: Announcements do not have an expiration date (defaults to Year 2100).
*   **Interactive Banner**: The latest active announcement appears as a dismissible banner at the top of the Home Dashboard.

**Code Snippet (Creation Logic):**
```dart
// lib/screens/reminders/add_reminder_screen.dart
final finalDateTime = _category == ReminderCategory.announcement 
    ? DateTime(2100) // Never expires
    : _selectedDate;
```

### 3.4 Automated Data Hygiene
To keep the application fast and relevant, the system implements "lazy cleanup."
*   **Auto-Deletion**: Whenever reminders are fetched, the service checks for expired events (past their due date/time).
*   **Action**: Expired items are immediately deleted from the database.

**Code Snippet (Auto-Cleanup):**
```dart
// lib/services/database_service.dart
if (response.statusCode == 200) {
  final now = DateTime.now();
  final expiredIds = reminders.where((r) => r.dateTime.isBefore(now)).map((r) => r.id).toList();
  for (final id in expiredIds) {
    deleteReminder(id); // Fire-and-forget deletion
  }
}
```

### 3.5 Interactive Calendar
A dedicated Calendar screen visualizes the distribution of academic tasks throughout the month using `table_calendar`.
*   **Feature**: Dots indicate days with events. Tapping a day lists specific tasks.

### 3.6 Notification System
The app schedules local notifications to alert users before due dates.
*   **Logic**: Syncs with the reminder stream. If a new, future reminder is detected, a notification is scheduled.

**Code Snippet (Notification Sync):**
```dart
// lib/screens/main_screen.dart
ref.listen(remindersStreamProvider, (prev, next) {
  for (final r in next.value!) {
    if (!notifiedIds.contains(r.id) && r.dateTime.isAfter(DateTime.now())) {
      notifier.scheduleNotification(r.id.hashCode, r.title, r.body, r.dateTime);
    }
  }
});
```

### 3.7 UI/UX & Theming
*   **Dark Mode**: Fully supported with high-contrast text and "glassmorphism" card styles.
*   **Responsiveness**: Layouts adapt to screen sizes using Flex and Expanded widgets.
*   **Premium Aesthetic**: Use of `GoogleFonts.outfit`, smooth gradients, and rounded corners (`BoxDecoration`, `CardTheme`).

## 4. Database Schema (JSON Structure)
The application uses a NoSQL structure hosted on Firebase.

**`reminders` Node:**
```json
{
  "reminder_id_1": {
    "title": "Math Test",
    "description": "Chapter 1-3",
    "category": "test",
    "dateTime": "2025-12-25T10:00:00.000",
    "targetClassName": "Y3 MCsE",
    "createdBy": "user_uid",
    "isDone": false
  }
}
```

**`users` Node:**
```json
{
  "user_uid_1": {
    "email": "chief@school.edu",
    "role": "chief", 
    "status": "approved",
    "className": "Y3 MCsE"
  }
}
```

## 5. Conclusion
**ClassMate Reminders** delivers a robust, user-centric solution for academic management. By automating cleanup, segregating critical alerts from daily tasks, and providing role-based tools, it significantly reduces the cognitive load on students and administrative overhead for representatives.
