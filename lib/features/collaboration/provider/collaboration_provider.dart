import 'package:flutter/foundation.dart';

import '../model/collaborator.dart';

class CollaborationProvider extends ChangeNotifier {
  CollaborationProvider({required List<Collaborator> initialCollaborators, required String initialNotes, this.onChanged})
      : _collaborators = List.of(initialCollaborators),
        _notes = initialNotes;

  final void Function(List<Collaborator>, String notes)? onChanged;
  final List<Collaborator> _collaborators;
  String _notes;

  List<Collaborator> get collaborators => List.unmodifiable(_collaborators);
  String get notes => _notes;

  void addCollaborator(Collaborator collaborator) {
    _collaborators.add(collaborator);
    _emit();
  }

  void removeAt(int index) {
    _collaborators.removeAt(index);
    _emit();
  }

  void updateNotes(String value) {
    _notes = value;
    _emit();
  }

  void _emit() {
    onChanged?.call(List.unmodifiable(_collaborators), _notes);
    notifyListeners();
  }
}
