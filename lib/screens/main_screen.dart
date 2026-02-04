import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/app_providers.dart';
import '../models/reminder_model.dart';
import 'dashboard/dashboard_screen.dart';
import 'calendar/calendar_screen.dart';
import 'admin/admin_portal_screen.dart';
import 'settings/profile_screen.dart';
import 'package:intl/intl.dart';

class MainScreen extends ConsumerStatefulWidget {
  const MainScreen({super.key});

  @override
  ConsumerState<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends ConsumerState<MainScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(userDataProvider).value;
    final isAdmin = user?.isAdmin ?? false;
    final isChief = user?.isChief ?? false;

    // Build tabs based on role
    final List<Map<String, dynamic>> tabs = [
      {
        'label': 'Home',
        'icon': Icons.home_rounded,
        'screen': const DashboardScreen(heroTag: 'home_fab'),
      },
      {
        'label': 'Calendar',
        'icon': Icons.calendar_month_rounded,
        'screen': const CalendarScreen(),
      },
      {
        'label': 'Alerts',
        'icon': Icons.campaign_rounded,
        'screen': const DashboardScreen(
          initialCategory: ReminderCategory.announcement,
          heroTag: 'alerts_fab',
        ),
      },
    ];

    if (isAdmin) {
      tabs.add({
        'label': 'Admin',
        'icon': Icons.admin_panel_settings_rounded,
        'screen': const AdminPortalScreen(),
      });
    }

    if (isChief || isAdmin) {
      tabs.add({
        'label': 'Profile',
        'icon': Icons.person_rounded,
        'screen': const ProfileScreen(),
      });
    } else {
      // Guest/Student still needs a way to log in or see profile if logged in
      tabs.add({
        'label': 'Settings',
        'icon': Icons.settings_rounded,
        'screen': const ProfileScreen(),
      });
    }

    // Auto-schedule notifications for new reminders
    ref.listen(remindersStreamProvider, (previous, next) {
      if (next.hasValue) {
        final reminders = next.value!;
        final notifiedIds = ref.read(activeNotificationsProvider);
        final newNotifiedIds = Set<String>.from(notifiedIds);
        final notifier = ref.read(notificationServiceProvider);

        for (final r in reminders) {
          if (!notifiedIds.contains(r.id) &&
              r.dateTime.isAfter(DateTime.now())) {
            notifier.scheduleNotification(
              r.id.hashCode,
              'Reminder: ${r.title}',
              'Coming up at ${DateFormat('hh:mm a').format(r.dateTime)}',
              r.dateTime,
            );
            newNotifiedIds.add(r.id);
          }
        }
        ref.read(activeNotificationsProvider.notifier).state = newNotifiedIds;
      }
    });

    // Ensure index is valid after role changes
    if (_selectedIndex >= tabs.length) {
      _selectedIndex = 0;
    }

    return Scaffold(
      body: tabs[_selectedIndex]['screen'] as Widget,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (index) => setState(() => _selectedIndex = index),
          type: BottomNavigationBarType.fixed,
          selectedItemColor: Colors.deepPurple,
          unselectedItemColor: Colors.grey,
          showUnselectedLabels: true,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
          items: tabs
              .map(
                (t) => BottomNavigationBarItem(
                  icon: Icon(t['icon'] as IconData),
                  label: t['label'] as String,
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}
