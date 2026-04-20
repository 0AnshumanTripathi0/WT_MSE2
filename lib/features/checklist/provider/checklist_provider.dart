import 'package:flutter/foundation.dart';

import '../model/checklist_item.dart';

class ChecklistProvider extends ChangeNotifier {
  ChecklistProvider({required List<ChecklistItem> initialItems, this.onChanged}) : _items = List.of(initialItems);

  final void Function(List<ChecklistItem>)? onChanged;
  final List<ChecklistItem> _items;

  List<ChecklistItem> get items => List.unmodifiable(_items);

  void addItem(String title) {
    _items.add(ChecklistItem(title: title));
    _emit();
  }

  void toggle(int index) {
    _items[index] = _items[index].copyWith(done: !_items[index].done);
    _emit();
  }

  void removeAt(int index) {
    _items.removeAt(index);
    _emit();
  }

  void _emit() {
    onChanged?.call(List.unmodifiable(_items));
    notifyListeners();
  }
}
