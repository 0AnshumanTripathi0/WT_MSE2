import 'package:flutter/foundation.dart';

import '../../../core/utils/id.dart';
import '../checklist/model/checklist_item.dart';
import '../collaboration/model/collaborator.dart';
import '../itinerary/model/itinerary_day.dart';
import '../maps/model/trip_place.dart';
import '../reminders/model/trip_reminder.dart';
import 'models/trip.dart';
import 'trip_storage.dart';

class TripProvider extends ChangeNotifier {
  final TripStorage _storage = TripStorage();
  final List<Trip> _trips = [];

  bool _loaded = false;
  bool get loaded => _loaded;

  List<Trip> get trips => List.unmodifiable(_trips);

  Future<void> loadTrips() async {
    final loadedTrips = await _storage.loadTrips();
    if (loadedTrips.isEmpty) {
      _trips
        ..clear()
        ..addAll(_seedTrips());
      await _storage.saveTrips(_trips);
    } else {
      _trips
        ..clear()
        ..addAll(loadedTrips);
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> addTrip(Trip trip) async {
    _trips.insert(0, trip);
    await _storage.saveTrips(_trips);
    notifyListeners();
  }

  Future<void> updateTrip(Trip trip) async {
    final index = _trips.indexWhere((t) => t.id == trip.id);
    if (index == -1) return;
    _trips[index] = trip;
    await _storage.saveTrips(_trips);
    notifyListeners();
  }

  Future<void> deleteTrip(String id) async {
    _trips.removeWhere((t) => t.id == id);
    await _storage.saveTrips(_trips);
    notifyListeners();
  }

  Trip? byId(String id) {
    for (final trip in _trips) {
      if (trip.id == id) return trip;
    }
    return null;
  }

  List<Trip> _seedTrips() {
    return [
      Trip(
        id: 'seed_goa',
        destination: 'Goa, India',
        startDate: DateTime(2026, 5, 10),
        endDate: DateTime(2026, 5, 14),
        budget: 18000,
        category: 'Beach',
        coverUrl: 'https://images.unsplash.com/photo-1512343879784-a960bf40e7f2?auto=format&fit=crop&w=1200&q=80',
        notes: 'Sunset beaches, seafood, scooter rides, and a relaxed pace.',
        itinerary: [
          const ItineraryDay(dayNumber: 1, title: 'Arrival', activities: ['Check-in', 'Beach walk', 'Seafood dinner']),
          const ItineraryDay(dayNumber: 2, title: 'North Goa', activities: ['Fort visit', 'Cafe hopping', 'Sunset point']),
          const ItineraryDay(dayNumber: 3, title: 'South Goa', activities: ['Quiet beaches', 'Boat ride', 'Shopping']),
        ],
        places: const [
          TripPlace(name: 'Baga Beach', address: 'North Goa', latitude: 15.555, longitude: 73.751, note: 'Sunset stop'),
          TripPlace(name: 'Fort Aguada', address: 'Candolim, Goa', latitude: 15.492, longitude: 73.773, note: 'Historic viewpoint'),
          TripPlace(name: 'Anjuna Flea Market', address: 'Anjuna, Goa', latitude: 15.575, longitude: 73.743, note: 'Shopping stop'),
        ],
        checklist: const [
          ChecklistItem(title: 'Sunglasses'),
          ChecklistItem(title: 'Beachwear'),
          ChecklistItem(title: 'Power bank'),
          ChecklistItem(title: 'Sunscreen'),
        ],
        reminders: [
          TripReminder(id: newId(), title: 'Confirm hotel check-in', dueAt: DateTime(2026, 5, 9, 18), done: false),
          TripReminder(id: newId(), title: 'Pack beach essentials', dueAt: DateTime(2026, 5, 9, 20), done: false),
        ],
        collaborators: const [Collaborator(name: 'You', email: 'traveler@example.com', role: 'Owner')],
        collaborationNotes: 'Split expenses, share hotel options, and keep everyone in the loop.',
      ),
      Trip(
        id: 'seed_manali',
        destination: 'Manali, India',
        startDate: DateTime(2026, 6, 2),
        endDate: DateTime(2026, 6, 7),
        budget: 26000,
        category: 'Mountain',
        coverUrl: 'https://images.unsplash.com/photo-1626621341517-bbf3d9990a23?auto=format&fit=crop&w=1200&q=80',
        notes: 'Adventure, mountain views, and cold weather packing.',
        itinerary: [
          const ItineraryDay(dayNumber: 1, title: 'Arrival', activities: ['Hotel check-in', 'Mall road walk', 'Local dinner']),
          const ItineraryDay(dayNumber: 2, title: 'Adventure day', activities: ['Paragliding', 'Solang Valley', 'Hot tea stop']),
          const ItineraryDay(dayNumber: 3, title: 'Temple & nature', activities: ['Hadimba Temple', 'River side', 'Photo stop']),
        ],
        places: const [
          TripPlace(name: 'Solang Valley', address: 'Manali', latitude: 32.318, longitude: 77.157, note: 'Adventure hub'),
          TripPlace(name: 'Hadimba Temple', address: 'Old Manali', latitude: 32.242, longitude: 77.189, note: 'Cultural stop'),
          TripPlace(name: 'Mall Road', address: 'Manali', latitude: 32.243, longitude: 77.189, note: 'Evening walk'),
        ],
        checklist: const [
          ChecklistItem(title: 'Warm jacket'),
          ChecklistItem(title: 'Comfortable shoes'),
          ChecklistItem(title: 'Medicines'),
          ChecklistItem(title: 'Camera'),
        ],
        reminders: [
          TripReminder(id: newId(), title: 'Check weather forecast', dueAt: DateTime(2026, 6, 1, 12), done: false),
          TripReminder(id: newId(), title: 'Carry woollens', dueAt: DateTime(2026, 6, 1, 18), done: false),
        ],
        collaborators: const [Collaborator(name: 'You', email: 'traveler@example.com', role: 'Owner')],
        collaborationNotes: 'Split expenses, share hotel options, and keep everyone in the loop.',
      ),
    ];
  }
}
