import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../trips/models/trip.dart';
import 'booking_provider.dart';
import 'models/booking.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key, required this.trip});

  final Trip trip;

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  int _travelers = 1;

  double get _baseAmount => widget.trip.budget * _travelers;
  double get _tax => _baseAmount * 0.12;
  double get _total => _baseAmount + _tax;

  Future<void> _confirmBooking() async {
    final booking = Booking(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      tripId: widget.trip.id,
      destination: widget.trip.destination,
      travelers: _travelers,
      baseAmount: _baseAmount,
      tax: _tax,
      total: _total,
      bookedAt: DateTime.now(),
    );

    await context.read<BookingProvider>().addBooking(booking);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Booking confirmed')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.trip.destination,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 6),
                  Text(widget.trip.category),
                  const SizedBox(height: 12),
                  Text('Travelers: $_travelers', style: const TextStyle(fontWeight: FontWeight.w700)),
                  Slider(
                    value: _travelers.toDouble(),
                    min: 1,
                    max: 8,
                    divisions: 7,
                    label: '$_travelers',
                    onChanged: (v) => setState(() => _travelers = v.round()),
                  ),
                  const SizedBox(height: 8),
                  _SummaryRow(label: 'Base amount', value: '₹${_baseAmount.toStringAsFixed(0)}'),
                  _SummaryRow(label: 'Tax (12%)', value: '₹${_tax.toStringAsFixed(0)}'),
                  const Divider(height: 24),
                  _SummaryRow(label: 'Total', value: '₹${_total.toStringAsFixed(0)}', bold: true),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _confirmBooking,
                      icon: const Icon(Icons.payment_rounded),
                      label: const Text('Confirm booking'),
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

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value, this.bold = false});

  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontWeight: bold ? FontWeight.w800 : FontWeight.w500)),
          Text(value, style: TextStyle(fontWeight: bold ? FontWeight.w800 : FontWeight.w700)),
        ],
      ),
    );
  }
}
