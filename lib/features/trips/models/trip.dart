import '../../checklist/model/checklist_item.dart';
import '../../collaboration/model/collaborator.dart';
import '../../itinerary/model/itinerary_day.dart';
import '../../maps/model/trip_place.dart';
import '../../reminders/model/trip_reminder.dart';

class Trip {
  final String id;
  final String destination;
  final DateTime startDate;
  final DateTime endDate;
  final double budget;
  final String category;
  final String coverUrl;
  final String notes;
  final List<ItineraryDay> itinerary;
  final List<TripPlace> places;
  final List<ChecklistItem> checklist;
  final List<TripReminder> reminders;
  final List<Collaborator> collaborators;
  final String collaborationNotes;

  const Trip({
    required this.id,
    required this.destination,
    required this.startDate,
    required this.endDate,
    required this.budget,
    required this.category,
    required this.coverUrl,
    required this.notes,
    this.itinerary = const [],
    this.places = const [],
    this.checklist = const [],
    this.reminders = const [],
    this.collaborators = const [],
    this.collaborationNotes = '',
  });

  Trip copyWith({
    String? id,
    String? destination,
    DateTime? startDate,
    DateTime? endDate,
    double? budget,
    String? category,
    String? coverUrl,
    String? notes,
    List<ItineraryDay>? itinerary,
    List<TripPlace>? places,
    List<ChecklistItem>? checklist,
    List<TripReminder>? reminders,
    List<Collaborator>? collaborators,
    String? collaborationNotes,
  }) {
    return Trip(
      id: id ?? this.id,
      destination: destination ?? this.destination,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      budget: budget ?? this.budget,
      category: category ?? this.category,
      coverUrl: coverUrl ?? this.coverUrl,
      notes: notes ?? this.notes,
      itinerary: itinerary ?? this.itinerary,
      places: places ?? this.places,
      checklist: checklist ?? this.checklist,
      reminders: reminders ?? this.reminders,
      collaborators: collaborators ?? this.collaborators,
      collaborationNotes: collaborationNotes ?? this.collaborationNotes,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'destination': destination,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
        'budget': budget,
        'category': category,
        'coverUrl': coverUrl,
        'notes': notes,
        'itinerary': itinerary.map((e) => e.toJson()).toList(),
        'places': places.map((e) => e.toJson()).toList(),
        'checklist': checklist.map((e) => e.toJson()).toList(),
        'reminders': reminders.map((e) => e.toJson()).toList(),
        'collaborators': collaborators.map((e) => e.toJson()).toList(),
        'collaborationNotes': collaborationNotes,
      };

  factory Trip.fromJson(Map<String, dynamic> json) => Trip(
        id: json['id'] as String,
        destination: json['destination'] as String,
        startDate: DateTime.parse(json['startDate'] as String),
        endDate: DateTime.parse(json['endDate'] as String),
        budget: (json['budget'] as num).toDouble(),
        category: json['category'] as String,
        coverUrl: json['coverUrl'] as String,
        notes: json['notes'] as String? ?? '',
        itinerary: (json['itinerary'] as List<dynamic>? ?? const [])
            .map((e) => ItineraryDay.fromJson(e as Map<String, dynamic>))
            .toList(),
        places: (json['places'] as List<dynamic>? ?? const [])
            .map((e) => TripPlace.fromJson(e as Map<String, dynamic>))
            .toList(),
        checklist: (json['checklist'] as List<dynamic>? ?? const [])
            .map((e) => ChecklistItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        reminders: (json['reminders'] as List<dynamic>? ?? const [])
            .map((e) => TripReminder.fromJson(e as Map<String, dynamic>))
            .toList(),
        collaborators: (json['collaborators'] as List<dynamic>? ?? const [])
            .map((e) => Collaborator.fromJson(e as Map<String, dynamic>))
            .toList(),
        collaborationNotes: json['collaborationNotes'] as String? ?? '',
      );
}
