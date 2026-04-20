import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/id.dart';
import '../checklist/model/checklist_item.dart';
import '../collaboration/model/collaborator.dart';
import '../itinerary/model/itinerary_day.dart';
import '../maps/model/trip_place.dart';
import '../reminders/model/trip_reminder.dart';
import 'models/trip.dart';
import 'trip_provider.dart';

class AddTripSheet extends StatefulWidget {
  const AddTripSheet({super.key});

  @override
  State<AddTripSheet> createState() => _AddTripSheetState();
}

class _AddTripSheetState extends State<AddTripSheet> {
  final _formKey = GlobalKey<FormState>();
  final _destinationController = TextEditingController();
  final _budgetController = TextEditingController();
  final _notesController = TextEditingController();

  DateTime? _startDate;
  DateTime? _endDate;
  String _category = 'Leisure';
  String _coverUrl = _coverImages.first;

  static const _coverImages = [
    'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?auto=format&fit=crop&w=1200&q=80',
    'https://images.unsplash.com/photo-1519608487953-e999c86e7455?auto=format&fit=crop&w=1200&q=80',
    'https://images.unsplash.com/photo-1482192596544-9eb780fc7f66?auto=format&fit=crop&w=1200&q=80',
    'https://images.unsplash.com/photo-1501785888041-af3ef285b470?auto=format&fit=crop&w=1200&q=80',
  ];

  @override
  void dispose() {
    _destinationController.dispose();
    _budgetController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDateRange() async {
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 730)),
    );
    if (range != null) {
      setState(() {
        _startDate = range.start;
        _endDate = range.end;
      });
    }
  }

  List<ItineraryDay> _buildItinerary(String destination, int dayCount) {
    final templates = [
      ['Arrival', 'Check-in', 'Local lunch', 'Evening walk'],
      ['Explore', 'Morning sightseeing', 'Lunch stop', 'Sunset activity'],
      ['Free day', 'Cafe hopping', 'Shopping', 'Dinner out'],
    ];

    return List.generate(dayCount, (index) {
      final template = templates[index % templates.length];
      return ItineraryDay(
        dayNumber: index + 1,
        title: template.first,
        activities: [
          '$destination ${template[1]}',
          template[2],
          template[3],
        ],
      );
    });
  }

  List<ChecklistItem> _buildChecklist(String category) {
    final base = switch (category) {
      'Beach' => ['Sunscreen', 'Beachwear', 'Sunglasses', 'Power bank'],
      'Mountain' => ['Warm jacket', 'Comfortable shoes', 'Medicines', 'Power bank'],
      'City' => ['Comfortable shoes', 'Tickets', 'Portable charger', 'Travel adapter'],
      'Business' => ['Laptop', 'Documents', 'Charger', 'Notepad'],
      _ => ['ID card', 'Chargers', 'Toiletries', 'Travel documents'],
    };
    return base.map((e) => ChecklistItem(title: e)).toList();
  }

  List<TripPlace> _buildPlaces(String destination) {
    final seed = destination.hashCode.abs();
    final baseLat = 12.0 + (seed % 800) / 100.0;
    final baseLng = 72.0 + (seed % 500) / 100.0;
    return [
      TripPlace(name: '$destination Hotel', address: 'Stay point', latitude: baseLat, longitude: baseLng, note: 'Check-in point'),
      TripPlace(name: '$destination Main Stop', address: 'Central route', latitude: baseLat + 0.02, longitude: baseLng + 0.02, note: 'Main attraction'),
      TripPlace(name: '$destination Viewpoint', address: 'Scenic route', latitude: baseLat + 0.04, longitude: baseLng + 0.03, note: 'Route highlight'),
    ];
  }

  List<TripReminder> _buildReminders(DateTime startDate) {
    return [
      TripReminder(id: newId(), title: 'Review booking details', dueAt: startDate.subtract(const Duration(days: 2)), done: false),
      TripReminder(id: newId(), title: 'Pack essentials', dueAt: startDate.subtract(const Duration(days: 1, hours: 6)), done: false),
    ];
  }

  List<Collaborator> _buildCollaborators() {
    return const [Collaborator(name: 'You', email: 'traveler@example.com', role: 'Owner')];
  }

  void _save() {
    if (!_formKey.currentState!.validate() || _startDate == null || _endDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please complete the trip details')),
      );
      return;
    }

    final destination = _destinationController.text.trim();
    final trip = Trip(
      id: newId(),
      destination: destination,
      startDate: _startDate!,
      endDate: _endDate!,
      budget: double.parse(_budgetController.text.trim()),
      category: _category,
      coverUrl: _coverUrl,
      notes: _notesController.text.trim(),
      itinerary: _buildItinerary(destination, _endDate!.difference(_startDate!).inDays + 1),
      places: _buildPlaces(destination),
      checklist: _buildChecklist(_category),
      reminders: _buildReminders(_startDate!),
      collaborators: _buildCollaborators(),
      collaborationNotes: '',
    );

    context.read<TripProvider>().addTrip(trip);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      margin: const EdgeInsets.only(top: 40),
      padding: EdgeInsets.only(bottom: bottomInset),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 46,
                  height: 5,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD1D5DB),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const Text('Add New Trip', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
              const SizedBox(height: 18),
              TextFormField(
                controller: _destinationController,
                decoration: const InputDecoration(
                  labelText: 'Destination',
                  prefixIcon: Icon(Icons.place_rounded),
                ),
                validator: (value) => value == null || value.trim().isEmpty ? 'Destination required' : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _category,
                items: const ['Leisure', 'Beach', 'Mountain', 'City', 'Business']
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (value) => setState(() => _category = value ?? 'Leisure'),
                decoration: const InputDecoration(
                  labelText: 'Category',
                  prefixIcon: Icon(Icons.category_rounded),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _budgetController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Budget',
                  prefixIcon: Icon(Icons.currency_rupee_rounded),
                ),
                validator: (value) {
                  final parsed = double.tryParse((value ?? '').trim());
                  if (parsed == null || parsed <= 0) return 'Enter a valid budget';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _notesController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Notes',
                  prefixIcon: Icon(Icons.notes_rounded),
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _coverUrl,
                items: _coverImages.map((url) => DropdownMenuItem(value: url, child: Text('Cover ${_coverImages.indexOf(url) + 1}'))).toList(),
                onChanged: (value) => setState(() => _coverUrl = value ?? _coverImages.first),
                decoration: const InputDecoration(
                  labelText: 'Cover image',
                  prefixIcon: Icon(Icons.image_outlined),
                ),
              ),
              const SizedBox(height: 12),
              InkWell(
                onTap: _pickDateRange,
                borderRadius: BorderRadius.circular(18),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Trip dates',
                    prefixIcon: Icon(Icons.event_rounded),
                  ),
                  child: Text(
                    _startDate == null || _endDate == null
                        ? 'Choose date range'
                        : '${DateFormat('dd MMM yyyy').format(_startDate!)} - ${DateFormat('dd MMM yyyy').format(_endDate!)}',
                    style: TextStyle(color: _startDate == null ? Colors.black54 : Colors.black87),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _save,
                  icon: const Icon(Icons.save_rounded),
                  label: const Text('Save trip'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
