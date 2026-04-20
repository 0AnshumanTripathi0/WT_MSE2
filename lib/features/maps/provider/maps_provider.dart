import 'package:flutter/foundation.dart';

import '../model/trip_place.dart';

class MapsProvider extends ChangeNotifier {
  MapsProvider({required List<TripPlace> initialPlaces, this.onChanged}) : _places = List.of(initialPlaces);

  final void Function(List<TripPlace>)? onChanged;
  final List<TripPlace> _places;

  List<TripPlace> get places => List.unmodifiable(_places);

  void addPlace(TripPlace place) {
    _places.add(place);
    _emit();
  }

  void removeAt(int index) {
    _places.removeAt(index);
    _emit();
  }

  void _emit() {
    onChanged?.call(List.unmodifiable(_places));
    notifyListeners();
  }
}
