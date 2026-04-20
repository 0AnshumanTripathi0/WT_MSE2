import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/id.dart';
import '../../../core/services/notification_service.dart';
import '../model/trip_reminder.dart';
import '../provider/reminders_provider.dart';

class RemindersSection extends StatelessWidget {
  const RemindersSection({super.key, required this.reminders, required this.onChanged});

  final List<TripReminder> reminders;
  final ValueChanged<List<TripReminder>> onChanged;

  Future<void> _addReminderDialog(BuildContext context, RemindersProvider provider) async {
    await NotificationService.requestPermission();
    final titleController = TextEditingController();
    DateTime selectedDate = DateTime.now().add(const Duration(days: 1));
    TimeOfDay selectedTime = const TimeOfDay(hour: 9, minute: 0);

    final created = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('Add reminder'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: titleController, decoration: const InputDecoration(labelText: 'Title')),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final date = await showDatePicker(
                            context: context,
                            firstDate: DateTime.now().subtract(const Duration(days: 1)),
                            lastDate: DateTime.now().add(const Duration(days: 730)),
                            initialDate: selectedDate,
                          );
                          if (date != null) setState(() => selectedDate = date);
                        },
                        icon: const Icon(Icons.calendar_month_outlined),
                        label: Text(DateFormat('dd MMM').format(selectedDate)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final time = await showTimePicker(context: context, initialTime: selectedTime);
                          if (time != null) setState(() => selectedTime = time);
                        },
                        icon: const Icon(Icons.access_time_rounded),
                        label: Text(selectedTime.format(context)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
              FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Add')),
            ],
          );
        },
      ),
    );

    if (created == true && titleController.text.trim().isNotEmpty) {
      final dueAt = DateTime(selectedDate.year, selectedDate.month, selectedDate.day, selectedTime.hour, selectedTime.minute);
      provider.addReminder(TripReminder(id: newId(), title: titleController.text.trim(), dueAt: dueAt, done: false));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => RemindersProvider(initialReminders: reminders, onChanged: onChanged),
      child: Consumer<RemindersProvider>(
        builder: (context, provider, _) {
          final pending = provider.reminders.where((r) => !r.done).toList();
          final dueSoon = pending.where((r) => r.dueAt.isBefore(DateTime.now().add(const Duration(days: 2)))).length;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFFDBEAFE), Color(0xFFE0F2FE)]),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.alarm_rounded),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        provider.reminders.isEmpty
                            ? 'Add reminders to keep bookings and packing dates visible.'
                            : '$dueSoon due soon • ${pending.length} pending',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  FilledButton.icon(
                    onPressed: () => _addReminderDialog(context, provider),
                    icon: const Icon(Icons.add),
                    label: const Text('Add reminder'),
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton.icon(
                    onPressed: () => NotificationService.requestPermission(),
                    icon: const Icon(Icons.notifications_active_outlined),
                    label: const Text('Enable notifications'),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text('${provider.reminders.length} reminder(s)', style: const TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (provider.reminders.isEmpty)
                const _EmptySection(label: 'No reminders yet')
              else
                ...List.generate(provider.reminders.length, (index) {
                  final reminder = provider.reminders[index];
                  final isPast = reminder.dueAt.isBefore(DateTime.now());
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: reminder.done ? const Color(0xFFD1FAE5) : const Color(0xFFE0F2FE),
                          child: Icon(reminder.done ? Icons.check_rounded : Icons.alarm_rounded),
                        ),
                        title: Text(reminder.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Text('${DateFormat('dd MMM yyyy, hh:mm a').format(reminder.dueAt)}${isPast && !reminder.done ? ' • overdue' : ''}'),
                        trailing: Wrap(
                          spacing: 4,
                          children: [
                            IconButton(
                              tooltip: 'Toggle done',
                              icon: Icon(reminder.done ? Icons.undo_rounded : Icons.check_circle_outline_rounded),
                              onPressed: () => provider.toggleDone(index),
                            ),
                            IconButton(
                              tooltip: 'Remove',
                              icon: const Icon(Icons.delete_outline_rounded),
                              onPressed: () => provider.removeAt(index),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
            ],
          );
        },
      ),
    );
  }
}

class _EmptySection extends StatelessWidget {
  const _EmptySection({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Text(label, style: const TextStyle(color: Colors.black54)),
    );
  }
}
