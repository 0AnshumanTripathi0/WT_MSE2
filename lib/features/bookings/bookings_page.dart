import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import 'booking_provider.dart';

class BookingsPage extends StatelessWidget {
  const BookingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BookingProvider>();
    final bookings = provider.bookings;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bookings', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            tooltip: 'Clear all',
            onPressed: bookings.isEmpty ? null : () => provider.clearAll(),
            icon: const Icon(Icons.delete_sweep_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: provider.loaded
            ? bookings.isEmpty
                ? const _EmptyBookings()
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      _SummaryBanner(totalSpent: provider.totalSpent, count: bookings.length),
                      const SizedBox(height: 16),
                      ...bookings.map(
                        (booking) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Card(
                            child: ListTile(
                              leading: const CircleAvatar(
                                child: Icon(Icons.confirmation_number_rounded),
                              ),
                              title: Text(booking.destination, style: const TextStyle(fontWeight: FontWeight.w700)),
                              subtitle: Text(
                                '${booking.travelers} traveler(s) • ${DateFormat('dd MMM yyyy, hh:mm a').format(booking.bookedAt)}',
                              ),
                              trailing: Text('₹${booking.total.toStringAsFixed(0)}',
                                  style: const TextStyle(fontWeight: FontWeight.w800)),
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
            : const Center(child: CircularProgressIndicator()),
      ),
    );
  }
}

class _SummaryBanner extends StatelessWidget {
  const _SummaryBanner({required this.totalSpent, required this.count});

  final double totalSpent;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFDBEAFE), Color(0xFFE0F2FE)],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          const Icon(Icons.receipt_long_rounded, size: 30),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$count booking(s)', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text('Total spent: ₹${totalSpent.toStringAsFixed(0)}'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyBookings extends StatelessWidget {
  const _EmptyBookings();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: const Color(0xFFE0F2FE),
                borderRadius: BorderRadius.circular(28),
              ),
              child: const Icon(Icons.receipt_long_rounded, size: 46),
            ),
            const SizedBox(height: 16),
            const Text('No bookings yet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            const Text('Open a trip and use Book trip to create a booking.'),
          ],
        ),
      ),
    );
  }
}
