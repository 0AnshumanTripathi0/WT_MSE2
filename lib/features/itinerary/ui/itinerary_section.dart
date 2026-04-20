import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../model/itinerary_day.dart';
import '../provider/itinerary_provider.dart';

class ItinerarySection extends StatelessWidget {
  const ItinerarySection({super.key, required this.days, required this.onChanged});

  final List<ItineraryDay> days;
  final ValueChanged<List<ItineraryDay>> onChanged;

  Future<void> _addDayDialog(BuildContext context, ItineraryProvider provider) async {
    final titleController = TextEditingController();
    final activityController = TextEditingController();
    final title = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add itinerary day'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleController, decoration: const InputDecoration(labelText: 'Day title')),
            const SizedBox(height: 12),
            TextField(
              controller: activityController,
              decoration: const InputDecoration(labelText: 'Activities (comma separated)'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, titleController.text.trim()), child: const Text('Add')),
        ],
      ),
    );

    if (title != null && title.isNotEmpty) {
      final activities = activityController.text
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
      provider.addDay(title: title, activities: activities);
    }
  }

  Future<void> _addActivityDialog(BuildContext context, ItineraryProvider provider, int index) async {
    final controller = TextEditingController();
    final value = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add activity'),
        content: TextField(controller: controller, decoration: const InputDecoration(hintText: 'Activity')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text.trim()), child: const Text('Add')),
        ],
      ),
    );
    if (value != null && value.isNotEmpty) provider.addActivity(index, value);
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ItineraryProvider(
        initialDays: days,
        onChanged: onChanged,
      ),
      child: Consumer<ItineraryProvider>(
        builder: (context, provider, _) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  FilledButton.icon(
                    onPressed: () => _addDayDialog(context, provider),
                    icon: const Icon(Icons.add),
                    label: const Text('Add day'),
                  ),
                  const SizedBox(width: 12),
                  Text('${provider.days.length} day(s)', style: const TextStyle(fontWeight: FontWeight.w700)),
                ],
              ),
              const SizedBox(height: 12),
              if (provider.days.isEmpty)
                const _EmptySection(label: 'No itinerary days yet')
              else
                ...List.generate(provider.days.length, (index) {
                  final day = provider.days[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Card(
                      child: ExpansionTile(
                        title: Text('Day ${day.dayNumber}: ${day.title}', style: const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Text('${day.activities.length} activity(s)'),
                        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline_rounded),
                          onPressed: () => provider.removeDay(index),
                        ),
                        children: [
                          ...day.activities.asMap().entries.map(
                                (entry) => Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: ListTile(
                                    contentPadding: EdgeInsets.zero,
                                    leading: const Icon(Icons.fiber_manual_record_rounded, size: 18),
                                    title: Text(entry.value),
                                    trailing: IconButton(
                                      icon: const Icon(Icons.close_rounded),
                                      onPressed: () => provider.removeActivity(index, entry.key),
                                    ),
                                  ),
                                ),
                              ),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton.icon(
                              onPressed: () => _addActivityDialog(context, provider, index),
                              icon: const Icon(Icons.add_circle_outline_rounded),
                              label: const Text('Add activity'),
                            ),
                          ),
                        ],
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
