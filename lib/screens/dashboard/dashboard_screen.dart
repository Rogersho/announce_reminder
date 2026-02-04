import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/app_providers.dart';
import '../../models/reminder_model.dart';
import '../../widgets/reminder_card.dart';
import '../reminders/add_reminder_screen.dart';
import '../reminders/reminder_detail_screen.dart';

import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:google_fonts/google_fonts.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  final ReminderCategory? initialCategory;
  final String heroTag;
  const DashboardScreen({
    super.key,
    this.initialCategory,
    this.heroTag = 'dash_fab',
  });

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    // Always set the provider to the initial category (or null for Home)
    Future.microtask(() {
      ref.read(categoryFilterProvider.notifier).state = widget.initialCategory;
    });
  }

  void _shareReminders(List<ReminderModel> reminders) {
    if (reminders.isEmpty) return;
    final text = reminders
        .map(
          (r) =>
              "${r.title}\n${r.description}\n${DateFormat('EEE, MMM d, yyyy - hh:mm a').format(r.dateTime)}\nCategory: ${r.category.name.toUpperCase()}\n",
        )
        .join('\n---\n');
    Share.share('ClassMate Reminders:\n\n$text');
  }

  @override
  Widget build(BuildContext context) {
    final filteredReminders = ref.watch(filteredRemindersProvider);
    final user = ref.watch(userDataProvider).value;
    final isChief = user?.isChief ?? false;
    final isAdmin = user?.isAdmin ?? false;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.initialCategory == ReminderCategory.announcement
              ? 'Announcements'
              : 'Reminders',
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: Icon(
              ref.watch(themeModeProvider) == ThemeMode.dark
                  ? Icons.light_mode_rounded
                  : Icons.dark_mode_rounded,
            ),
            onPressed: () => ref.read(themeModeProvider.notifier).toggle(),
          ),
          IconButton(
            icon: const Icon(Icons.share_rounded),
            onPressed: () => _shareReminders(filteredReminders),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildAnnouncementBanner(ref),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              onChanged: (val) =>
                  ref.read(searchQueryProvider.notifier).state = val,
              decoration: InputDecoration(
                hintText: 'Search...',
                hintStyle: TextStyle(
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withOpacity(0.5),
                ),
                prefixIcon: Icon(
                  Icons.search,
                  color: Theme.of(context).colorScheme.primary,
                ),
                filled: true,
                fillColor: Theme.of(
                  context,
                ).colorScheme.surfaceVariant.withOpacity(0.5),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 20),
              ),
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
            ),
          ),
          if (widget.initialCategory == null)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _FilterChip(label: 'All', category: null),
                  const SizedBox(width: 8),
                  _FilterChip(label: 'CAT', category: ReminderCategory.cat),
                  const SizedBox(width: 8),
                  _FilterChip(label: 'Quiz', category: ReminderCategory.quiz),
                  const SizedBox(width: 8),
                  _FilterChip(label: 'Test', category: ReminderCategory.test),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: 'Assign',
                    category: ReminderCategory.assignment,
                  ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          Consumer(
            builder: (context, ref, child) {
              final classes = ref.watch(availableClassesProvider);
              // Hide class filters if on Alerts tab (Announcements only)
              if (classes.isEmpty ||
                  widget.initialCategory == ReminderCategory.announcement)
                return const SizedBox.shrink();
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    const _ClassFilter(label: 'All Classes', className: null),
                    ...classes.map(
                      (c) => Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: _ClassFilter(label: c, className: c),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 8),
          Expanded(
            child: filteredReminders.isEmpty
                ? const Center(child: Text('Empty here...'))
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 80),
                    itemCount: filteredReminders.length,
                    itemBuilder: (context, index) {
                      final reminder = filteredReminders[index];
                      final canEdit =
                          (isChief && reminder.createdBy == user?.uid) ||
                          isAdmin;
                      return ReminderCard(
                        reminder: reminder,
                        isAdmin: canEdit,
                        onDelete: () => ref
                            .read(databaseServiceProvider)
                            .deleteReminder(reminder.id),
                        onToggleDone: () => ref
                            .read(doneRemindersProvider.notifier)
                            .toggleDone(reminder.id),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                ReminderDetailScreen(reminder: reminder),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: (isChief || isAdmin)
          ? FloatingActionButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddReminderScreen()),
              ),
              heroTag: widget.heroTag,
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  Widget _buildAnnouncementBanner(WidgetRef ref) {
    if (widget.initialCategory != null) return const SizedBox.shrink();

    final latestAnnouncement = ref.watch(latestAnnouncementProvider);
    final dismissedIds = ref.watch(dismissedAnnouncementsProvider);

    if (latestAnnouncement == null ||
        dismissedIds.contains(latestAnnouncement.id)) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.deepPurple.shade900, Colors.deepPurple.shade700],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.deepPurple.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.campaign, color: Colors.white, size: 16),
                    SizedBox(width: 4),
                    Text(
                      'ANNOUNCEMENT',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () {
                  ref
                      .read(dismissedAnnouncementsProvider.notifier)
                      .dismiss(latestAnnouncement.id);
                },
                child: Icon(
                  Icons.close,
                  color: Colors.white.withOpacity(0.8),
                  size: 20,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            latestAnnouncement.title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            latestAnnouncement.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends ConsumerWidget {
  final String label;
  final ReminderCategory? category;
  const _FilterChip({required this.label, this.category});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSelected = ref.watch(categoryFilterProvider) == category;
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          color: isSelected
              ? Colors.white
              : Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      selected: isSelected,
      onSelected: (selected) =>
          ref.read(categoryFilterProvider.notifier).state = selected
          ? category
          : null,
      selectedColor: Theme.of(context).colorScheme.primary,
      backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }
}

class _ClassFilter extends ConsumerWidget {
  final String label;
  final String? className;
  const _ClassFilter({required this.label, this.className});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSelected = ref.watch(classFilterProvider) == className;
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          color: isSelected
              ? Colors.white
              : Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
          fontSize: 12,
        ),
      ),
      selected: isSelected,
      onSelected: (selected) => ref.read(classFilterProvider.notifier).state =
          selected ? className : null,
      selectedColor: Colors.blueGrey,
      backgroundColor: Theme.of(
        context,
      ).colorScheme.surfaceVariant.withOpacity(0.5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }
}
