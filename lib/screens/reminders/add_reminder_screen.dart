import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/reminder_model.dart';
import '../../providers/app_providers.dart';
import '../../utils/constants.dart';

class AddReminderScreen extends ConsumerStatefulWidget {
  final ReminderModel? reminder;

  const AddReminderScreen({super.key, this.reminder});

  @override
  ConsumerState<AddReminderScreen> createState() => _AddReminderScreenState();
}

class _AddReminderScreenState extends ConsumerState<AddReminderScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descController;
  late ReminderCategory _category;
  late DateTime _selectedDate;
  late TimeOfDay _selectedTime;
  bool _allowComments = true;
  bool _allowReactions = true;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.reminder?.title);
    _descController = TextEditingController(text: widget.reminder?.description);
    _category = widget.reminder?.category ?? ReminderCategory.assignment;
    _selectedDate = widget.reminder?.dateTime ?? DateTime.now();
    _selectedTime = TimeOfDay.fromDateTime(_selectedDate);
    _allowComments = widget.reminder?.allowComments ?? true;
    _allowReactions = widget.reminder?.allowReactions ?? true;
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2101),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null) setState(() => _selectedTime = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final finalDateTime = _category == ReminderCategory.announcement
        ? DateTime(2100) // Does not expire
        : DateTime(
            _selectedDate.year,
            _selectedDate.month,
            _selectedDate.day,
            _selectedTime.hour,
            _selectedTime.minute,
          );

    final user = ref.read(authStateProvider).value;
    if (user == null) return;

    final reminder = ReminderModel(
      id: widget.reminder?.id ?? '',
      title: _titleController.text.trim(),
      description: _descController.text.trim(),
      category: _category,
      dateTime: finalDateTime,
      createdBy: user.uid,
      createdByEmail: user.email,
      createdByClass: user.className,
      targetClassName: user.className,
      allowComments: _allowComments,
      allowReactions: _allowReactions,
    );

    try {
      if (widget.reminder == null) {
        await ref.read(databaseServiceProvider).addReminder(reminder);
      } else {
        await ref.read(databaseServiceProvider).updateReminder(reminder);
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to save: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          widget.reminder == null ? 'Create Reminder' : 'Edit Reminder',
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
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
                validator: (val) =>
                    val == null || val.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descController,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
                validator: (val) =>
                    val == null || val.isEmpty ? 'Required' : null,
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
                children: ReminderCategory.values
                    .where((cat) {
                      // Only allow Admins to select Announcement
                      if (cat == ReminderCategory.announcement) {
                        final user = ref.read(userDataProvider).value;
                        return user?.isAdmin ?? false;
                      }
                      return true;
                    })
                    .map((cat) {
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
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(color: color.withOpacity(0.1)),
                        ),
                        showCheckmark: false,
                      );
                    })
                    .toList(),
              ),
              const SizedBox(height: 24),
              if (_category != ReminderCategory.announcement) ...[
                ListTile(
                  title: const Text('Date'),
                  subtitle: Text(
                    DateFormat('EEE, MMM d, yyyy').format(_selectedDate),
                  ),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: _pickDate,
                  tileColor: Colors.grey.withOpacity(0.05),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                const SizedBox(height: 16),
                ListTile(
                  title: const Text('Time'),
                  subtitle: Text(_selectedTime.format(context)),
                  trailing: const Icon(Icons.access_time),
                  onTap: _pickTime,
                  tileColor: Colors.grey.withOpacity(0.05),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                const SizedBox(height: 24),
              ],
              const Divider(),
              const SizedBox(height: 16),
              const Text(
                'Engagement Settings',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SwitchListTile(
                title: const Text('Allow Comments'),
                subtitle: const Text('Students can add comments'),
                value: _allowComments,
                onChanged: (val) => setState(() => _allowComments = val),
              ),
              SwitchListTile(
                title: const Text('Allow Reactions'),
                subtitle: const Text('Students can add emoji reactions'),
                value: _allowReactions,
                onChanged: (val) => setState(() => _allowReactions = val),
              ),
              const SizedBox(height: 48),
              ElevatedButton(
                onPressed: _save,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 4,
                ),
                child: const Text(
                  'Confirm & Save',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
