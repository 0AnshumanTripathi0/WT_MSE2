import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models/booking.dart';

class BookingProvider extends ChangeNotifier {
  static const _key = 'saved_bookings';

  final List<Booking> _bookings = [];
  bool _loaded = false;

  bool get loaded => _loaded;
  List<Booking> get bookings => List.unmodifiable(_bookings);
  double get totalSpent => _bookings.fold(0.0, (sum, b) => sum + b.total);

  Future<void> loadBookings() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    _bookings.clear();
    if (raw != null && raw.isNotEmpty) {
      final list = jsonDecode(raw) as List<dynamic>;
      _bookings.addAll(list.map((e) => Booking.fromJson(e as Map<String, dynamic>)));
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> addBooking(Booking booking) async {
    _bookings.insert(0, booking);
    await _save();
    notifyListeners();
  }

  Future<void> clearAll() async {
    _bookings.clear();
    await _save();
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(_bookings.map((e) => e.toJson()).toList()));
  }
}
