import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../models/reminder_model.dart';
import '../../providers/app_providers.dart';
import '../../utils/constants.dart';
import '../../widgets/reminder_card.dart';

class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
  }

  List<ReminderModel> _getRemindersForDay(
    DateTime day,
    List<ReminderModel> reminders,
  ) {
    return reminders.where((r) => isSameDay(r.dateTime, day)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final reminders = ref.watch(remindersStreamProvider).value ?? [];
    final userAsync = ref.watch(userDataProvider);
    final isChief = userAsync.value?.isChief ?? false;

    return Scaffold(
      appBar: AppBar(title: const Text('Interactive Calendar')),
      body: Column(
        children: [
          TableCalendar<ReminderModel>(
            firstDay: DateTime.utc(2020, 1, 1),
            lastDay: DateTime.utc(2030, 12, 31),
            focusedDay: _focusedDay,
            calendarFormat: _calendarFormat,
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
            onDaySelected: (selectedDay, focusedDay) {
              if (!isSameDay(_selectedDay, selectedDay)) {
                setState(() {
                  _selectedDay = selectedDay;
                  _focusedDay = focusedDay;
                });
              }
            },
            onFormatChanged: (format) {
              if (_calendarFormat != format) {
                setState(() => _calendarFormat = format);
              }
            },
            onPageChanged: (focusedDay) {
              _focusedDay = focusedDay;
            },
            eventLoader: (day) => _getRemindersForDay(day, reminders),
            calendarStyle: const CalendarStyle(
              markersMaxCount: 4,
              markerDecoration: BoxDecoration(
                color: Colors.deepPurple,
                shape: BoxShape.circle,
              ),
            ),
            calendarBuilders: CalendarBuilders(
              markerBuilder: (context, day, events) {
                if (events.isEmpty) return const SizedBox.shrink();
                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: events.take(4).map((event) {
                    return Container(
                      width: 7,
                      height: 7,
                      margin: const EdgeInsets.symmetric(horizontal: 0.5),
                      decoration: BoxDecoration(
                        color: AppConstants.getCategoryColor(event.category),
                        shape: BoxShape.circle,
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ),
          const Divider(),
          Expanded(
            child: _selectedDay == null
                ? const Center(child: Text('Select a day to view reminders'))
                : Builder(
                    builder: (context) {
                      final dayReminders = _getRemindersForDay(
                        _selectedDay!,
                        reminders,
                      );
                      if (dayReminders.isEmpty) {
                        return const Center(
                          child: Text('No reminders for this day'),
                        );
                      }
                      return ListView.builder(
                        itemCount: dayReminders.length,
                        itemBuilder: (context, index) {
                          return ReminderCard(
                            reminder: dayReminders[index],
                            isAdmin: isChief,
                            onDelete: () => ref
                                .read(databaseServiceProvider)
                                .deleteReminder(dayReminders[index].id),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
