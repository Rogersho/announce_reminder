import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/app_providers.dart';
import '../../models/reminder_model.dart';

class AdminPortalScreen extends ConsumerWidget {
  const AdminPortalScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Admin Portal',
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
      ),
      body: StreamBuilder<List<UserModel>>(
        stream: ref.watch(databaseServiceProvider).getUsers(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final users = snapshot.data?.where((u) => u.isChief).toList() ?? [];

          if (users.isEmpty) {
            return const Center(child: Text('No Class Chiefs found.'));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: users.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final user = users[index];
              return _ChiefCard(user: user);
            },
          );
        },
      ),
    );
  }
}

class _ChiefCard extends ConsumerWidget {
  final UserModel user;
  const _ChiefCard({required this.user});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Color statusColor = Colors.orange;
    if (user.isApproved) statusColor = Colors.green;
    if (user.isSuspended) statusColor = Colors.red;

    return Card(
      color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.05),
        ),
      ),
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: statusColor.withOpacity(0.1),
                  child: Icon(Icons.person, color: statusColor),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.email,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      Text(
                        user.className ?? 'No Class',
                        style: TextStyle(
                          color: Theme.of(
                            context,
                          ).colorScheme.onSurface.withOpacity(0.6),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    user.status.toUpperCase(),
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 10,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (user.isPending)
                  TextButton.icon(
                    onPressed: () => ref
                        .read(databaseServiceProvider)
                        .updateUserStatus(user.uid, 'approved'),
                    icon: const Icon(
                      Icons.check_circle_outline,
                      color: Colors.green,
                      size: 18,
                    ),
                    label: const Text(
                      'Approve',
                      style: TextStyle(color: Colors.green),
                    ),
                  ),
                if (user.isApproved)
                  TextButton.icon(
                    onPressed: () => ref
                        .read(databaseServiceProvider)
                        .updateUserStatus(user.uid, 'suspended'),
                    icon: const Icon(
                      Icons.block,
                      color: Colors.orange,
                      size: 18,
                    ),
                    label: const Text(
                      'Suspend',
                      style: TextStyle(color: Colors.orange),
                    ),
                  ),
                if (user.isSuspended)
                  TextButton.icon(
                    onPressed: () => ref
                        .read(databaseServiceProvider)
                        .updateUserStatus(user.uid, 'approved'),
                    icon: const Icon(
                      Icons.restore,
                      color: Colors.blue,
                      size: 18,
                    ),
                    label: const Text(
                      'Restore',
                      style: TextStyle(color: Colors.blue),
                    ),
                  ),
                TextButton.icon(
                  onPressed: () => _showEditDialog(context, ref),
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text('Edit Class'),
                ),
                IconButton(
                  onPressed: () => _confirmDelete(context, ref),
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showEditDialog(BuildContext context, WidgetRef ref) {
    final controller = TextEditingController(text: user.className);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Update Class Name'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'e.g. Y3 MCsE'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              ref
                  .read(databaseServiceProvider)
                  .updateUserClass(user.uid, controller.text.trim());
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Chief?'),
        content: const Text(
          'This will permanently delete this account and ALL reminders created by them. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              ref.read(databaseServiceProvider).deleteUser(user.uid);
              Navigator.pop(context);
            },
            child: const Text(
              'Delete ALL',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}
