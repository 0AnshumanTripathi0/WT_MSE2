import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../model/checklist_item.dart';
import '../provider/checklist_provider.dart';

class ChecklistSection extends StatelessWidget {
  const ChecklistSection({super.key, required this.items, required this.onChanged});

  final List<ChecklistItem> items;
  final ValueChanged<List<ChecklistItem>> onChanged;

  Future<void> _addItemDialog(BuildContext context, ChecklistProvider provider) async {
    final controller = TextEditingController();
    final value = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add checklist item'),
        content: TextField(controller: controller, decoration: const InputDecoration(hintText: 'Item name')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text.trim()), child: const Text('Add')),
        ],
      ),
    );
    if (value != null && value.isNotEmpty) provider.addItem(value);
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ChecklistProvider(initialItems: items, onChanged: onChanged),
      child: Consumer<ChecklistProvider>(
        builder: (context, provider, _) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  FilledButton.icon(
                    onPressed: () => _addItemDialog(context, provider),
                    icon: const Icon(Icons.add),
                    label: const Text('Add item'),
                  ),
                  const SizedBox(width: 12),
                  Text('${provider.items.where((e) => e.done).length}/${provider.items.length} done',
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                ],
              ),
              const SizedBox(height: 12),
              if (provider.items.isEmpty)
                const _EmptySection(label: 'No checklist items yet')
              else
                ...List.generate(provider.items.length, (index) {
                  final item = provider.items[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Card(
                      child: CheckboxListTile(
                        value: item.done,
                        onChanged: (_) => provider.toggle(index),
                        title: Text(item.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                        secondary: IconButton(
                          icon: const Icon(Icons.delete_outline_rounded),
                          onPressed: () => provider.removeAt(index),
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
