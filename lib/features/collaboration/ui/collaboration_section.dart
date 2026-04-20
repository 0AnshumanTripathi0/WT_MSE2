
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../model/collaborator.dart';
import '../provider/collaboration_provider.dart';

class CollaborationSection extends StatefulWidget {
  const CollaborationSection({super.key, required this.collaborators, required this.notes, required this.onChanged});

  final List<Collaborator> collaborators;
  final String notes;
  final void Function(List<Collaborator>, String notes) onChanged;

  @override
  State<CollaborationSection> createState() => _CollaborationSectionState();
}

class _CollaborationSectionState extends State<CollaborationSection> {
  late final TextEditingController _notesController = TextEditingController(text: widget.notes);

  @override
  void didUpdateWidget(covariant CollaborationSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.notes != widget.notes && _notesController.text != widget.notes) {
      _notesController.text = widget.notes;
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _addCollaboratorDialog(BuildContext context, CollaborationProvider provider) async {
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    final roleController = TextEditingController(text: 'Traveler');

    final added = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Invite collaborator'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Name')),
            const SizedBox(height: 10),
            TextField(controller: emailController, decoration: const InputDecoration(labelText: 'Email')),
            const SizedBox(height: 10),
            TextField(controller: roleController, decoration: const InputDecoration(labelText: 'Role')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Add')),
        ],
      ),
    );

    if (added == true && nameController.text.trim().isNotEmpty && emailController.text.trim().isNotEmpty) {
      provider.addCollaborator(Collaborator(
        name: nameController.text.trim(),
        email: emailController.text.trim(),
        role: roleController.text.trim().isEmpty ? 'Traveler' : roleController.text.trim(),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CollaborationProvider(initialCollaborators: widget.collaborators, initialNotes: widget.notes, onChanged: widget.onChanged),
      child: Consumer<CollaborationProvider>(
        builder: (context, provider, _) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Shared planning notes', style: TextStyle(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _notesController,
                      maxLines: 4,
                      onChanged: provider.updateNotes,
                      decoration: const InputDecoration(hintText: 'Add group ideas, preferences, or decisions'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  FilledButton.icon(
                    onPressed: () => _addCollaboratorDialog(context, provider),
                    icon: const Icon(Icons.person_add_alt_1_rounded),
                    label: const Text('Invite'),
                  ),
                  const SizedBox(width: 12),
                  Text('${provider.collaborators.length} collaborator(s)', style: const TextStyle(fontWeight: FontWeight.w700)),
                ],
              ),
              const SizedBox(height: 12),
              if (provider.collaborators.isEmpty)
                const _EmptySection(label: 'No collaborators yet')
              else
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: List.generate(provider.collaborators.length, (index) {
                    final person = provider.collaborators[index];
                    return InputChip(
                      avatar: const Icon(Icons.person_outline_rounded, size: 18),
                      label: Text('${person.name} • ${person.role}'),
                      onDeleted: () => provider.removeAt(index),
                    );
                  }),
                ),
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
