import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'models/trip.dart';

class TripStorage {
  static const _key = 'saved_trips';

  Future<List<Trip>> loadTrips() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return [];

    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((e) => Trip.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> saveTrips(List<Trip> trips) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(trips.map((e) => e.toJson()).toList()));
  }
}
