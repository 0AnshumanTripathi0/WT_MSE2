import 'dart:math';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/services/notification_service.dart';

import '../bookings/checkout_page.dart';
import '../checklist/provider/checklist_provider.dart';
import '../checklist/ui/checklist_section.dart';
import '../collaboration/provider/collaboration_provider.dart';
import '../collaboration/ui/collaboration_section.dart';
import '../itinerary/provider/itinerary_provider.dart';
import '../itinerary/ui/itinerary_section.dart';
import '../maps/provider/maps_provider.dart';
import '../maps/ui/maps_section.dart';
import '../reminders/provider/reminders_provider.dart';
import '../reminders/ui/reminders_section.dart';
import 'models/trip.dart';
import 'trip_provider.dart';

class TripDetailsPage extends StatefulWidget {
  const TripDetailsPage({super.key, required this.trip});

  final Trip trip;

  @override
  State<TripDetailsPage> createState() => _TripDetailsPageState();
}

class _TripDetailsPageState extends State<TripDetailsPage> {
  late Trip _trip;

  @override
  void initState() {
    super.initState();
    _trip = widget.trip;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      NotificationService.scheduleReminders(_trip.reminders);
    });
  }

  void _sync(Trip updated) {
    setState(() => _trip = updated);
    context.read<TripProvider>().updateTrip(updated);
    NotificationService.scheduleReminders(updated.reminders);
  }

  void _editNotes() async {
    final controller = TextEditingController(text: _trip.notes);
    final value = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit notes'),
        content: TextField(
          controller: controller,
          maxLines: 4,
          decoration: const InputDecoration(hintText: 'Trip notes'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text.trim()), child: const Text('Save')),
        ],
      ),
    );
    if (value != null) _sync(_trip.copyWith(notes: value));
  }

  @override
  Widget build(BuildContext context) {
    final formatter = DateFormat('dd MMM yyyy');
    final days = max(1, _trip.endDate.difference(_trip.startDate).inDays + 1);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            title: Text(_trip.destination),
            actions: [
              IconButton(
                tooltip: 'Edit notes',
                onPressed: _editNotes,
                icon: const Icon(Icons.edit_outlined),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Hero(
                tag: 'trip-image-${_trip.id}',
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(
                      _trip.coverUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: const Color(0xFFE2E8F0),
                        child: const Center(child: Icon(Icons.image_not_supported_outlined, size: 44)),
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.black.withOpacity(0.10), Colors.black.withOpacity(0.55)],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate(
                [
                  Row(
                    children: [
                      _InfoPill(
                        icon: Icons.date_range_rounded,
                        title: '${formatter.format(_trip.startDate)} - ${formatter.format(_trip.endDate)}',
                      ),
                      const SizedBox(width: 10),
                      _InfoPill(icon: Icons.timelapse_rounded, title: '$days days'),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _DetailCard(
                    title: 'Budget',
                    value: '₹${_trip.budget.toStringAsFixed(0)}',
                    icon: Icons.account_balance_wallet_rounded,
                  ),
                  const SizedBox(height: 12),
                  _DetailCard(
                    title: 'Category',
                    value: _trip.category,
                    icon: Icons.sell_outlined,
                  ),
                  const SizedBox(height: 12),
                  _DetailCard(
                    title: 'Notes',
                    value: _trip.notes.isEmpty ? 'No notes added.' : _trip.notes,
                    icon: Icons.notes_rounded,
                    fullWidth: true,
                  ),
                  const SizedBox(height: 20),
                  _SectionTitle('Itinerary by day', subtitle: 'Make the trip actionable day by day.'),
                  const SizedBox(height: 12),
                  ItinerarySection(
                    days: _trip.itinerary,
                    onChanged: (days) => _sync(_trip.copyWith(itinerary: days)),
                  ),
                  const SizedBox(height: 20),
                  _SectionTitle('Maps and places', subtitle: 'Visualize stops and routes clearly.'),
                  const SizedBox(height: 12),
                  MapsSection(
                    places: _trip.places,
                    destination: _trip.destination,
                    onChanged: (places) => _sync(_trip.copyWith(places: places)),
                  ),
                  const SizedBox(height: 20),
                  _SectionTitle('Packing checklist', subtitle: 'Track everything before you leave.'),
                  const SizedBox(height: 12),
                  ChecklistSection(
                    items: _trip.checklist,
                    onChanged: (items) => _sync(_trip.copyWith(checklist: items)),
                  ),
                  const SizedBox(height: 20),
                  _SectionTitle('Trip reminders', subtitle: 'Keep booking and packing dates visible.'),
                  const SizedBox(height: 12),
                  RemindersSection(
                    reminders: _trip.reminders,
                    onChanged: (reminders) => _sync(_trip.copyWith(reminders: reminders)),
                  ),
                  const SizedBox(height: 20),
                  _SectionTitle('Collaboration', subtitle: 'Useful for family or group trips.'),
                  const SizedBox(height: 12),
                  CollaborationSection(
                    collaborators: _trip.collaborators,
                    notes: _trip.collaborationNotes,
                    onChanged: (collaborators, notes) => _sync(_trip.copyWith(collaborators: collaborators, collaborationNotes: notes)),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => CheckoutPage(trip: _trip)),
                        );
                      },
                      icon: const Icon(Icons.shopping_cart_checkout_rounded),
                      label: const Text('Book trip'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title, {required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        Text(subtitle, style: const TextStyle(color: Colors.black54)),
      ],
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.w600),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailCard extends StatelessWidget {
  const _DetailCard({required this.title, required this.value, required this.icon, this.fullWidth = false});

  final String title;
  final String value;
  final IconData icon;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        crossAxisAlignment: fullWidth ? CrossAxisAlignment.start : CrossAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: const Color(0xFFE0F2FE),
            child: Icon(icon, color: const Color(0xFF1D4ED8)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Colors.black54, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
