import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../auth/auth_provider.dart';
import '../bookings/booking_provider.dart';
import '../trips/trip_provider.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final trips = context.watch<TripProvider>().trips;
    final bookings = context.watch<BookingProvider>().bookings;

    final totalBudget = trips.fold<double>(0, (sum, trip) => sum + trip.budget);
    final completedChecklist = trips.fold<int>(0, (sum, trip) => sum + trip.checklist.where((e) => e.done).length);
    final remindersDue = trips.fold<int>(0, (sum, trip) => sum + trip.reminders.where((r) => !r.done).length);

    return Scaffold(
      appBar: AppBar(title: const Text('Profile', style: TextStyle(fontWeight: FontWeight.w800))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 28,
                  child: Icon(Icons.person_rounded, size: 30),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        auth.email.isEmpty ? 'Traveler' : auth.email,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 4),
                      const Text('Local session active'),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _StatCard(title: 'Trips saved', value: '${trips.length}', icon: Icons.card_travel_rounded),
          const SizedBox(height: 12),
          _StatCard(title: 'Bookings', value: '${bookings.length}', icon: Icons.receipt_long_rounded),
          const SizedBox(height: 12),
          _StatCard(title: 'Trip budget pool', value: '₹${totalBudget.toStringAsFixed(0)}', icon: Icons.account_balance_wallet_rounded),
          const SizedBox(height: 12),
          _StatCard(title: 'Checklist done', value: '$completedChecklist', icon: Icons.check_circle_outline_rounded),
          const SizedBox(height: 12),
          _StatCard(title: 'Open reminders', value: '$remindersDue', icon: Icons.alarm_rounded),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => context.read<AuthProvider>().logout(),
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Logout'),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.title, required this.value, required this.icon});

  final String title;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          CircleAvatar(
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
                Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
