import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../models/reminder_model.dart';
import '../../providers/app_providers.dart';
import '../../utils/constants.dart';

class ReminderDetailScreen extends ConsumerStatefulWidget {
  final ReminderModel reminder;

  const ReminderDetailScreen({super.key, required this.reminder});

  @override
  ConsumerState<ReminderDetailScreen> createState() =>
      _ReminderDetailScreenState();
}

class _ReminderDetailScreenState extends ConsumerState<ReminderDetailScreen> {
  final _commentController = TextEditingController();
  bool _isSubmitting = false;

  // Edit form state
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descController;
  late ReminderCategory _category;
  late DateTime _selectedDate;
  late TimeOfDay _selectedTime;
  late bool _allowComments;
  late bool _allowReactions;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.reminder.title);
    _descController = TextEditingController(text: widget.reminder.description);
    _category = widget.reminder.category;
    _selectedDate = widget.reminder.dateTime;
    _selectedTime = TimeOfDay.fromDateTime(_selectedDate);
    _allowComments = widget.reminder.allowComments;
    _allowReactions = widget.reminder.allowReactions;
  }

  Future<void> _addComment() async {
    if (_commentController.text.trim().isEmpty) return;
    setState(() => _isSubmitting = true);
    try {
      final comment = CommentModel(
        id: '',
        text: _commentController.text.trim(),
        timestamp: DateTime.now(),
        userName:
            ref.read(userDataProvider).value?.email.split('@')[0] ?? 'Student',
      );
      await ref
          .read(databaseServiceProvider)
          .addComment(widget.reminder.id, comment);
      _commentController.clear();
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Comment added!')));
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _addReaction(String emoji) async {
    final allReminders = ref.read(remindersStreamProvider).value ?? [];
    final currentReminder = allReminders.firstWhere(
      (r) => r.id == widget.reminder.id,
      orElse: () => widget.reminder,
    );
    final currentReactions = Map<String, int>.from(currentReminder.reactions);
    currentReactions[emoji] = (currentReactions[emoji] ?? 0) + 1;
    try {
      await ref
          .read(databaseServiceProvider)
          .updateReactions(widget.reminder.id, currentReactions);
    } catch (e) {}
  }

  Future<void> _saveEdit() async {
    if (!_formKey.currentState!.validate()) return;
    final finalDateTime = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    final updated = ReminderModel(
      id: widget.reminder.id,
      title: _titleController.text.trim(),
      description: _descController.text.trim(),
      category: _category,
      dateTime: finalDateTime,
      createdBy: widget.reminder.createdBy,
      createdByEmail: widget.reminder.createdByEmail,
      createdByClass: widget.reminder.createdByClass,
      targetClassName: widget.reminder.targetClassName,
      allowComments: _allowComments,
      allowReactions: _allowReactions,
    );

    try {
      await ref.read(databaseServiceProvider).updateReminder(updated);
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Updated successfully!')));
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to update: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(userDataProvider).value;
    final isOwner =
        user?.isAdmin == true || widget.reminder.createdBy == user?.uid;

    final allReminders = ref.watch(remindersStreamProvider).value ?? [];
    final currentReminder = allReminders.firstWhere(
      (r) => r.id == widget.reminder.id,
      orElse: () => widget.reminder,
    );

    if (!isOwner) {
      return Scaffold(
        appBar: AppBar(title: const Text('Reminder Details')),
        body: _buildDetailsTab(currentReminder, isOwner),
      );
    }

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Management'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.comment_rounded), text: 'Discussion'),
              Tab(icon: Icon(Icons.edit_rounded), text: 'Edit Info'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildDetailsTab(currentReminder, isOwner),
            _buildEditTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailsTab(ReminderModel currentReminder, bool isOwner) {
    final color = AppConstants.getCategoryColor(currentReminder.category);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              AppConstants.getCategoryName(
                currentReminder.category,
              ).toUpperCase(),
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            currentReminder.title,
            style: GoogleFonts.outfit(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(
                Icons.event_note_rounded,
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                DateFormat(
                  'EEEE, MMM d, yyyy',
                ).format(currentReminder.dateTime),
                style: TextStyle(
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withOpacity(0.6),
                  fontSize: 16,
                ),
              ),
              const SizedBox(width: 16),
              Icon(
                Icons.access_time_filled_rounded,
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                DateFormat('hh:mm a').format(currentReminder.dateTime),
                style: TextStyle(
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withOpacity(0.6),
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Theme.of(
                context,
              ).colorScheme.surfaceVariant.withOpacity(0.3),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.grey.withOpacity(0.1)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  currentReminder.description,
                  style: TextStyle(
                    fontSize: 16,
                    height: 1.5,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                if (currentReminder.createdByEmail != null) ...[
                  Divider(
                    height: 32,
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withOpacity(0.1),
                  ),
                  Row(
                    children: [
                      Icon(
                        Icons.person_outline,
                        size: 14,
                        color: Theme.of(
                          context,
                        ).colorScheme.onSurface.withOpacity(0.6),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Created by: ${currentReminder.createdByEmail}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(
                            context,
                          ).colorScheme.onSurface.withOpacity(0.6),
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                      if (currentReminder.createdByClass != null)
                        Text(
                          ' (${currentReminder.createdByClass})',
                          style: TextStyle(
                            fontSize: 12,
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurface.withOpacity(0.6),
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 32),
          if (currentReminder.allowReactions || isOwner) ...[
            Text(
              'Reactions',
              style: GoogleFonts.outfit(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              children: [
                _ReactionButton(
                  emoji: '👍',
                  count: currentReminder.reactions['👍'] ?? 0,
                  onTap: () => _addReaction('👍'),
                ),
                _ReactionButton(
                  emoji: '❤️',
                  count: currentReminder.reactions['❤️'] ?? 0,
                  onTap: () => _addReaction('❤️'),
                ),
                _ReactionButton(
                  emoji: '🔥',
                  count: currentReminder.reactions['🔥'] ?? 0,
                  onTap: () => _addReaction('🔥'),
                ),
                _ReactionButton(
                  emoji: '🎓',
                  count: currentReminder.reactions['🎓'] ?? 0,
                  onTap: () => _addReaction('🎓'),
                ),
              ],
            ),
            const SizedBox(height: 32),
          ],
          if (currentReminder.allowComments || isOwner) ...[
            Text(
              'Comments (${currentReminder.comments.length})',
              style: GoogleFonts.outfit(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            if (currentReminder.allowComments) _buildCommentInput(),
            const SizedBox(height: 24),
            _buildCommentsList(currentReminder),
          ],
        ],
      ),
    );
  }

  Widget _buildCommentInput() {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _commentController,
            decoration: InputDecoration(
              hintText: 'Add a short comment...',
              filled: true,
              fillColor: Colors.grey[100],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 0,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        IconButton(
          onPressed: _isSubmitting ? null : _addComment,
          icon: _isSubmitting
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.send_rounded, color: Colors.deepPurple),
        ),
      ],
    );
  }

  Widget _buildCommentsList(ReminderModel currentReminder) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: currentReminder.comments.length,
      itemBuilder: (context, index) {
        final comment = currentReminder
            .comments[currentReminder.comments.length - 1 - index];
        final currentUser = ref.watch(userDataProvider).value;
        final canManage =
            currentUser?.isAdmin == true ||
            currentReminder.createdBy == currentUser?.uid;

        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                backgroundColor: Colors.deepPurple.withOpacity(0.1),
                radius: 18,
                child: Text(
                  comment.userName[0].toUpperCase(),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.deepPurple,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          comment.userName,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          DateFormat('hh:mm a').format(comment.timestamp),
                          style: TextStyle(
                            color: Colors.grey[500],
                            fontSize: 11,
                          ),
                        ),
                        const Spacer(),
                        if (canManage) ...[
                          IconButton(
                            icon: const Icon(
                              Icons.edit_outlined,
                              size: 16,
                              color: Colors.blue,
                            ),
                            onPressed: () =>
                                _editComment(comment.id, comment.text),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            icon: const Icon(
                              Icons.delete_outline,
                              size: 16,
                              color: Colors.red,
                            ),
                            onPressed: () => _deleteComment(comment.id),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(comment.text, style: const TextStyle(fontSize: 14)),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEditTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Title',
                border: OutlineInputBorder(),
              ),
              validator: (val) => val?.isEmpty ?? true ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descController,
              decoration: const InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
              validator: (val) => val?.isEmpty ?? true ? 'Required' : null,
            ),
            const SizedBox(height: 24),
            const Text(
              'Category',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: ReminderCategory.values.map((cat) {
                final isSelected = _category == cat;
                final color = AppConstants.getCategoryColor(cat);
                return ChoiceChip(
                  label: Text(
                    AppConstants.getCategoryName(cat).toUpperCase(),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? Colors.white : color,
                    ),
                  ),
                  selected: isSelected,
                  onSelected: (selected) {
                    if (selected) setState(() => _category = cat);
                  },
                  selectedColor: color,
                  backgroundColor: color.withOpacity(0.05),
                  showCheckmark: false,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 16),
            const Text(
              'Engagement Settings',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SwitchListTile(
              title: const Text('Allow Comments'),
              value: _allowComments,
              onChanged: (val) => setState(() => _allowComments = val),
            ),
            SwitchListTile(
              title: const Text('Allow Reactions'),
              value: _allowReactions,
              onChanged: (val) => setState(() => _allowReactions = val),
            ),
            const SizedBox(height: 24),
            ListTile(
              title: const Text('Date'),
              subtitle: Text(
                DateFormat('EEE, MMM d, yyyy').format(_selectedDate),
              ),
              trailing: const Icon(Icons.calendar_today),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _selectedDate,
                  firstDate: DateTime.now().subtract(const Duration(days: 365)),
                  lastDate: DateTime(2101),
                );
                if (picked != null) setState(() => _selectedDate = picked);
              },
            ),
            const SizedBox(height: 16),
            ListTile(
              title: const Text('Time'),
              subtitle: Text(_selectedTime.format(context)),
              trailing: const Icon(Icons.access_time),
              onTap: () async {
                final picked = await showTimePicker(
                  context: context,
                  initialTime: _selectedTime,
                );
                if (picked != null) setState(() => _selectedTime = picked);
              },
            ),
            const SizedBox(height: 48),
            ElevatedButton(
              onPressed: _saveEdit,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text(
                'Update Reminder',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _editComment(String commentId, String currentText) async {
    final controller = TextEditingController(text: currentText);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Comment'),
        content: TextField(controller: controller, autofocus: true),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              await ref
                  .read(databaseServiceProvider)
                  .updateComment(
                    widget.reminder.id,
                    commentId,
                    controller.text.trim(),
                  );
              if (mounted) Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteComment(String commentId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Comment?'),
        content: const Text('Are you sure?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed == true)
      await ref
          .read(databaseServiceProvider)
          .deleteComment(widget.reminder.id, commentId);
  }
}

class _ReactionButton extends StatelessWidget {
  final String emoji;
  final int count;
  final VoidCallback onTap;
  const _ReactionButton({
    required this.emoji,
    required this.count,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: count > 0
              ? Colors.deepPurple.withOpacity(0.05)
              : Colors.grey[100],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: count > 0
                ? Colors.deepPurple.withOpacity(0.2)
                : Colors.transparent,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 16)),
            if (count > 0) ...[
              const SizedBox(width: 4),
              Text(
                count.toString(),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Colors.deepPurple,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
