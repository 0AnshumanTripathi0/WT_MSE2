import 'dart:html' as html;
import 'dart:ui_web' as ui;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../model/trip_place.dart';
import '../provider/maps_provider.dart';

class MapsSection extends StatelessWidget {
  const MapsSection({super.key, required this.places, required this.destination, required this.onChanged});

  final List<TripPlace> places;
  final String destination;
  final ValueChanged<List<TripPlace>> onChanged;

  Future<void> _addPlaceDialog(BuildContext context, MapsProvider provider) async {
    final nameController = TextEditingController();
    final addressController = TextEditingController();
    final latController = TextEditingController();
    final lngController = TextEditingController();
    final noteController = TextEditingController();

    final add = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add place'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Place name')),
              const SizedBox(height: 10),
              TextField(controller: addressController, decoration: const InputDecoration(labelText: 'Address')),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: TextField(controller: latController, decoration: const InputDecoration(labelText: 'Latitude'))),
                  const SizedBox(width: 10),
                  Expanded(child: TextField(controller: lngController, decoration: const InputDecoration(labelText: 'Longitude'))),
                ],
              ),
              const SizedBox(height: 10),
              TextField(controller: noteController, decoration: const InputDecoration(labelText: 'Note')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Add')),
        ],
      ),
    );

    if (add == true) {
      final lat = double.tryParse(latController.text.trim());
      final lng = double.tryParse(lngController.text.trim());
      if (nameController.text.trim().isEmpty || addressController.text.trim().isEmpty || lat == null || lng == null) {
        return;
      }
      provider.addPlace(TripPlace(
        name: nameController.text.trim(),
        address: addressController.text.trim(),
        latitude: lat,
        longitude: lng,
        note: noteController.text.trim(),
      ));
    }
  }

  void _openMap(TripPlace place) {
    final url = Uri.parse('https://www.google.com/maps/search/?api=1&query=${place.latitude},${place.longitude}');
    html.window.open(url.toString(), '_blank');
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => MapsProvider(initialPlaces: places, onChanged: onChanged),
      child: Consumer<MapsProvider>(
        builder: (context, provider, _) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _RouteMapCard(destination: destination, places: provider.places),
              const SizedBox(height: 12),
              Row(
                children: [
                  FilledButton.icon(
                    onPressed: () => _addPlaceDialog(context, provider),
                    icon: const Icon(Icons.add),
                    label: const Text('Add stop'),
                  ),
                  const SizedBox(width: 12),
                  Text('${provider.places.length} place(s)', style: const TextStyle(fontWeight: FontWeight.w700)),
                ],
              ),
              const SizedBox(height: 12),
              if (provider.places.isEmpty)
                const _EmptySection(label: 'No places added yet')
              else
                ...List.generate(provider.places.length, (index) {
                  final place = provider.places[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: const Color(0xFFE0F2FE),
                          child: Text('${index + 1}', style: const TextStyle(fontWeight: FontWeight.w800)),
                        ),
                        title: Text(place.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Text(
                          '${place.address}\n'
                          '${place.latitude.toStringAsFixed(3)}, ${place.longitude.toStringAsFixed(3)}',
                        ),
                        isThreeLine: true,
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            IconButton(
                              tooltip: 'Open map',
                              icon: const Icon(Icons.map_outlined),
                              onPressed: () => _openMap(place),
                            ),
                            IconButton(
                              tooltip: 'Remove',
                              icon: const Icon(Icons.close_rounded),
                              onPressed: () => provider.removeAt(index),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
            ],
          );
        },
      ),
    );
  }
}

class _RouteMapCard extends StatelessWidget {
  const _RouteMapCard({required this.destination, required this.places});

  final String destination;
  final List<TripPlace> places;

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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Route overview', style: TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          Text('Stops for $destination', style: const TextStyle(color: Colors.black54)),
          const SizedBox(height: 14),
          SizedBox(
            height: 120,
            child: CustomPaint(
              painter: _RoutePainter(places: places),
              child: Center(
                child: places.isEmpty
                    ? const Text('Add places to visualize the route')
                    : const SizedBox.expand(),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 220,
            child: places.isEmpty
                ? Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: const Text('Add a stop to see the live map'),
                  )
                : _EmbeddedMap(
                    latitude: places.first.latitude,
                    longitude: places.first.longitude,
                    label: places.first.name,
                  ),
          ),
        ],
      ),
    );
  }
}


class _EmbeddedMap extends StatefulWidget {
  const _EmbeddedMap({required this.latitude, required this.longitude, required this.label});

  final double latitude;
  final double longitude;
  final String label;

  @override
  State<_EmbeddedMap> createState() => _EmbeddedMapState();
}

class _EmbeddedMapState extends State<_EmbeddedMap> {
  late final String _viewType;

  @override
  void initState() {
    super.initState();
    _viewType = 'embedded-map-${widget.latitude}-${widget.longitude}-${DateTime.now().microsecondsSinceEpoch}';
    ui.platformViewRegistry.registerViewFactory(_viewType, (int viewId) {
      final frame = html.IFrameElement()
        ..src = 'https://www.google.com/maps?q=${widget.latitude},${widget.longitude}&z=13&output=embed'
        ..style.border = '0'
        ..style.width = '100%'
        ..style.height = '100%'
        ..title = widget.label;
      return frame;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: HtmlElementView(viewType: _viewType),
    );
  }
}

class _RoutePainter extends CustomPainter {
  _RoutePainter({required this.places});

  final List<TripPlace> places;

  @override
  void paint(Canvas canvas, Size size) {
    if (places.isEmpty) return;

    final linePaint = Paint()
      ..color = const Color(0xFF93C5FD)
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final dotPaint = Paint()..color = const Color(0xFF2563EB);
    final textPainter = TextPainter(textDirection: TextDirection.ltr);

    final points = List.generate(places.length, (index) {
      final x = 30.0 + (index * ((size.width - 60) / (places.length == 1 ? 1 : places.length - 1)));
      final y = index.isEven ? 34.0 : 84.0;
      return Offset(x.clamp(20, size.width - 20), y);
    });

    for (var i = 0; i < points.length - 1; i++) {
      canvas.drawLine(points[i], points[i + 1], linePaint);
    }

    for (var i = 0; i < points.length; i++) {
      final p = points[i];
      canvas.drawCircle(p, 10, dotPaint);
      textPainter.text = TextSpan(
        text: '${i + 1}',
        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800),
      );
      textPainter.layout();
      textPainter.paint(canvas, p - Offset(textPainter.width / 2, textPainter.height / 2));

      final label = places[i].name;
      textPainter.text = TextSpan(
        text: label,
        style: const TextStyle(color: Colors.black87, fontSize: 11, fontWeight: FontWeight.w600),
      );
      textPainter.layout(maxWidth: 110);
      textPainter.paint(canvas, Offset((p.dx - 55).clamp(0, size.width - 110), p.dy + 16));
    }
  }

  @override
  bool shouldRepaint(covariant _RoutePainter oldDelegate) => oldDelegate.places != places;
}

class _EmptySection extends StatelessWidget {
  const _EmptySection({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Text(label, style: const TextStyle(color: Colors.black54)),
    );
  }
}
